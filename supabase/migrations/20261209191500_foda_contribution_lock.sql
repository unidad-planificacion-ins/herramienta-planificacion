BEGIN;

CREATE TABLE IF NOT EXISTS public.foda_estado_aportes (
  ciclo_id uuid PRIMARY KEY REFERENCES public.ciclos_anuales(id) ON DELETE CASCADE,
  aportes_abiertos boolean NOT NULL DEFAULT true,
  actualizado_en timestamptz NOT NULL DEFAULT now(),
  actualizado_por uuid REFERENCES auth.users(id) ON DELETE SET NULL
);

ALTER TABLE public.foda_estado_aportes ENABLE ROW LEVEL SECURITY;

CREATE OR REPLACE FUNCTION public.es_planificador_foda()
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.perfiles_usuarios AS perfil
    WHERE perfil.id = (SELECT auth.uid())
      AND perfil.rol = 'admin_planificacion'
  );
$$;

REVOKE ALL ON FUNCTION public.es_planificador_foda() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.es_planificador_foda() TO authenticated;

DROP POLICY IF EXISTS foda_estado_aportes_select ON public.foda_estado_aportes;
CREATE POLICY foda_estado_aportes_select
  ON public.foda_estado_aportes
  FOR SELECT
  TO authenticated
  USING (true);

DROP POLICY IF EXISTS foda_estado_aportes_insert ON public.foda_estado_aportes;
CREATE POLICY foda_estado_aportes_insert
  ON public.foda_estado_aportes
  FOR INSERT
  TO authenticated
  WITH CHECK (
    public.es_planificador_foda()
    AND actualizado_por = (SELECT auth.uid())
  );

DROP POLICY IF EXISTS foda_estado_aportes_update ON public.foda_estado_aportes;
CREATE POLICY foda_estado_aportes_update
  ON public.foda_estado_aportes
  FOR UPDATE
  TO authenticated
  USING (public.es_planificador_foda())
  WITH CHECK (
    public.es_planificador_foda()
    AND actualizado_por = (SELECT auth.uid())
  );

GRANT SELECT, INSERT, UPDATE ON public.foda_estado_aportes TO authenticated;

INSERT INTO public.foda_estado_aportes (ciclo_id)
SELECT ciclo.id
FROM public.ciclos_anuales AS ciclo
ON CONFLICT (ciclo_id) DO NOTHING;

CREATE OR REPLACE FUNCTION public.inicializar_estado_aportes_foda()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
  INSERT INTO public.foda_estado_aportes (ciclo_id)
  VALUES (NEW.id)
  ON CONFLICT (ciclo_id) DO NOTHING;
  RETURN NEW;
END;
$$;

REVOKE ALL ON FUNCTION public.inicializar_estado_aportes_foda() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.inicializar_estado_aportes_foda() TO authenticated;

DROP TRIGGER IF EXISTS inicializar_estado_aportes_foda
  ON public.ciclos_anuales;
CREATE TRIGGER inicializar_estado_aportes_foda
  AFTER INSERT
  ON public.ciclos_anuales
  FOR EACH ROW
  EXECUTE FUNCTION public.inicializar_estado_aportes_foda();

CREATE OR REPLACE FUNCTION public.bloquear_aportes_foda_cerrados()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  ciclos_a_verificar uuid[];
  ciclo_a_verificar uuid;
  esta_abierto boolean;
BEGIN
  IF TG_OP = 'INSERT' THEN
    ciclos_a_verificar := ARRAY[NEW.ciclo_id];
  ELSIF TG_OP = 'UPDATE' THEN
    ciclos_a_verificar := ARRAY[OLD.ciclo_id, NEW.ciclo_id];
  ELSE
    ciclos_a_verificar := ARRAY[OLD.ciclo_id];
  END IF;

  FOREACH ciclo_a_verificar IN ARRAY ciclos_a_verificar LOOP
    SELECT estado.aportes_abiertos
      INTO esta_abierto
      FROM public.foda_estado_aportes AS estado
      WHERE estado.ciclo_id = ciclo_a_verificar
      FOR SHARE;

    IF NOT COALESCE(esta_abierto, true) THEN
      RAISE EXCEPTION 'La recepción de aportes FODA está cerrada para este ciclo.'
        USING ERRCODE = 'P0001';
    END IF;
  END LOOP;

  IF TG_OP = 'DELETE' THEN
    RETURN OLD;
  END IF;
  RETURN NEW;
END;
$$;

REVOKE ALL ON FUNCTION public.bloquear_aportes_foda_cerrados() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.bloquear_aportes_foda_cerrados() TO authenticated;

DROP TRIGGER IF EXISTS bloquear_aportes_foda_cerrados
  ON public.foda_aportes_participantes;
CREATE TRIGGER bloquear_aportes_foda_cerrados
  BEFORE INSERT OR UPDATE OR DELETE
  ON public.foda_aportes_participantes
  FOR EACH ROW
  EXECUTE FUNCTION public.bloquear_aportes_foda_cerrados();

COMMIT;
