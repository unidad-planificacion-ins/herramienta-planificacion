import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { test } from "node:test";
import vm from "node:vm";

const html = await readFile(new URL("../index.html", import.meta.url), "utf8");

function fragmento(desde, hasta) {
  const inicio = html.indexOf(desde);
  const fin = html.indexOf(hasta, inicio);
  assert.ok(inicio >= 0 && fin > inicio, `No se encontró el fragmento ${desde}`);
  return html.slice(inicio, fin);
}

function prepararEnvio({ rol = "gerencial_direccion", recepcionAbierta = true } = {}) {
  let enviarAporte;
  let aporteInsertado = null;
  let alerta = null;
  let recargoFoda = false;
  const elementos = {
    "foda-edit-id": { value: "" },
    "foda-cuadrante": { value: "fortaleza" },
    "foda-idea": { value: "Aporte desde Dirección" },
  };
  const contexto = vm.createContext({
    activeCicloId: "ciclo-2026",
    currentProfile: { unidad_id: "unidad-direccion" },
    currentUser: { id: "usuario-direccion" },
    fodaEstadoRecepcionCargado: true,
    fodaAportesAbiertos: recepcionAbierta,
    fodaAportesCache: [],
    getRolActual: () => rol,
    puedeGestionarAporteFoda: () => false,
    document: {
      getElementById(id) {
        if (id === "form-aporte-foda") {
          return { addEventListener: (_evento, handler) => { enviarAporte = handler; } };
        }
        return elementos[id];
      },
    },
    sb: {
      from(tabla) {
        assert.equal(tabla, "foda_aportes_participantes");
        return {
          insert: async aporte => {
            aporteInsertado = aporte;
            return { error: null };
          },
        };
      },
    },
    alert: mensaje => { alerta = mensaje; },
    cancelarEdicionAporteFoda: () => {},
    loadFoda: async () => { recargoFoda = true; },
  });

  vm.runInContext(
    fragmento(
      "document.getElementById('form-aporte-foda').addEventListener('submit'",
      "    async function loadFoda()",
    ),
    contexto,
  );
  return {
    enviar: () => enviarAporte({ preventDefault() {} }),
    obtenerResultado: () => ({
      aporteInsertado: aporteInsertado && JSON.parse(JSON.stringify(aporteInsertado)),
      alerta,
      recargoFoda,
    }),
  };
}

test("gerencial_direccion puede enviar un aporte propio con recepción abierta", async () => {
  const envio = prepararEnvio();
  await envio.enviar();

  assert.deepEqual(envio.obtenerResultado(), {
    aporteInsertado: {
      ciclo_id: "ciclo-2026",
      unidad_ins_id: "unidad-direccion",
      usuario_id: "usuario-direccion",
      cuadrante: "fortaleza",
      idea_bruta: "Aporte desde Dirección",
    },
    alerta: null,
    recargoFoda: true,
  });
});

test("gerencial_direccion no puede enviar aportes si la recepción está cerrada", async () => {
  const envio = prepararEnvio({ recepcionAbierta: false });
  await envio.enviar();

  assert.deepEqual(envio.obtenerResultado(), {
    aporteInsertado: null,
    alerta: "La recepción de aportes está cerrada o no se pudo verificar su estado.",
    recargoFoda: false,
  });
});

test("auditor_minsal no obtiene permiso de envío por la nueva regla", async () => {
  const envio = prepararEnvio({ rol: "auditor_minsal" });
  await envio.enviar();

  assert.deepEqual(envio.obtenerResultado(), {
    aporteInsertado: null,
    alerta: "Tu rol no tiene permiso para enviar aportes FODA.",
    recargoFoda: false,
  });
});
