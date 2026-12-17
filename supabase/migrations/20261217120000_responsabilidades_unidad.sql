BEGIN;

CREATE TABLE IF NOT EXISTS public.responsabilidades_unidad (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  perfil_usuario_id uuid NOT NULL
    REFERENCES public.perfiles_usuarios(id) ON DELETE CASCADE,
  unidad_id uuid NOT NULL
    REFERENCES public.unidades_ins(id) ON DELETE CASCADE,
  responsabilidad text NOT NULL CHECK (responsabilidad = 'jefe_unidad'),
  activa boolean NOT NULL DEFAULT true,
  creado_en timestamptz NOT NULL DEFAULT now(),
  creado_por uuid REFERENCES auth.users(id) ON DELETE SET NULL,
  UNIQUE (perfil_usuario_id, unidad_id, responsabilidad)
);

CREATE INDEX IF NOT EXISTS responsabilidades_unidad_unidad_activa_idx
  ON public.responsabilidades_unidad (unidad_id)
  WHERE activa;

ALTER TABLE public.responsabilidades_unidad ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS responsabilidades_unidad_select
  ON public.responsabilidades_unidad;
CREATE POLICY responsabilidades_unidad_select
  ON public.responsabilidades_unidad
  FOR SELECT
  TO authenticated
  USING (true);

DROP POLICY IF EXISTS responsabilidades_unidad_insert
  ON public.responsabilidades_unidad;
CREATE POLICY responsabilidades_unidad_insert
  ON public.responsabilidades_unidad
  FOR INSERT
  TO authenticated
  WITH CHECK (public.es_planificador_foda());

DROP POLICY IF EXISTS responsabilidades_unidad_update
  ON public.responsabilidades_unidad;
CREATE POLICY responsabilidades_unidad_update
  ON public.responsabilidades_unidad
  FOR UPDATE
  TO authenticated
  USING (public.es_planificador_foda())
  WITH CHECK (public.es_planificador_foda());

DROP POLICY IF EXISTS responsabilidades_unidad_delete
  ON public.responsabilidades_unidad;
CREATE POLICY responsabilidades_unidad_delete
  ON public.responsabilidades_unidad
  FOR DELETE
  TO authenticated
  USING (public.es_planificador_foda());

REVOKE ALL ON TABLE public.responsabilidades_unidad FROM PUBLIC, anon;
GRANT SELECT, INSERT, UPDATE, DELETE
  ON TABLE public.responsabilidades_unidad TO authenticated;

NOTIFY pgrst, 'reload schema';

COMMIT;
