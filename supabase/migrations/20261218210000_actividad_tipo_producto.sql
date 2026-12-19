BEGIN;

ALTER TABLE public.actividades_poa
  ADD COLUMN IF NOT EXISTS tipo_producto_id uuid;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint
    WHERE conname = 'actividades_poa_tipo_producto_id_fkey'
      AND conrelid = 'public.actividades_poa'::regclass
  ) THEN
    ALTER TABLE public.actividades_poa
      ADD CONSTRAINT actividades_poa_tipo_producto_id_fkey
      FOREIGN KEY (tipo_producto_id)
      REFERENCES public.catalogo_tipos_producto(id)
      ON DELETE RESTRICT;
  END IF;
END;
$$;

CREATE INDEX IF NOT EXISTS idx_actividades_poa_tipo_producto_id
  ON public.actividades_poa(tipo_producto_id);

NOTIFY pgrst, 'reload schema';

COMMIT;
