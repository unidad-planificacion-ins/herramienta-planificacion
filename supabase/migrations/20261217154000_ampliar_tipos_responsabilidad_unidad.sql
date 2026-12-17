BEGIN;

ALTER TABLE public.responsabilidades_unidad
  DROP CONSTRAINT IF EXISTS responsabilidades_unidad_responsabilidad_check;

ALTER TABLE public.responsabilidades_unidad
  ADD CONSTRAINT responsabilidades_unidad_responsabilidad_check
  CHECK (responsabilidad IN (
    'jefe_unidad',
    'responsable_oficina',
    'responsable_area'
  ));

NOTIFY pgrst, 'reload schema';

COMMIT;
