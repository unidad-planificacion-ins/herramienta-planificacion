BEGIN;

CREATE TABLE IF NOT EXISTS public.firmantes_impresion_config (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  perfil_usuario_id uuid NOT NULL UNIQUE
    REFERENCES public.perfiles_usuarios(id) ON DELETE CASCADE,
  nombre_override text,
  cargo_override text,
  orden integer NOT NULL CHECK (orden > 0),
  creado_en timestamptz NOT NULL DEFAULT now(),
  creado_por uuid REFERENCES auth.users(id) ON DELETE SET NULL
);

ALTER TABLE public.firmantes_impresion_config ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS firmantes_impresion_select ON public.firmantes_impresion_config;
CREATE POLICY firmantes_impresion_select
  ON public.firmantes_impresion_config
  FOR SELECT
  TO authenticated
  USING (true);

DROP POLICY IF EXISTS firmantes_impresion_insert ON public.firmantes_impresion_config;
CREATE POLICY firmantes_impresion_insert
  ON public.firmantes_impresion_config
  FOR INSERT
  TO authenticated
  WITH CHECK (public.es_planificador_foda());

DROP POLICY IF EXISTS firmantes_impresion_update ON public.firmantes_impresion_config;
CREATE POLICY firmantes_impresion_update
  ON public.firmantes_impresion_config
  FOR UPDATE
  TO authenticated
  USING (public.es_planificador_foda())
  WITH CHECK (public.es_planificador_foda());

DROP POLICY IF EXISTS firmantes_impresion_delete ON public.firmantes_impresion_config;
CREATE POLICY firmantes_impresion_delete
  ON public.firmantes_impresion_config
  FOR DELETE
  TO authenticated
  USING (public.es_planificador_foda());

REVOKE ALL ON TABLE public.firmantes_impresion_config FROM PUBLIC, anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.firmantes_impresion_config TO authenticated;

NOTIFY pgrst, 'reload schema';

COMMIT;
