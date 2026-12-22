import assert from "node:assert/strict";
import { test } from "node:test";

let handler;
globalThis.Deno = {
  serve: (fn) => { handler = fn; },
  env: { get: () => "clave-de-prueba" },
};
await import("./index.ts");

const solicitud = (body) => new Request("http://localhost", {
  method: "POST",
  headers: { "Content-Type": "application/json" },
  body: JSON.stringify(body),
});

test("informe envía los datos una sola vez y conserva los alias", async () => {
  let llamada;
  globalThis.fetch = async (_url, options) => {
    llamada = JSON.parse(options.body);
    return Response.json({
      model: "modelo-prueba",
      choices: [{ finish_reason: "stop", message: { content: "# Informe" } }],
      usage: { prompt_tokens: 10, completion_tokens: 5, total_tokens: 15 },
    });
  };
  const response = await handler(solicitud({
    accion: "informe_gerencial_trimestral",
    payload: {
      instrucciones_estructura: "Seguir guía",
      guia_editorial_base: "Guía de prueba",
      resumen_estructurado: { dato_unico: "MARCADOR_DE_PRUEBA" },
      evaluacionOperativa: ["NO_ENVIAR_DUPLICADO"],
    },
  }));
  const body = await response.json();
  const prompt = llamada.messages[1].content;
  assert.equal(response.status, 200);
  assert.equal(prompt.split("MARCADOR_DE_PRUEBA").length - 1, 1);
  assert.ok(!prompt.includes("NO_ENVIAR_DUPLICADO"));
  assert.ok(!prompt.includes("siete apartados"));
  assert.equal(body.redaccion, "# Informe");
  assert.equal(body.resultado, body.redaccion);
  assert.equal(body.diagnostico.motivo_finalizacion, "stop");
  assert.equal(body.diagnostico.tokens_salida, 5);
});

test("rechaza datos demasiado grandes sin llamar al proveedor", async () => {
  let llamado = false;
  globalThis.fetch = async () => { llamado = true; throw new Error("No debe llamarse"); };
  const response = await handler(solicitud({
    accion: "informe_gerencial_trimestral",
    payload: {
      guia_editorial_base: "Guía",
      instrucciones_estructura: "Instrucciones",
      resumen_estructurado: { datos: "á".repeat(90_000) },
    },
  }));
  assert.equal(response.status, 413);
  assert.equal((await response.json()).codigo, "ENTRADA_DEMASIADO_GRANDE");
  assert.equal(llamado, false);
});

test("rechaza una respuesta incompleta o sin motivo de finalización", async () => {
  for (const motivo of ["length", undefined]) {
    globalThis.fetch = async () => Response.json({
      choices: [{ finish_reason: motivo, message: { content: "Texto parcial" } }],
    });
    const response = await handler(solicitud({ tipo: "actividad", borrador: "Actividad" }));
    assert.equal(response.status, 502);
    assert.equal((await response.json()).codigo, "RESPUESTA_INCOMPLETA");
  }
});

test("informa errores del proveedor sin exponer su respuesta", async () => {
  globalThis.fetch = async () => new Response("detalle privado", { status: 402 });
  const response = await handler(solicitud({ tipo: "indicador", descripcionActividad: "Actividad" }));
  const body = await response.json();
  assert.equal(response.status, 502);
  assert.equal(body.estado_proveedor, 402);
  assert.match(body.error, /saldo/);
  assert.ok(!JSON.stringify(body).includes("detalle privado"));
});

test("rechaza JSON inválido y conserva el flujo de FODA", async () => {
  const invalida = await handler(new Request("http://localhost", { method: "POST", body: "{" }));
  assert.equal(invalida.status, 400);
  const sinGuia = await handler(solicitud({
    accion: "informe_gerencial_trimestral",
    payload: { resumen_estructurado: {} },
  }));
  assert.equal(sinGuia.status, 400);
  globalThis.fetch = async () => Response.json({
    choices: [{ finish_reason: "stop", message: { content: '{"fortaleza":[]}' } }],
  });
  const response = await handler(solicitud({ tipo: "foda_came", borrador: "{}" }));
  assert.equal(response.status, 200);
  assert.equal((await response.json()).resultado, '{"fortaleza":[]}');
});
