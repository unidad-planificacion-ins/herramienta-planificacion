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

function crearContexto(rol, estado) {
  const boton = {
    disabled: false,
    oculto: false,
    classList: { toggle: (clase, ocultar) => { if (clase === "hidden") boton.oculto = ocultar; } },
  };
  const contexto = vm.createContext({
    activeCicloId: "ciclo",
    activeCicloEstado: "",
    ciclosList: [{ id: "ciclo", estado }],
    currentProfile: { rol },
    unidadesList: [
      { id: "unidad" },
      { id: "oficina", unidad_padre_id: "unidad" },
      { id: "otra" },
    ],
    responsabilidadesUnidadesList: [
      { unidad_id: "unidad", responsabilidad: "jefe_unidad", activa: true },
      { unidad_id: "otra", responsabilidad: "jefe_unidad", activa: false },
    ],
    document: { getElementById: id => id === "btn-nueva-actividad" ? boton : null },
  });
  vm.runInContext(
    fragmento("const TIPOS_RESPONSABILIDAD_UNIDAD =", "    };") + "    };\n"
    + fragmento("function actualizarEstadoCicloActivo()", "function ordenarUnidadesJerarquicamente(")
    + fragmento("function obtenerIdsUnidadesResponsabilidad()", "function obtenerUnidadesEditablesPorPerfil()")
    + fragmento("function obtenerIdsUnidadYDescendientes(", "function puedeEditarActividad("),
    contexto,
  );
  contexto.actualizarEstadoCicloActivo();
  return { contexto, boton };
}

test("formulación habilita estructura y avances únicamente en unidades autorizadas", () => {
  for (const rol of ["gerencial_direccion", "operativo_referente"]) {
    for (const estado of ["formulacion", "en_formulacion", "abierto"]) {
      const { contexto, boton } = crearContexto(rol, estado);
      assert.equal(contexto.puedeCrearActividad(), true, `${rol}: ${estado}`);
      assert.equal(boton.oculto, false);
      assert.equal(boton.disabled, false);
      for (const unidad of ["unidad", "oficina"]) {
        assert.equal(contexto.puedeEditarEstructuraUnidad(unidad), true);
        assert.equal(contexto.puedeRegistrarAvanceUnidad(unidad), true);
      }
      assert.equal(contexto.puedeEditarEstructuraUnidad("otra"), false);
      assert.equal(contexto.puedeRegistrarAvanceUnidad("otra"), false);
    }
  }
});

test("ejecución conserva avances pero no estructura; cerrado y auditor permanecen bloqueados", () => {
  for (const rol of ["gerencial_direccion", "operativo_referente"]) {
    for (const [estado, avance] of [["en_ejecucion", true], ["cerrado", false]]) {
      const { contexto, boton } = crearContexto(rol, estado);
      assert.equal(contexto.puedeCrearActividad(), false);
      assert.equal(boton.oculto, true);
      assert.equal(boton.disabled, true);
      assert.equal(contexto.puedeEditarEstructuraUnidad("oficina"), false);
      assert.equal(contexto.puedeRegistrarAvanceUnidad("oficina"), avance);
      assert.equal(contexto.puedeRegistrarAvanceUnidad("otra"), false);
    }
  }
  const { contexto } = crearContexto("auditor_minsal", "formulacion");
  assert.equal(contexto.puedeCrearActividad(), false);
  assert.equal(contexto.puedeEditarEstructuraUnidad("unidad"), false);
  assert.equal(contexto.puedeRegistrarAvanceUnidad("unidad"), false);
});

test("la tabla presenta las acciones correspondientes al ciclo y la unidad", () => {
  for (const [estado, unidad, editable, avance] of [
    ["formulacion", "oficina", true, true],
    ["en_ejecucion", "oficina", false, true],
    ["formulacion", "otra", false, false],
    ["cerrado", "oficina", false, false],
  ]) {
    const { contexto } = crearContexto("gerencial_direccion", estado);
    const tabla = { innerHTML: "" };
    const actividad = { id: "actividad", unidad_ins_id: unidad, actividad: "Actividad" };
    Object.assign(contexto, {
      document: { getElementById: () => tabla },
      window: { renderIconsSafe: () => {} },
      actividadesCache: [actividad],
      evidenciasCache: [],
      tiposProductoList: [],
      obtenerActividadesProcesadas: () => [actividad],
      getLocalActTpMap: () => ({}),
      obtenerTipoProductoActividad: () => null,
      escaparAtributoHtml: String,
      escapeHtml: String,
      calcularAcumuladoReal: () => 0,
      calcularSemaforoYEstado: () => ({ badgeClass: "", label: "" }),
      calcularSumaProgramada: () => 100,
      construirSubtituloMetadatos: () => "",
      actualizarContadorMatrizPOA: () => {},
    });
    vm.runInContext(
      fragmento("function renderTablaActividadesPOA()", "async function loadActividadesPOA()"),
      contexto,
    );
    contexto.renderTablaActividadesPOA();
    assert.equal(tabla.innerHTML.includes("abrirEditarActividadModal("), editable, `${estado}: ${unidad}`);
    assert.equal(tabla.innerHTML.includes("Registrar Avance Trimestral"), editable && avance, `${estado}: ${unidad}`);
    if (avance && !editable) assert.match(tabla.innerHTML, /Registrar avance trimestral sin modificar/);
    if (!avance) assert.match(tabla.innerHTML, /Solo lectura/);
  }
});
