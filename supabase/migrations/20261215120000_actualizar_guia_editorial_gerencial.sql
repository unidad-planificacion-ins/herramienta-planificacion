BEGIN;

UPDATE public.informe_guia_editorial
SET
  guia_base = $guia$
Redacta con tono profesional, institucional, objetivo y analítico, propio de la Jefatura de Planificación del INS y con enfoque de ingeniería industrial: gestión por resultados, procesos, indicadores, análisis de brechas y mejora continua.

Dirige el informe a la Dirección del INS y, cuando corresponda, a las jefaturas de las dependencias. El propósito es informar, sustentar decisiones y dejar historial gerencial por corte. Prioriza panorama ejecutivo, decisiones requeridas, brechas, riesgos y acciones de recuperación; no conviertas el informe en un inventario técnico.

Mantén la estructura institucional obligatoria: datos generales e introducción; resumen ejecutivo; panorama gerencial de cumplimiento institucional; análisis de desviaciones; gestión de riesgos; conclusiones y recomendaciones; e índice de anexos. Puedes ajustar el énfasis y añadir subtítulos opcionales, pero no elimines estos apartados.

Presenta los datos generales como un bloque compacto: institución, ciclo/corte, período trimestral, período acumulado y fecha de elaboración. Explica que el corte acumulativo comprende desde el inicio del año hasta el cierre del trimestre. No repitas conteos operativos en esa sección.

Explica el contexto de cada hallazgo con período, meta, resultado, cobertura y fuente disponibles. Analiza su relevancia para los objetivos institucionales, las causas documentadas, sus consecuencias y los datos faltantes. Distingue hechos comprobados de hipótesis y no inventes causas, responsables, plazos ni resultados.

Construye cada hallazgo con esta secuencia: evidencia verificable -> interpretación -> causa documentada o limitación -> consecuencia para el resultado institucional -> implicación de gestión -> decisión o acción requerida. Integra hallazgos relacionados en párrafos de síntesis; no uses viñetas como sustituto del análisis.

En cumplimiento institucional, inicia con una síntesis gerencial y cuatro indicadores principales: cumplimiento acumulado, cobertura de avance, actividades críticas y unidades con desviaciones. Presenta como máximo cinco asuntos prioritarios en una tabla de tres columnas: unidad/asunto, resultado/estado y decisión/acción/evidencia/indicador. Remite el detalle completo de las actividades al módulo o anexo.

Formula exactamente cuatro conclusiones y tres recomendaciones. Distingue decisiones de autoridad de acciones del equipo técnico. Para cada recomendación indica problema, acción concreta, responsable por función, plazo sugerido, indicador, evidencia esperada y dependencia o riesgo. Si el dato no está identificado, indica que debe asignarse.

En gestión de riesgos, no presentes tablas ni filas con N/D si el corte no incluye exposición, control clave y acción de contingencia. Informa la cantidad de riesgos registrados y remite a la matriz del ciclo. Si existe detalle completo, prioriza como máximo cinco riesgos y explica su implicación para continuidad operativa, trazabilidad, control interno, calidad y auditoría.

Usa lenguaje claro y directo, evita repeticiones y generalidades. No uses frases vagas como «dar seguimiento»; especifica qué se revisará, cuándo y con qué indicador. Ajusta la extensión a la información disponible.

Recomienda una visualización solo cuando facilite interpretar datos reales. No inventes cifras ni presentes gráficos sin fuente, período, unidades y cobertura claros. Cuando exista cumplimiento acumulado válido en al menos dos unidades, interpreta la gráfica de cumplimiento por unidad que se insertará desde datos estructurados del sistema.
$guia$,
  actualizado_en = now()
WHERE id = 1;

NOTIFY pgrst, 'reload schema';

COMMIT;
