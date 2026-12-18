BEGIN;

CREATE TABLE IF NOT EXISTS public.configuracion_semaforo (
  id smallint PRIMARY KEY CHECK (id = 1),
  limite_finalizada numeric(5,2) NOT NULL DEFAULT 99.95
    CHECK (limite_finalizada > 0 AND limite_finalizada <= 100),
  limite_en_curso numeric(5,2) NOT NULL DEFAULT 90
    CHECK (limite_en_curso > 0 AND limite_en_curso < 100),
  limite_en_atencion numeric(5,2) NOT NULL DEFAULT 75
    CHECK (limite_en_atencion > 0 AND limite_en_atencion < 100),
  actualizado_en timestamptz NOT NULL DEFAULT now(),
  actualizado_por uuid REFERENCES auth.users(id) ON DELETE SET NULL,
  CONSTRAINT limites_semaforo_ordenados
    CHECK (limite_en_atencion < limite_en_curso AND limite_en_curso < limite_finalizada)
);

INSERT INTO public.configuracion_semaforo (
  id, limite_finalizada, limite_en_curso, limite_en_atencion
) VALUES (1, 99.95, 90, 75)
ON CONFLICT (id) DO NOTHING;

CREATE TABLE IF NOT EXISTS public.configuracion_semaforo_historial (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  limite_finalizada numeric(5,2) NOT NULL,
  limite_en_curso numeric(5,2) NOT NULL,
  limite_en_atencion numeric(5,2) NOT NULL,
  modificado_en timestamptz NOT NULL DEFAULT now(),
  modificado_por uuid REFERENCES auth.users(id) ON DELETE SET NULL
);

ALTER TABLE public.configuracion_semaforo ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.configuracion_semaforo_historial ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS configuracion_semaforo_select ON public.configuracion_semaforo;
CREATE POLICY configuracion_semaforo_select
  ON public.configuracion_semaforo FOR SELECT TO authenticated
  USING (true);

DROP POLICY IF EXISTS configuracion_semaforo_update ON public.configuracion_semaforo;
CREATE POLICY configuracion_semaforo_update
  ON public.configuracion_semaforo FOR UPDATE TO authenticated
  USING (public.es_planificador_foda())
  WITH CHECK (public.es_planificador_foda());

DROP POLICY IF EXISTS configuracion_semaforo_historial_select ON public.configuracion_semaforo_historial;
CREATE POLICY configuracion_semaforo_historial_select
  ON public.configuracion_semaforo_historial FOR SELECT TO authenticated
  USING (public.es_planificador_foda());

DROP POLICY IF EXISTS configuracion_semaforo_historial_insert ON public.configuracion_semaforo_historial;
CREATE POLICY configuracion_semaforo_historial_insert
  ON public.configuracion_semaforo_historial FOR INSERT TO authenticated
  WITH CHECK (public.es_planificador_foda());

REVOKE ALL ON TABLE public.configuracion_semaforo FROM PUBLIC, anon;
REVOKE ALL ON TABLE public.configuracion_semaforo_historial FROM PUBLIC, anon;
GRANT SELECT, UPDATE ON TABLE public.configuracion_semaforo TO authenticated;
GRANT SELECT, INSERT ON TABLE public.configuracion_semaforo_historial TO authenticated;

NOTIFY pgrst, 'reload schema';

COMMIT;
