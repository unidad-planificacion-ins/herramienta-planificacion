const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

const DEEPSEEK_URL = "https://api.deepseek.com/chat/completions";
const DEEPSEEK_MODEL = "deepseek-flash";
const MAX_CONTENIDO_BYTES = 180_000;

function jsonResponse(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: {
      ...corsHeaders,
      "Content-Type": "application/json",
    },
  });
}

function serializarPayload(payload: unknown) {
  return JSON.stringify(payload ?? {});
}

function esFinalizacionInforme(instrucciones: unknown) {
  return typeof instrucciones === "string"
    && /^FINALIZACIÓN OBLIGATORIA DEL INFORME GERENCIAL\./i.test(instrucciones.trim());
}

function construirMensajes(payload: Record<string, unknown>) {
  const instrucciones = String(payload.instrucciones_estructura || "");
  const guia = String(payload.guia_editorial_base || "").trim();
  const finalizacion = esFinalizacionInforme(instrucciones);
  const borrador = typeof payload.resumenActualEditor === "string"
    ? payload.resumenActualEditor
    : "";
  const datos = {
    fecha_entrega: payload.fecha_entrega,
    enfoque_especial: payload.enfoque_especial,
    visualizacion_solicitada: payload.visualizacion_solicitada,
    solicitud_grafica: payload.solicitud_grafica,
    resumen_estructurado: payload.resumen_estructurado,
    ...(Array.isArray(payload.evaluacionOperativa) ? { evaluacion_operativa_compatibilidad: payload.evaluacionOperativa } : {}),
    ...(Array.isArray(payload.evidenciasPOA) ? { evidencias_poa_compatibilidad: payload.evidenciasPOA } : {}),
    ...(Array.isArray(payload.productosPOA) ? { productos_poa_compatibilidad: payload.productosPOA } : {}),
    ...(borrador.trim() ? { borrador_previo: borrador } : {}),
  };

  return [
    {
      role: "system",
      content:
        "Eres el asistente editorial de planificación del Instituto Nacional de Salud (INS). "
        + "Redacta únicamente el informe solicitado con datos verificables. "
        + "No inventes cifras, causas, responsables, fechas, evidencias ni resultados. "
        + "No uses información de solicitudes anteriores ni conocimiento externo. "
        + "Si falta un dato, indícalo como no disponible. "
        + "La guía editorial define la estructura; las reglas de evidencia prevalecen. "
        + "Prioriza decisiones, brechas, causas documentadas y riesgos sin repetir hallazgos. "
        + "Respeta las instrucciones de estructura y devuelve Markdown."
    },
    {
      role: "user",
      content:
        "GENERA EL INFORME CON ESTE PAYLOAD ACTUAL.\n\n"
        + `INSTRUCCIONES DE ESTRUCTURA:\n${instrucciones}\n\n`
        + `GUÍA BASE EDITORIAL:\n${guia || "No proporcionada"}\n\n`
        + "DATOS DEL CORTE:\n"
        + serializarPayload(datos)
        + "\n\n"
        + (finalizacion
          ? "Continúa el borrador recibido según las instrucciones, sin repetir el contenido anterior."
          : "Devuelve el informe completo conforme al índice de la guía.")
        + " Usa exclusivamente los datos recibidos."
    }
  ];
}

function construirMensajesActividad(tipo: string, payload: Record<string, unknown>) {
  const instruccionesPorTipo: Record<string, string> = {
    actividad:
      "Mejora la redacción de la actividad en español con enfoque MINSAL y criterios SMART. "
      + "Conserva el sentido y los datos del borrador; no inventes fechas, metas ni resultados. "
      + "Devuelve únicamente la redacción final, sin comillas ni explicación.",
    indicador:
      "Propón un único indicador de medición en español, pertinente al producto y a la actividad. "
      + "Debe ser claro, medible y verificable; no inventes valores de línea base ni metas. "
      + "Devuelve únicamente el texto del indicador, sin comillas ni explicación.",
    supuestos:
      "Sugiere o mejora supuestos externos en español para la actividad. "
      + "Formula condiciones habilitantes ajenas al control directo del equipo, pertinentes y no financieras. "
      + "Conserva lo útil del borrador, no inventes hechos y devuelve únicamente el texto final.",
    foda_came:
      "Procesa la solicitud FODA-CAME en español usando exclusivamente los datos recibidos. "
      + "Sigue las instrucciones incluidas en el contenido sin omitir sus restricciones. "
      + "Devuelve únicamente un objeto JSON válido, sin bloques Markdown ni texto adicional."
  };
  const instruccion = instruccionesPorTipo[tipo];
  if (!instruccion) {
    throw new Error("Tipo de solicitud de IA no reconocido");
  }

  const contenido = tipo === "actividad"
    ? { borrador: payload.borrador, contexto: payload.contexto }
    : tipo === "indicador"
      ? {
        descripcionActividad: payload.descripcionActividad,
        contexto: payload.contexto
      }
      : tipo === "supuestos"
        ? {
          enfoque: payload.enfoque,
          borrador: payload.borrador,
          descripcionActividad: payload.descripcionActividad,
          contexto: payload.contexto
        }
        : payload.borrador;

  return [
    {
      role: "system",
      content: "Eres el asistente de planificación institucional del Instituto Nacional de Salud (INS). "
        + instruccion
    },
    {
      role: "user",
      content: `Solicitud (${tipo}):\n${serializarPayload(contenido)}`
    }
  ];
}

Deno.serve(async (request: Request) => {
  if (request.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  if (request.method !== "POST") {
    return jsonResponse({ error: "Método no permitido" }, 405);
  }

  try {
    let body;
    try {
      body = await request.json();
    } catch {
      return jsonResponse({ error: "El cuerpo de la solicitud no es JSON válido" }, 400);
    }
    const accion = body?.accion;
    const tipo = body?.tipo;
    if (accion !== "informe_gerencial_trimestral"
      && !["actividad", "indicador", "supuestos", "foda_came"].includes(tipo)) {
      return jsonResponse({ error: "Acción no reconocida" }, 400);
    }

    if (accion === "informe_gerencial_trimestral"
      && (!body?.payload || typeof body.payload !== "object" || Array.isArray(body.payload))) {
      return jsonResponse({ error: "El payload del informe es obligatorio" }, 400);
    }

    if (accion === "informe_gerencial_trimestral"
      && (!body.payload.resumen_estructurado
        || typeof body.payload.resumen_estructurado !== "object"
        || Array.isArray(body.payload.resumen_estructurado)
        || typeof body.payload.guia_editorial_base !== "string"
        || !body.payload.guia_editorial_base.trim()
        || typeof body.payload.instrucciones_estructura !== "string"
        || !body.payload.instrucciones_estructura.trim())) {
      return jsonResponse({ error: "El informe requiere resumen estructurado, guía editorial e instrucciones." }, 400);
    }

    if (accion === "informe_gerencial_trimestral"
      && esFinalizacionInforme(body.payload.instrucciones_estructura)
      && (typeof body.payload.resumenActualEditor !== "string" || !body.payload.resumenActualEditor.trim())) {
      return jsonResponse({ error: "La finalización requiere el borrador anterior." }, 400);
    }

    if (accion !== "informe_gerencial_trimestral") {
      const campoRequerido = tipo === "indicador"
        ? body.descripcionActividad
        : tipo === "supuestos"
          ? body.descripcionActividad || body.borrador
          : body.borrador;
      if (typeof campoRequerido !== "string" || !campoRequerido.trim()) {
        const error = tipo === "actividad"
          ? "El borrador de la actividad es obligatorio"
          : tipo === "indicador"
            ? "La descripción de la actividad es obligatoria"
            : tipo === "supuestos"
              ? "La descripción de la actividad o el borrador es obligatorio"
              : "El contenido de la solicitud FODA-CAME es obligatorio";
        return jsonResponse({ error }, 400);
      }
    }

    const messages = accion === "informe_gerencial_trimestral"
      ? construirMensajes(body.payload)
      : construirMensajesActividad(tipo, body);
    const bytesContenido = new TextEncoder().encode(JSON.stringify(messages)).length;
    if (bytesContenido > MAX_CONTENIDO_BYTES) {
      return jsonResponse({
        error: "Los datos superan el límite permitido para la solicitud de IA. Reduce el volumen de información antes de intentarlo nuevamente.",
        codigo: "ENTRADA_DEMASIADO_GRANDE",
      }, 413);
    }
    const apiKey = Deno.env.get("DEEPSEEK_API_KEY");
    if (!apiKey) {
      return jsonResponse({ error: "Falta el secreto DEEPSEEK_API_KEY" }, 500);
    }

    const providerResponse = await fetch(DEEPSEEK_URL, {
      method: "POST",
      headers: {
        "Authorization": `Bearer ${apiKey}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({
        model: DEEPSEEK_MODEL,
        messages,
        thinking: { type: "disabled" },
        temperature: 0.2,
        max_tokens: 12000,
        stream: false,
      }),
    });

    const responseText = await providerResponse.text();
    if (!providerResponse.ok) {
      return jsonResponse({
        error: providerResponse.status === 402
          ? "El proveedor de IA no tiene saldo disponible."
          : `El proveedor de IA rechazó la solicitud (HTTP ${providerResponse.status}).`,
        codigo: "ERROR_PROVEEDOR",
        estado_proveedor: providerResponse.status,
      }, 502);
    }

    let providerData: {
      choices?: Array<{ finish_reason?: string; message?: { content?: unknown } }>;
      usage?: { prompt_tokens?: number; completion_tokens?: number; total_tokens?: number };
      model?: string;
    };
    try {
      providerData = JSON.parse(responseText);
    } catch {
      return jsonResponse({ error: "El proveedor devolvió JSON inválido" }, 502);
    }

    const choice = providerData?.choices?.[0];
    if (choice?.finish_reason !== "stop") {
      return jsonResponse({
        error: choice?.finish_reason === "length"
          ? "La respuesta de IA quedó incompleta por el límite de generación."
          : "El proveedor de IA no finalizó la respuesta correctamente.",
        codigo: "RESPUESTA_INCOMPLETA",
        motivo_finalizacion: choice?.finish_reason || "desconocido",
      }, 502);
    }
    const contenido = choice.message?.content;
    const redaccion = typeof contenido === "string" ? contenido.trim() : "";
    if (!redaccion) {
      return jsonResponse({ error: "El proveedor no devolvió redacción" }, 502);
    }

    return jsonResponse({
      redaccion,
      resultado: redaccion,
      texto: redaccion,
      informe: redaccion,
      respuesta: redaccion,
      contenido: redaccion,
      diagnostico: {
        modelo: providerData.model || DEEPSEEK_MODEL,
        motivo_finalizacion: choice.finish_reason,
        tokens_entrada: providerData.usage?.prompt_tokens ?? null,
        tokens_salida: providerData.usage?.completion_tokens ?? null,
        tokens_totales: providerData.usage?.total_tokens ?? null,
      },
    });
  } catch (error) {
    const mensaje = error instanceof Error ? error.message : String(error);
    return jsonResponse({ error: "Error interno", detalle: mensaje }, 500);
  }
});
