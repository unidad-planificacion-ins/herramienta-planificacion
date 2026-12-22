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
const contexto = vm.createContext({
  actividadesCache: [],
  ciclosList: [{ id: "ciclo", anio: 2026 }],
  obtenerMarcoNormativoInforme: () => [],
});
vm.runInContext(
  fragmento("const GUIA_BASE_EDITORIAL_PREDETERMINADA =", "const GUIA_BASE_EDITORIAL_EJEMPLO =")
  + "\nglobalThis.guia = GUIA_BASE_EDITORIAL_PREDETERMINADA;\n"
  + fragmento("function mostrarRespuestaIARechazada(", "function escaparTextoGraficaInforme(")
  + fragmento("function obtenerActividadIdsVinculadasEvidencia(", "function evidenciaVinculadaAActividad(")
  + fragmento("function extraerApartadosGuiaEditorial(", "function construirResumenGerencialEstructurado(")
  + fragmento("function construirResumenGerencialEstructurado(", "async function llamarAsistentePoaIA(")
  + fragmento("async function llamarAsistentePoaIA(", 'document.addEventListener("DOMContentLoaded", () => {'),
  contexto,
);

function resumen() {
  return {
    metricas_cumplimiento: { total_registros_evaluados: 0, registros_con_avance: 0, promedio_acotado_100: null },
    matriz_cumplimiento_por_unidad: [],
    actividades_planificadas: [],
    alertas_tempranas: [],
    riesgos_sistema: [],
    anexos_seleccionados: [],
    logros_tecnicos_registrados: [],
    desviaciones_y_justificaciones: [],
    institucion: "INS",
    anio: 2026,
    trimestre: 2,
    periodo: {
      inicio_trimestre: "01/04",
      fin_trimestre: "30/06",
      inicio_acumulado: "01/01",
      fin_acumulado: "30/06",
      descripcion_acumulado: "T1 a T2",
    },
  };
}

test("respaldo respeta el índice de ocho apartados y conserva el formato anterior", () => {
  const base = contexto.construirBorradorRespaldoGerencial(resumen(), "fecha");
  const adaptado = contexto.ajustarRespaldoALaGuia(base, contexto.guia);
  assert.equal((adaptado.match(/^# /gm) || []).length, 8);
  assert.equal(contexto.cumpleEstructuraInformeGerencial(adaptado, contexto.guia), true);
  assert.equal(contexto.cumpleContratoEditorialInformeGerencial(adaptado, contexto.guia), true);
  assert.equal(contexto.cumpleEstructuraInformeGerencial(base, ""), true);
  assert.match(adaptado, /Verificar con la unidad responsable/);
});

test("rechaza apartados desconocidos y cantidades incompatibles", () => {
  const base = contexto.construirBorradorRespaldoGerencial(resumen(), "fecha");
  assert.throws(() => contexto.ajustarRespaldoALaGuia(base, "ÍNDICE ESTRUCTURADO\n1. Otro apartado\nTONO"), /no admite/);
  const adaptado = contexto.ajustarRespaldoALaGuia(base, contexto.guia);
  const guiaCinco = contexto.guia.replaceAll("exactamente 4 conclusiones", "exactamente 5 conclusiones")
    .replaceAll("exactamente cuatro conclusiones", "exactamente cinco conclusiones");
  assert.equal(contexto.cumpleContratoEditorialInformeGerencial(adaptado, guiaCinco), false);
});

test("respaldo incluye los estados de semáforo sin inventar datos", () => {
  const datos = resumen();
  datos.metricas_cumplimiento.total_registros_evaluados = 7;
  datos.semaforos = {
    finalizadas_100_anual: 1, en_curso: 2, en_atencion: 1, con_retraso: 1, sin_registro_omision: 1,
  };
  const guia = contexto.guia.replace("4. Análisis de desviaciones", "4. Estado de Semáforo\n5. Análisis de desviaciones")
    .replace("5. Gestión de riesgos", "6. Gestión de riesgos")
    .replace("6. Conclusiones", "7. Conclusiones")
    .replace("7. Recomendaciones", "8. Recomendaciones")
    .replace("8. Índice de anexos", "9. Índice de anexos");
  const base = contexto.construirBorradorRespaldoGerencial(datos, "fecha");
  const texto = contexto.ajustarRespaldoALaGuia(base, guia, datos);
  assert.equal(contexto.cumpleEstructuraInformeGerencial(texto, guia), true);
  assert.equal(contexto.cumpleContratoEditorialInformeGerencial(texto, guia), true);
  assert.match(texto, /Distribución de 6 de 7 evaluaciones/);
  assert.match(texto, /• En curso: 2 — estado de ejecución en curso\./);
  assert.match(texto, /Evaluaciones fuera de estas categorías: 1/);
  assert.match(contexto.ajustarRespaldoALaGuia(base, guia), /No se dispone de una distribución válida/);
  datos.semaforos.en_curso = 20;
  assert.match(contexto.ajustarRespaldoALaGuia(base, guia, datos), /No se dispone de una distribución válida/);
});

test("informe exige confirmación de finalización y distingue respuestas antiguas o incompletas", async () => {
  contexto.sb = { auth: { getSession: async () => ({ data: { session: { access_token: "prueba" } } }) } };
  let respuesta = { redaccion: "Informe", diagnostico: { motivo_finalizacion: "stop" } };
  contexto.fetch = async () => ({ ok: true, json: async () => respuesta });
  assert.equal(await contexto.llamarAsistentePoaIA({}), "Informe");
  respuesta = { redaccion: "Informe" };
  await assert.rejects(contexto.llamarAsistentePoaIA({}), /función actualizada esté desplegada en Supabase/);
  respuesta = { redaccion: "Informe", diagnostico: { motivo_finalizacion: "length" } };
  await assert.rejects(contexto.llamarAsistentePoaIA({}), /respuesta no está completa/);
});

test("la respuesta rechazada queda disponible solo para revisión y se limpia al iniciar otro intento", () => {
  const detalle = { open: true, hidden: true };
  const campo = { value: "" };
  contexto.document = { getElementById: (id) => id === "detalle-respuesta-ia-rechazada" ? detalle : campo };
  contexto.mostrarRespuestaIARechazada("Texto no validado");
  assert.equal(detalle.hidden, false);
  assert.equal(detalle.open, false);
  assert.equal(campo.value, "Texto no validado");
  contexto.mostrarRespuestaIARechazada("");
  assert.equal(detalle.hidden, true);
  assert.equal(campo.value, "");
  delete contexto.document;
});

test("detecta secciones vacías, duplicadas y párrafos repetidos", () => {
  const base = contexto.construirBorradorRespaldoGerencial(resumen(), "fecha");
  const texto = contexto.ajustarRespaldoALaGuia(base, contexto.guia);
  assert.equal(contexto.cumpleEstructuraInformeGerencial(texto + "\n# 8. Índice de anexos\nContenido", contexto.guia), false);
  const vacio = texto.replace(/(# 1\. Datos generales e introducción\n)[\s\S]*?(?=# 2\.)/, "$1");
  assert.equal(contexto.cumpleEstructuraInformeGerencial(vacio, contexto.guia), false);
  const parrafo = "Una observación institucional con suficiente información para probar la detección de párrafos duplicados en el informe completo.";
  assert.equal(contexto.cumpleContratoEditorialInformeGerencial(`${texto}\n\n${parrafo}\n\n${parrafo}`, contexto.guia), false);
  assert.match(contexto.diagnosticarEstructuraInformeGerencial(vacio, contexto.guia), /sin contenido/);
  assert.match(contexto.diagnosticarContratoEditorialInformeGerencial(`${texto}\n\n${parrafo}\n\n${parrafo}`, contexto.guia), /repetidos/);
  const faltante = texto.replace(/^Conclusión 4:.*$/m, "");
  assert.match(contexto.diagnosticarContratoEditorialInformeGerencial(faltante, contexto.guia), /exige 4 conclusiones y se detectaron 3/);
  const conNegritas = texto.replace(/^(Conclusión [1-4]:)/gm, "**$1**");
  assert.equal(contexto.cumpleContratoEditorialInformeGerencial(conNegritas, contexto.guia), true);
});

test("normaliza apartados de segundo nivel solo cuando coinciden con la guía y su orden", () => {
  const guia = contexto.guia.replace("4. Análisis de desviaciones", "4. Estado de Semáforo\n5. Análisis de desviaciones")
    .replace("5. Gestión de riesgos", "6. Gestión de riesgos")
    .replace("6. Conclusiones", "7. Conclusiones")
    .replace("7. Recomendaciones", "8. Recomendaciones")
    .replace("8. Índice de anexos", "9. Índice de anexos");
  const datos = resumen();
  const base = contexto.ajustarRespaldoALaGuia(contexto.construirBorradorRespaldoGerencial(datos, "fecha"), guia, datos);
  const conTitulo = "# Informe gerencial\n\n" + base.replace(/^# /gm, "## ");
  assert.match(contexto.diagnosticarEstructuraInformeGerencial(conTitulo, guia), /se recibieron 1 \(9 subtítulos/);
  const normalizado = contexto.normalizarEncabezadosInformeGerencial(conTitulo, guia);
  assert.match(normalizado, /^\*\*Informe gerencial\*\*/);
  assert.equal(contexto.cumpleEstructuraInformeGerencial(normalizado, guia), true);
  assert.equal(contexto.cumpleContratoEditorialInformeGerencial(normalizado, guia), true);
  const conTituloPrincipalExtra = "# Informe gerencial\n\n" + base;
  assert.equal(contexto.cumpleEstructuraInformeGerencial(
    contexto.normalizarEncabezadosInformeGerencial(conTituloPrincipalExtra, guia), guia), true);
  const primerApartadoPrincipal = base.replace(/^# ([2-9]\.)/gm, "## $1");
  assert.equal(contexto.cumpleEstructuraInformeGerencial(
    contexto.normalizarEncabezadosInformeGerencial(primerApartadoPrincipal, guia), guia), true);
  const ambiguo = conTitulo.replace("## 4. Estado de Semáforo", "## 4. Otro apartado");
  assert.equal(contexto.normalizarEncabezadosInformeGerencial(ambiguo, guia), ambiguo);
  const duplicado = conTitulo + "\n## 4. Estado de Semáforo\nDuplicado";
  assert.equal(contexto.normalizarEncabezadosInformeGerencial(duplicado, guia), duplicado);
  const extraFinal = base + "\n# Otro apartado\nContenido";
  assert.equal(contexto.normalizarEncabezadosInformeGerencial(extraFinal, guia), extraFinal);
  const seccionExtraInicial = "# Otro apartado\nContenido\n\n" + base;
  assert.equal(contexto.normalizarEncabezadosInformeGerencial(seccionExtraInicial, guia), seccionExtraInicial);
});

test("no atribuye porcentajes ajenos ni la meta del 100% a la proporción finalizada", () => {
  const datos = {
    metricas_cumplimiento: { total_registros_evaluados: 100, promedio_acotado_100: 82.3 },
    semaforos: { finalizadas_100_anual: 57 },
  };
  assert.equal(contexto.cumpleCongruenciaInformeGerencial(
    "57 actividades finalizadas; el promedio de avance fue 82.3%.", datos), true);
  assert.equal(contexto.cumpleCongruenciaInformeGerencial(
    "57 actividades alcanzaron el 100% de la meta y el promedio fue 82.3%.", datos), true);
  const ambosPromedios = "cumplimiento acumulado acotado a 100 % promedia 82,3 % sobre 93 registros evaluados; el promedio sin acotar es 99,4 %";
  assert.equal(contexto.cumpleCongruenciaInformeGerencial(ambosPromedios, datos), true);
  assert.match(contexto.diagnosticarCongruenciaInformeGerencial(ambosPromedios.replace("82,3", "80,0"), datos),
    /detectado \(80%\).*corte \(82\.3%\)/);
  assert.equal(contexto.cumpleCongruenciaInformeGerencial("El avance promedio sin acotar es 99,4 %.", datos), true);
  const valorAnterior = "El avance acumulado es de 82,3 % en promedio simple acotado (93,8 % sin acotar, solo referencia).";
  assert.equal(contexto.cumpleCongruenciaInformeGerencial(valorAnterior, datos), true);
  assert.match(contexto.diagnosticarCongruenciaInformeGerencial(valorAnterior.replace("82,3", "80,0"), datos),
    /detectado \(80%\).*corte \(82\.3%\)/);
  assert.equal(contexto.cumpleCongruenciaInformeGerencial("El avance tiene un promedio acotado al 100 %.", datos), true);
  assert.equal(contexto.cumpleCongruenciaInformeGerencial("El avance promedio de la unidad fue 50%.", datos), true);
  assert.match(contexto.diagnosticarCongruenciaInformeGerencial("El avance promedio institucional fue 50%.", datos),
    /detectado \(50%\).*corte \(82\.3%\).*Fragmento detectado/);
  assert.match(contexto.diagnosticarCongruenciaInformeGerencial(
    "El avance promedio de la unidad fue 50%.\nEl avance promedio institucional fue 60%.", datos),
  /detectado \(60%\)/);
  assert.equal(contexto.cumpleCongruenciaInformeGerencial(
    "**Finalizadas (100 % anual): 57 actividades**; **En curso: 3 actividades**.", datos), true);
  assert.equal(contexto.cumpleCongruenciaInformeGerencial(
    "57 de 93 actividades finalizadas al 100 % anual.", datos), true);
  assert.equal(contexto.cumpleCongruenciaInformeGerencial("Finalizadas: 57 (57.0%).", datos), true);
  assert.match(contexto.diagnosticarCongruenciaInformeGerencial("Finalizadas: 57 (60%).", datos), /porcentaje declarado/);
  assert.match(contexto.diagnosticarCongruenciaInformeGerencial("Finalizadas representan 60%.", datos), /porcentaje declarado/);
  datos.semaforos.finalizadas_100_anual = null;
  assert.equal(contexto.cumpleCongruenciaInformeGerencial("Finalizadas: 57%.", datos), true);
});

test("respaldo no exagera datos faltantes de riesgos ni cambia la cantidad de asuntos presentados", () => {
  const datos = resumen();
  datos.metricas_cumplimiento.total_registros_evaluados = 5;
  datos.alertas_tempranas = Array.from({ length: 5 }, () => ({}));
  datos.riesgos_sistema = [{ exposicion: 5, controles: "Control registrado", acciones_tomadas_contingencia: "" }];
  const texto = contexto.construirBorradorRespaldoGerencial(datos, "fecha");
  assert.match(texto, /ninguno reúne información disponible de exposición, control clave y acción de contingencia/);
  assert.match(texto, /5 alertas de seguimiento aparecen en los estados recibidos; consulte los asuntos priorizados/);
  assert.doesNotMatch(texto, /se presentan las 4/);
});

test("distingue trimestre futuro, en curso y concluido sin afirmar un corte histórico", () => {
  const construir = (fechaConsulta) => contexto.construirResumenGerencialEstructurado({
    trim: 4, cicloId: "ciclo", fechaConsulta,
  });
  const futuro = construir(new Date(2026, 8, 30));
  const enCurso = construir(new Date(2026, 11, 21));
  const ultimoDia = construir(new Date(2026, 11, 31));
  const concluido = construir(new Date(2027, 0, 1));
  assert.equal(futuro.periodo.estado_trimestre, "no_iniciado");
  assert.equal(enCurso.periodo.estado_trimestre, "en_curso");
  assert.equal(ultimoDia.periodo.estado_trimestre, "en_curso");
  assert.equal(concluido.periodo.estado_trimestre, "concluido");
  assert.match(enCurso.periodo.fin_trimestre, /31 de diciembre de 2026/);
  assert.match(enCurso.periodo.nota_consulta, /no constituyen una instantánea histórica/);
  assert.match(enCurso.fuentes_datos.evaluaciones_y_avance, /Tablero PAO/);
  assert.match(enCurso.metricas_cumplimiento.metodologia, /no ponderados/);
  const borrador = contexto.construirBorradorRespaldoGerencial(enCurso, enCurso.periodo.fecha_consulta);
  assert.match(borrador, /Trimestre en curso; resultado preliminar/);
  assert.match(borrador, /Período acumulado programado/);
  assert.match(borrador, /Fuentes de referencia/);
  assert.equal(contexto.cumpleEstructuraInformeGerencial(borrador, ""), true);
  assert.equal(contexto.cumpleContratoEditorialInformeGerencial(borrador, ""), true);
  assert.match(contexto.insertarAvisoPeriodoInforme("# 1. Datos\nTexto", concluido.periodo), /Trimestre concluido/);
  const paraIA = contexto.prepararResumenParaIA(enCurso, []);
  assert.equal(paraIA.periodo.estado_trimestre, "en_curso");
  assert.equal(paraIA.fuentes_datos.riesgos, "Matriz de riesgos disponible del ciclo");
  contexto.ciclosList = [{ id: "ciclo", anio: null }];
  const sinAnio = construir(new Date(2026, 11, 21));
  assert.equal(sinAnio.periodo.estado_trimestre, "desconocido");
  assert.match(contexto.advertenciasInformeGerencial("", sinAnio).join(" "), /No se pudo determinar el estado del trimestre/);
  contexto.ciclosList = [{ id: "ciclo", anio: 2026 }];
});

test("advierte sin rechazar riesgos incompletos y conteos explícitos incompatibles", () => {
  const datos = resumen();
  datos.periodo.estado_trimestre = "en_curso";
  datos.metricas_cumplimiento.total_registros_evaluados = 10;
  datos.metricas_cumplimiento.registros_con_avance = 10;
  datos.semaforos = { finalizadas_100_anual: 6, en_curso: 1, en_atencion: 1, con_retraso: 2 };
  datos.riesgos_sistema = [
    { exposicion: 0, controles: "Control", acciones_tomadas_contingencia: "Acción" },
    { exposicion: 4, controles: "Control", acciones_tomadas_contingencia: "No registrada" },
  ];
  const avisos = contexto.advertenciasInformeGerencial("7 de 10 actividades finalizadas.", datos);
  assert.equal(avisos.length, 3);
  assert.match(avisos.join(" "), /trimestre.*curso/i);
  assert.match(avisos.join(" "), /1 de 2 riesgos/);
  assert.match(avisos.join(" "), /conteo declarado de finalizadas/);
  const correcto = contexto.advertenciasInformeGerencial("6 de 10 actividades finalizadas.", datos);
  assert.equal(correcto.some((aviso) => aviso.includes("conteo declarado")), false);
  const otroDenominador = contexto.advertenciasInformeGerencial("3 de 5 actividades finalizadas.", datos);
  assert.equal(otroDenominador.some((aviso) => aviso.includes("conteo declarado")), false);
  datos.metricas_cumplimiento.registros_con_avance = 6;
  assert.match(contexto.advertenciasInformeGerencial("4 registros no presentan avance al corte.", datos).join(" "),
    /atribuye las exclusiones a falta de avance/);
  assert.doesNotMatch(contexto.advertenciasInformeGerencial("3 registros no presentan avance al corte.", datos).join(" "),
    /atribuye las exclusiones a falta de avance/);
  datos.matriz_cumplimiento_por_unidad = [
    { estado: "Con retraso", justificaciones: [] },
    { estado: "En atención", justificaciones: [{ justificacion: "Registrada" }] },
  ];
  datos.riesgos_sistema = [];
  const sinDatos = contexto.advertenciasInformeGerencial("", datos).join(" ");
  assert.match(sinDatos, /No se recibieron riesgos/);
  assert.match(sinDatos, /Actividades en retraso o atención sin justificación vinculada en los datos recibidos: 1/);
});

test("el respaldo no corta el detalle de una actividad", () => {
  const datos = resumen();
  const actividad = "Actividad extensa ".repeat(20);
  datos.matriz_cumplimiento_por_unidad = [{
    actividad, unidad: "Unidad", estado: "Con retraso", justificaciones: [], medios_verificacion: [],
  }];
  const texto = contexto.construirBorradorRespaldoGerencial(datos, "fecha");
  assert.ok(texto.includes(actividad.trim()));
});

test("conserva evidencias y justificaciones aunque la actividad no esté en caché", () => {
  contexto.actividadesCache = [];
  const evalData = [{
    actividad_id: "sin-cache",
    actividad: "Actividad de prueba",
    semaforo_calculado: "En curso",
    pct_cumplimiento_corte: 50,
    pct_cumplimiento_corte_acotado: 50,
  }];
  const evData = [
    { actividad_poa_id: "sin-cache", categoria: "evidencia_cumplimiento", titulo: "EVIDENCIA_UNICA" },
    { actividad_poa_id: "sin-cache", categoria: "justificacion", descripcion_narrativa: "CAUSA_DOCUMENTADA" },
    { actividad_poa_id: "sin-evaluacion", categoria: "evidencia_cumplimiento", titulo: "EVIDENCIA_SIN_MATRIZ" },
    { categoria: "evidencia_cumplimiento", titulo: "EVIDENCIA_SIN_VINCULO" },
  ];
  const estructurado = contexto.construirResumenGerencialEstructurado({
    trim: 1, cicloId: "ciclo", evalData, evData,
  });
  const paraIA = contexto.prepararResumenParaIA(estructurado, evData);
  assert.equal(estructurado.metricas_cumplimiento.registros_con_avance, 1);
  assert.equal(estructurado.metricas_cumplimiento.registros_cobertura_no_verificada, 1);
  assert.match(contexto.advertenciasInformeGerencial("", estructurado).join(" "), /incluidas en el promedio sin cobertura acumulada verificable: 1/);
  const fila = paraIA.matriz_cumplimiento_por_unidad.find(item => item.actividad_id === "sin-cache");
  assert.equal(fila.medios_verificacion[0].titulo, "EVIDENCIA_UNICA");
  assert.equal(fila.justificaciones[0].justificacion, "CAUSA_DOCUMENTADA");
  const serializado = JSON.stringify(paraIA);
  for (const marcador of ["EVIDENCIA_UNICA", "CAUSA_DOCUMENTADA", "EVIDENCIA_SIN_MATRIZ", "EVIDENCIA_SIN_VINCULO"]) {
    assert.equal(serializado.split(marcador).length - 1, 1, marcador);
  }
});

test("excluye del promedio actividades con ejecución acumulada incompleta", () => {
  contexto.actividadesCache = [{
    id: "actividad-parcial", actividad: "Actividad de prueba",
    prog_t1: 1, prog_t2: 1, real_t1: 1, real_t2: null,
  }];
  const evaluar = () => contexto.construirResumenGerencialEstructurado({
    trim: 2, cicloId: "ciclo",
    evalData: [{ actividad_id: "actividad-parcial", semaforo_calculado: "En atención",
      pct_cumplimiento_corte: 50, pct_cumplimiento_corte_acotado: 50 }],
  });
  const parcial = evaluar();
  assert.equal(parcial.metricas_cumplimiento.total_registros_evaluados, 1);
  assert.equal(parcial.metricas_cumplimiento.registros_con_avance, 0);
  assert.equal(parcial.metricas_cumplimiento.promedio_acotado_100, null);
  assert.equal(parcial.matriz_cumplimiento_por_unidad[0].cumplimiento_acumulado_acotado_pct, null);
  assert.match(contexto.advertenciasInformeGerencial("", parcial).join(" "), /Evaluaciones excluidas del promedio.*: 1/);
  assert.match(parcial.datos_del_corte.nota, /quedar fuera no implica ausencia de ejecución/i);
  const borrador = contexto.construirBorradorRespaldoGerencial(parcial, parcial.periodo.fecha_consulta);
  assert.match(borrador, /Cobertura del promedio:\*\* 0 de 1 evaluaciones/);
  assert.match(borrador, /La exclusión no implica ausencia de ejecución/);
  contexto.actividadesCache[0].real_t2 = 0;
  const completo = evaluar();
  assert.equal(completo.metricas_cumplimiento.registros_con_avance, 1);
  assert.equal(completo.metricas_cumplimiento.promedio_acotado_100, 50);
  assert.equal(completo.matriz_cumplimiento_por_unidad[0].cumplimiento_acumulado_acotado_pct, 50);
  contexto.actividadesCache = [];
});
