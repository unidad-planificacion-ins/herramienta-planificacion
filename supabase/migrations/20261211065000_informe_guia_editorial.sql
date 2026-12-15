BEGIN;

CREATE TABLE IF NOT EXISTS public.informe_guia_editorial (
  id smallint PRIMARY KEY CHECK (id = 1),
  guia_base text NOT NULL
    CHECK (char_length(btrim(guia_base)) BETWEEN 1 AND 5000),
  actualizado_en timestamptz NOT NULL DEFAULT now(),
  actualizado_por uuid REFERENCES auth.users(id) ON DELETE SET NULL
);

ALTER TABLE public.informe_guia_editorial ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS informe_guia_editorial_select ON public.informe_guia_editorial;
CREATE POLICY informe_guia_editorial_select
  ON public.informe_guia_editorial
  FOR SELECT
  TO authenticated
  USING (true);

DROP POLICY IF EXISTS informe_guia_editorial_insert ON public.informe_guia_editorial;
DROP POLICY IF EXISTS informe_guia_editorial_update ON public.informe_guia_editorial;
CREATE POLICY informe_guia_editorial_update
  ON public.informe_guia_editorial
  FOR UPDATE
  TO authenticated
  USING (public.es_planificador_foda())
  WITH CHECK (
    public.es_planificador_foda()
    AND (actualizado_por IS NULL OR actualizado_por = (SELECT auth.uid()))
  );

REVOKE ALL ON TABLE public.informe_guia_editorial FROM PUBLIC, anon;
GRANT SELECT, UPDATE ON TABLE public.informe_guia_editorial TO authenticated;

INSERT INTO public.informe_guia_editorial (id, guia_base, actualizado_en)
VALUES (1, $guia$
Redacta con tono profesional, institucional, objetivo y analítico, propio de la Jefatura de Planificación del INS y con enfoque de ingeniería industrial: gestión por resultados, procesos, indicadores, análisis de brechas y mejora continua.

Explica el contexto de cada hallazgo con período, meta, resultado, cobertura y fuente disponibles. Analiza su relevancia para los objetivos institucionales, las causas documentadas, sus consecuencias y los datos faltantes. Distingue hechos comprobados de hipótesis y no inventes causas, responsables, plazos ni resultados.

Formula conclusiones vinculadas a la evidencia y recomendaciones accionables. Distingue las decisiones que corresponden a las autoridades de las acciones del equipo técnico. Para cada iniciativa, indica el problema que atiende, la acción concreta, el responsable por función (si no está identificado, señala que debe asignarse), el plazo sugerido, el indicador de seguimiento, la evidencia esperada y las dependencias o riesgos relevantes. Prioriza por impacto, urgencia y factibilidad.

El informe debe parecer una lectura gerencial analizada, no una lista de datos. Construye cada hallazgo con esta secuencia: evidencia verificable -> interpretación -> causa documentada o limitación -> consecuencia para el resultado institucional -> implicación de gestión -> decisión o acción requerida. Integra los hallazgos relacionados en párrafos de síntesis; no uses viñetas como sustituto del análisis.

En el análisis operativo, explica qué significa el desempeño para la institución, qué brechas forman patrones, qué procesos podrían estar afectando el resultado y qué información falta para establecer una causa con mayor certeza. En riesgos, distingue exposición, controles existentes, materialización, contingencia y seguimiento. Cuando existan datos aplicables, vincula el análisis con trazabilidad documental, control interno, gestión de calidad, auditoría, mejora continua y prevención de soborno; no afirmes que existen controles o riesgos que no estén respaldados.

Usa lenguaje claro y directo, evita repeticiones, generalidades y recomendaciones vagas como «dar seguimiento» sin especificar qué se revisará, cuándo y con qué indicador. Ajusta la extensión a la información disponible.

Recomienda una visualización solo cuando facilite interpretar datos reales. No inventes cifras ni presentes gráficos sin fuente, período, unidades y cobertura claros. La gráfica solicitada para cada informe se insertará a partir de datos estructurados del sistema.
$guia$, now())
ON CONFLICT (id) DO NOTHING;

NOTIFY pgrst, 'reload schema';

COMMIT;
