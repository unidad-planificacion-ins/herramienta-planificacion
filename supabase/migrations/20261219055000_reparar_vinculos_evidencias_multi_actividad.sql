BEGIN;

DO $$
BEGIN
  IF to_regclass('public.evidencias_poa_actividades') IS NULL THEN
    RAISE EXCEPTION 'No existe la tabla public.evidencias_poa_actividades. Aplica primero la migración 20261219053000_evidencias_multi_actividad.sql.';
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint
    WHERE conname = 'evidencias_poa_actividades_evidencia_poa_id_fkey'
      AND conrelid = 'public.evidencias_poa_actividades'::regclass
  ) THEN
    ALTER TABLE public.evidencias_poa_actividades
      ADD CONSTRAINT evidencias_poa_actividades_evidencia_poa_id_fkey
      FOREIGN KEY (evidencia_poa_id)
      REFERENCES public.evidencias_poa(id)
      ON DELETE CASCADE;
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint
    WHERE conname = 'evidencias_poa_actividades_actividad_poa_id_fkey'
      AND conrelid = 'public.evidencias_poa_actividades'::regclass
  ) THEN
    ALTER TABLE public.evidencias_poa_actividades
      ADD CONSTRAINT evidencias_poa_actividades_actividad_poa_id_fkey
      FOREIGN KEY (actividad_poa_id)
      REFERENCES public.actividades_poa(id)
      ON DELETE CASCADE;
  END IF;
END;
$$;

CREATE UNIQUE INDEX IF NOT EXISTS evidencias_poa_actividades_pkey
  ON public.evidencias_poa_actividades(evidencia_poa_id, actividad_poa_id);

CREATE INDEX IF NOT EXISTS idx_evidencias_poa_actividades_actividad
  ON public.evidencias_poa_actividades(actividad_poa_id);

NOTIFY pgrst, 'reload schema';

COMMIT;
