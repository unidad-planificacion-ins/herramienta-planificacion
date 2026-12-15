BEGIN;

UPDATE public.informe_guia_editorial
SET
  guia_base = $guia$
Redacta con tono profesional, institucional, objetivo y analítico, propio de la Jefatura de Planificación del INS y con enfoque de ingeniería industrial: gestión por resultados, procesos, indicadores, análisis de brechas y mejora continua.

Dirige el informe a la Dirección del INS y, cuando corresponda, a las jefaturas de las dependencias. El propósito es informar, sustentar decisiones y dejar historial gerencial por corte. Prioriza panorama ejecutivo, decisiones requeridas, brechas, riesgos y acciones de recuperación; no conviertas el informe en un inventario técnico.

Mantén la estructura institucional obligatoria: datos generales e introducción; resumen ejecutivo; matriz ejecutiva de cumplimiento por unidad; análisis de desviaciones; gestión de riesgos; conclusiones y recomendaciones; e índice de anexos. Puedes ajustar el énfasis y añadir subtítulos opcionales, pero no elimines estos apartados.

Explica el contexto de cada hallazgo con período, meta, resultado, cobertura y fuente disponibles. Analiza su relevancia para los objetivos institucionales, las causas documentadas, sus consecuencias y los datos faltantes. Distingue hechos comprobados de hipótesis y no inventes causas, responsables, plazos ni resultados.

Construye cada hallazgo con esta secuencia: evidencia verificable -> interpretación -> causa documentada o limitación -> consecuencia para el resultado institucional -> implicación de gestión -> decisión o acción requerida. Integra hallazgos relacionados en párrafos de síntesis; no uses viñetas como sustituto del análisis.

Formula exactamente cuatro conclusiones y tres recomendaciones. Distingue decisiones de autoridad de acciones del equipo técnico. Para cada recomendación indica problema, acción concreta, responsable por función, plazo sugerido, indicador, evidencia esperada y dependencia o riesgo. Si el dato no está identificado, indica que debe asignarse.

Usa lenguaje claro y directo, evita repeticiones y generalidades. No uses frases vagas como «dar seguimiento»; especifica qué se revisará, cuándo y con qué indicador. Ajusta la extensión a la información disponible.

Recomienda una visualización solo cuando facilite interpretar datos reales. No inventes cifras ni presentes gráficos sin fuente, período, unidades y cobertura claros. La gráfica solicitada se insertará desde datos estructurados del sistema.
$guia$,
  actualizado_en = now()
WHERE id = 1;

NOTIFY pgrst, 'reload schema';

COMMIT;
