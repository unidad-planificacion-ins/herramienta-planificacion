const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

const DEEPSEEK_URL = "https://api.deepseek.com/chat/completions";
const DEEPSEEK_MODEL = "deepseek-chat";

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
  return JSON.stringify(payload ?? {}, null, 2).slice(0, 180_000);
}

function construirMensajes(payload: Record<string, unknown>) {
  const instrucciones = String(payload.instrucciones_estructura || "");
  const resumen = payload.resumen_estructurado || {};
  const enfoque = String(payload.enfoque_especial || "").trim();
  const solicitudGrafica = String(payload.solicitud_grafica || "").trim();
  const guia = String(payload.guia_editorial_base || "").trim();

  return [
    {
      role: "system",
      content:
        "Eres el asistente editorial de planificación del Instituto Nacional de Salud (INS). "
        + "Redacta únicamente el informe solicitado con datos verificables. "
        + "No inventes cifras, causas, responsables, fechas, evidencias ni resultados. "
        + "No uses información anterior ni conocimiento externo. "
        + "Si falta un dato, indícalo como no disponible. "
        + "Respeta las instrucciones de estructura y devuelve Markdown completo."
    },
    {
      role: "user",
      content:
        "GENERA EL INFORME CON ESTE PAYLOAD ACTUAL.\n\n"
        + `INSTRUCCIONES DE ESTRUCTURA:\n${instrucciones}\n\n`
        + `GUÍA BASE EDITORIAL:\n${guia || "No proporcionada"}\n\n`
        + `ENFOQUE PARTICULAR:\n${enfoque || "No proporcionado"}\n\n`
        + `SOLICITUD GRÁFICA:\n${solicitudGrafica || "No proporcionada"}\n\n`
        + "RESUMEN ESTRUCTURADO Y DATOS DEL CORTE:\n"
        + serializarPayload(resumen)
        + "\n\nPAYLOAD COMPLETO:\n"
        + serializarPayload(payload)
        + "\n\n"
        + "Devuelve el informe completo con los siete apartados, conclusiones, recomendaciones "
        + "e índice de anexos. Usa exclusivamente los datos del payload."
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
    const body = await request.json();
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
        temperature: 0.2,
        max_tokens: 12000,
        stream: false,
      }),
    });

    const responseText = await providerResponse.text();
    if (!providerResponse.ok) {
      return jsonResponse({
        error: `Proveedor IA HTTP ${providerResponse.status}`,
        detalle: responseText.slice(0, 1000),
      }, 502);
    }

    let providerData: {
      choices?: Array<{ message?: { content?: string } }>;
    };
    try {
      providerData = JSON.parse(responseText);
    } catch {
      return jsonResponse({ error: "El proveedor devolvió JSON inválido" }, 502);
    }

    const redaccion = providerData?.choices?.[0]?.message?.content?.trim();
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
    });
  } catch (error) {
    const mensaje = error instanceof Error ? error.message : String(error);
    return jsonResponse({ error: "Error interno", detalle: mensaje }, 500);
  }
});
