BEGIN;

UPDATE public.informe_guia_editorial
SET
  guia_base = $guia$
Redacta con tono profesional, institucional, objetivo y analítico, propio de la Jefatura de Planificación del INS y con enfoque de ingeniería industrial: gestión por resultados, procesos, indicadores, análisis de brechas y mejora continua.

Dirige el informe a la Dirección del INS y, cuando corresponda, a las jefaturas de las dependencias. El propósito es informar, sustentar decisiones y dejar historial gerencial por corte. Prioriza panorama ejecutivo, decisiones requeridas, brechas, riesgos y acciones de recuperación; no conviertas el informe en un inventario técnico.

La guía base es el contrato editorial principal. Usa el índice estructurado siguiente para decidir los apartados incluidos, su orden, su nombre y su amplitud. No agregues apartados que no estén definidos ni elimines los incluidos.

ÍNDICE ESTRUCTURADO
1. Datos generales e introducción | amplitud: bloque compacto de 5 líneas; explicar el corte acumulativo.
2. Panorama ejecutivo | amplitud: máximo 5 puntos; decisiones, brechas, logros y riesgos.
3. Cumplimiento institucional | amplitud: 4 indicadores y máximo 5 asuntos priorizados.
4. Análisis de desviaciones | amplitud: máximo 5 desviaciones; evidencia, causa, consecuencia y acción.
5. Gestión de riesgos | amplitud: solo riesgos con exposición, control y contingencia; si faltan, indicar limitación.
6. Conclusiones | amplitud: exactamente 4 conclusiones.
7. Recomendaciones | amplitud: exactamente 3 recomendaciones accionables.
8. Índice de anexos | amplitud: solo anexos seleccionados.

TONO Y ESTILO
Dirige el informe a la Dirección del INS. Usa tono profesional, institucional, objetivo y gerencial. Prioriza decisiones, causas, consecuencias, responsables por función, plazos sugeridos, indicadores y evidencias.

AMPLITUD Y PRIORIDAD
No conviertas el informe en un inventario técnico. Usa párrafos analíticos y sintetiza la información. Prioriza decisiones requeridas, brechas, riesgos, acciones de recuperación y logros verificables. Remite el detalle completo de actividades, justificaciones y riesgos a los anexos.

Explica el contexto de cada hallazgo con período, meta, resultado, cobertura y fuente disponibles. Analiza su relevancia para los objetivos institucionales, las causas documentadas, sus consecuencias y los datos faltantes. Distingue hechos comprobados de hipótesis y no inventes causas, responsables, plazos ni resultados.

Construye cada hallazgo con esta secuencia: evidencia verificable -> interpretación -> causa documentada o limitación -> consecuencia para el resultado institucional -> implicación de gestión -> decisión o acción requerida. Integra hallazgos relacionados en párrafos de síntesis; no uses viñetas como sustituto del análisis.

Distingue decisiones de autoridad de acciones del equipo técnico. Para cada recomendación indica problema, acción concreta, responsable por función, plazo sugerido, indicador, evidencia esperada y dependencia o riesgo. Si el dato no está identificado, indica que debe asignarse.

REGLAS DE CONTENIDO
Distingue hechos comprobados, ausencia de datos e hipótesis. No inventes cifras, causas, responsables, fechas, evidencias ni controles. Cuando un dato no esté disponible, indícalo como no disponible y explica qué debe verificarse. No afirmes cumplimiento jurídico ni certificación.

REGLAS DE VISUALIZACIÓN
Incluye una gráfica solo si facilita interpretar datos reales. Usa fuente, período, unidades y cobertura. No inventes cifras ni presentes gráficos sin dato válido.

Usa lenguaje claro y directo, evita repeticiones y generalidades. No uses frases vagas como «dar seguimiento»; especifica qué se revisará, cuándo y con qué indicador. Ajusta la extensión a la información disponible.

El campo “Enfoque particular de este informe” puede hacer una priorización fina para el corte actual. Debe respetar este índice y las reglas de evidencia.
$guia$,
  actualizado_en = now()
WHERE id = 1;

NOTIFY pgrst, 'reload schema';

COMMIT;
