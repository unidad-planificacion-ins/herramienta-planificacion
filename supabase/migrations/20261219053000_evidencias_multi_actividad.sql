BEGIN;

CREATE TABLE IF NOT EXISTS public.evidencias_poa_actividades (
  evidencia_poa_id uuid NOT NULL
    REFERENCES public.evidencias_poa(id) ON DELETE CASCADE,
  actividad_poa_id uuid NOT NULL
    REFERENCES public.actividades_poa(id) ON DELETE CASCADE,
  snapshot_contexto text,
  creado_en timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (evidencia_poa_id, actividad_poa_id)
);

INSERT INTO public.evidencias_poa_actividades (
  evidencia_poa_id,
  actividad_poa_id
)
SELECT id, actividad_poa_id
FROM public.evidencias_poa
WHERE actividad_poa_id IS NOT NULL
ON CONFLICT (evidencia_poa_id, actividad_poa_id) DO NOTHING;

CREATE INDEX IF NOT EXISTS idx_evidencias_poa_actividades_actividad
  ON public.evidencias_poa_actividades(actividad_poa_id);

CREATE OR REPLACE FUNCTION public.conservar_evidencias_actividades_vinculadas()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
BEGIN
  UPDATE public.evidencias_poa evidencia
  SET actividad_poa_id = (
    SELECT vinculo.actividad_poa_id
    FROM public.evidencias_poa_actividades vinculo
    WHERE vinculo.evidencia_poa_id = evidencia.id
      AND vinculo.actividad_poa_id <> OLD.id
    ORDER BY vinculo.creado_en, vinculo.actividad_poa_id
    LIMIT 1
  )
  WHERE evidencia.actividad_poa_id = OLD.id
    AND EXISTS (
      SELECT 1
      FROM public.evidencias_poa_actividades vinculo
      WHERE vinculo.evidencia_poa_id = evidencia.id
        AND vinculo.actividad_poa_id <> OLD.id
    );

  DELETE FROM public.evidencias_poa evidencia
  WHERE evidencia.actividad_poa_id = OLD.id
    AND NOT EXISTS (
      SELECT 1
      FROM public.evidencias_poa_actividades vinculo
      WHERE vinculo.evidencia_poa_id = evidencia.id
        AND vinculo.actividad_poa_id <> OLD.id
    );

  RETURN OLD;
END;
$$;

REVOKE ALL ON FUNCTION public.conservar_evidencias_actividades_vinculadas() FROM PUBLIC, anon, authenticated;

DROP TRIGGER IF EXISTS conservar_evidencias_actividades_vinculadas
  ON public.actividades_poa;
CREATE TRIGGER conservar_evidencias_actividades_vinculadas
  BEFORE DELETE ON public.actividades_poa
  FOR EACH ROW
  EXECUTE FUNCTION public.conservar_evidencias_actividades_vinculadas();

ALTER TABLE public.evidencias_poa_actividades ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS evidencias_poa_actividades_select
  ON public.evidencias_poa_actividades;
CREATE POLICY evidencias_poa_actividades_select
  ON public.evidencias_poa_actividades
  FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.evidencias_poa evidencia
      WHERE evidencia.id = evidencia_poa_id
    )
    AND EXISTS (
      SELECT 1
      FROM public.actividades_poa actividad
      WHERE actividad.id = actividad_poa_id
    )
  );

DROP POLICY IF EXISTS evidencias_poa_actividades_insert
  ON public.evidencias_poa_actividades;
CREATE POLICY evidencias_poa_actividades_insert
  ON public.evidencias_poa_actividades
  FOR INSERT TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1
      FROM public.evidencias_poa evidencia
      WHERE evidencia.id = evidencia_poa_id
    )
    AND EXISTS (
      SELECT 1
      FROM public.actividades_poa actividad
      WHERE actividad.id = actividad_poa_id
    )
  );

DROP POLICY IF EXISTS evidencias_poa_actividades_update
  ON public.evidencias_poa_actividades;
CREATE POLICY evidencias_poa_actividades_update
  ON public.evidencias_poa_actividades
  FOR UPDATE TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.evidencias_poa evidencia
      WHERE evidencia.id = evidencia_poa_id
    )
    AND EXISTS (
      SELECT 1
      FROM public.actividades_poa actividad
      WHERE actividad.id = actividad_poa_id
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1
      FROM public.evidencias_poa evidencia
      WHERE evidencia.id = evidencia_poa_id
    )
    AND EXISTS (
      SELECT 1
      FROM public.actividades_poa actividad
      WHERE actividad.id = actividad_poa_id
    )
  );

DROP POLICY IF EXISTS evidencias_poa_actividades_delete
  ON public.evidencias_poa_actividades;
CREATE POLICY evidencias_poa_actividades_delete
  ON public.evidencias_poa_actividades
  FOR DELETE TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.evidencias_poa evidencia
      WHERE evidencia.id = evidencia_poa_id
    )
    AND EXISTS (
      SELECT 1
      FROM public.actividades_poa actividad
      WHERE actividad.id = actividad_poa_id
    )
  );

REVOKE ALL ON TABLE public.evidencias_poa_actividades FROM PUBLIC, anon;
GRANT SELECT, INSERT, UPDATE, DELETE
  ON TABLE public.evidencias_poa_actividades TO authenticated;

NOTIFY pgrst, 'reload schema';

COMMIT;
