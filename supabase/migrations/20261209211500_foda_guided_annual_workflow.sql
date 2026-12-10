BEGIN;

CREATE TABLE IF NOT EXISTS public.foda_estado_analisis (
  ciclo_id uuid PRIMARY KEY REFERENCES public.ciclos_anuales(id) ON DELETE CASCADE,
  estado text NOT NULL DEFAULT 'sin_borrador'
    CHECK (estado IN ('sin_borrador', 'borrador', 'oficial')),
  version_oficial_actual integer,
  actualizado_en timestamptz NOT NULL DEFAULT now(),
  actualizado_por uuid REFERENCES auth.users(id) ON DELETE SET NULL
);

ALTER TABLE public.foda_estado_analisis ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS foda_estado_analisis_select ON public.foda_estado_analisis;
CREATE POLICY foda_estado_analisis_select
  ON public.foda_estado_analisis
  FOR SELECT
  TO authenticated
  USING (true);
GRANT SELECT ON public.foda_estado_analisis TO authenticated;

CREATE TABLE IF NOT EXISTS public.foda_versiones_oficiales (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  ciclo_id uuid NOT NULL REFERENCES public.ciclos_anuales(id),
  numero_version integer NOT NULL CHECK (numero_version > 0),
  factores jsonb NOT NULL CHECK (jsonb_typeof(factores) = 'array'),
  resumen_came text NOT NULL,
  oficializado_en timestamptz NOT NULL DEFAULT now(),
  oficializado_por uuid NOT NULL REFERENCES auth.users(id),
  UNIQUE (ciclo_id, numero_version)
);

ALTER TABLE public.foda_versiones_oficiales ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS foda_versiones_oficiales_select ON public.foda_versiones_oficiales;
CREATE POLICY foda_versiones_oficiales_select
  ON public.foda_versiones_oficiales
  FOR SELECT
  TO authenticated
  USING (true);
GRANT SELECT ON public.foda_versiones_oficiales TO authenticated;

INSERT INTO public.foda_estado_analisis (ciclo_id, estado)
SELECT ciclo.id,
  CASE
    WHEN EXISTS (SELECT 1 FROM public.matriz_foda AS factor WHERE factor.ciclo_id = ciclo.id)
      OR EXISTS (SELECT 1 FROM public.foda_analisis_ejecutivo AS analisis WHERE analisis.ciclo_id = ciclo.id)
    THEN 'borrador'
    ELSE 'sin_borrador'
  END
FROM public.ciclos_anuales AS ciclo
ON CONFLICT (ciclo_id) DO NOTHING;

CREATE OR REPLACE FUNCTION public.inicializar_estado_analisis_foda()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
  INSERT INTO public.foda_estado_analisis (ciclo_id)
  VALUES (NEW.id)
  ON CONFLICT (ciclo_id) DO NOTHING;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS inicializar_estado_analisis_foda
  ON public.ciclos_anuales;
CREATE TRIGGER inicializar_estado_analisis_foda
  AFTER INSERT
  ON public.ciclos_anuales
  FOR EACH ROW
  EXECUTE FUNCTION public.inicializar_estado_analisis_foda();

CREATE OR REPLACE FUNCTION public.foda_came_tiene_tres_por_cruce(p_resumen text)
RETURNS boolean
LANGUAGE plpgsql
IMMUTABLE
SET search_path = ''
AS $$
DECLARE
  encabezados text[] := ARRAY[
    'Estrategias Ofensivas (FO)',
    'Estrategias de Reorientación (DO)',
    'Estrategias Defensivas (FA)',
    'Estrategias de Supervivencia (DA)'
  ];
  inicio integer;
  siguiente_inicio integer;
  candidato integer;
  contenido text;
  cantidad integer;
  i integer;
  j integer;
BEGIN
  IF p_resumen IS NULL THEN
    RETURN false;
  END IF;

  FOR i IN 1..array_length(encabezados, 1) LOOP
    inicio := strpos(lower(p_resumen), lower(encabezados[i]));
    IF inicio = 0 THEN
      RETURN false;
    END IF;

    siguiente_inicio := char_length(p_resumen) + 1;
    FOR j IN 1..array_length(encabezados, 1) LOOP
      candidato := strpos(lower(p_resumen), lower(encabezados[j]));
      IF candidato > inicio AND candidato < siguiente_inicio THEN
        siguiente_inicio := candidato;
      END IF;
    END LOOP;

    contenido := substring(p_resumen FROM inicio FOR siguiente_inicio - inicio);
    SELECT count(*)
      INTO cantidad
      FROM regexp_split_to_table(contenido, E'\r?\n') AS split_line(linea)
      WHERE split_line.linea ~ '^[[:space:]]*[0-9]+[.)][[:space:]]+[^[:space:]]';

    IF cantidad <> 3 THEN
      RETURN false;
    END IF;
  END LOOP;

  RETURN true;
END;
$$;

CREATE OR REPLACE FUNCTION public.guardar_analisis_foda_came(
  p_ciclo_id uuid,
  p_factores jsonb,
  p_resumen text
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  aportes_abiertos boolean;
  estado_analisis text;
  cuadrante_nombre text;
  cantidad integer;
BEGIN
  IF NOT public.es_planificador_foda() THEN
    RAISE EXCEPTION 'Solo Planificación puede guardar el análisis FODA-CAME.'
      USING ERRCODE = '42501';
  END IF;

  SELECT estado.estado
    INTO estado_analisis
    FROM public.foda_estado_analisis AS estado
    WHERE estado.ciclo_id = p_ciclo_id
    FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'No se encontró el estado del análisis para este ciclo.'
      USING ERRCODE = 'P0002';
  END IF;
  IF estado_analisis = 'oficial' THEN
    RAISE EXCEPTION 'La versión oficial está bloqueada. Inicia una nueva revisión antes de editar.'
      USING ERRCODE = 'P0001';
  END IF;

  SELECT estado.aportes_abiertos
    INTO aportes_abiertos
    FROM public.foda_estado_aportes AS estado
    WHERE estado.ciclo_id = p_ciclo_id
    FOR UPDATE;

  IF NOT FOUND OR COALESCE(aportes_abiertos, true) THEN
    RAISE EXCEPTION 'Cierra la recepción de aportes antes de guardar el análisis.'
      USING ERRCODE = 'P0001';
  END IF;

  IF jsonb_typeof(p_factores) <> 'array' OR p_factores IS NULL THEN
    RAISE EXCEPTION 'Los factores FODA deben enviarse como una lista.'
      USING ERRCODE = '22023';
  END IF;

  IF EXISTS (
    SELECT 1
    FROM jsonb_array_elements(p_factores) AS entry(value)
    WHERE jsonb_typeof(entry.value) <> 'object'
      OR NULLIF(trim(entry.value->>'cuadrante'), '') IS NULL
      OR entry.value->>'cuadrante' NOT IN ('fortaleza', 'oportunidad', 'debilidad', 'amenaza')
      OR NULLIF(trim(entry.value->>'codigo_factor'), '') IS NULL
      OR NULLIF(trim(entry.value->>'descripcion_consolidada'), '') IS NULL
      OR (entry.value->>'cuadrante' = 'fortaleza' AND entry.value->>'codigo_factor' !~ '^F[0-9]+$')
      OR (entry.value->>'cuadrante' = 'oportunidad' AND entry.value->>'codigo_factor' !~ '^O[0-9]+$')
      OR (entry.value->>'cuadrante' = 'debilidad' AND entry.value->>'codigo_factor' !~ '^D[0-9]+$')
      OR (entry.value->>'cuadrante' = 'amenaza' AND entry.value->>'codigo_factor' !~ '^A[0-9]+$')
  ) THEN
    RAISE EXCEPTION 'Los factores FODA contienen datos incompletos o códigos inválidos.'
      USING ERRCODE = '22023';
  END IF;

  FOREACH cuadrante_nombre IN ARRAY ARRAY['fortaleza', 'oportunidad', 'debilidad', 'amenaza'] LOOP
    SELECT count(*)
      INTO cantidad
      FROM jsonb_to_recordset(p_factores) AS factor(cuadrante text)
      WHERE factor.cuadrante = cuadrante_nombre;
    IF cantidad < 3 OR cantidad > 6 THEN
      RAISE EXCEPTION 'El cuadrante % debe contener entre 3 y 6 factores; contiene %.',
        cuadrante_nombre, cantidad
        USING ERRCODE = '22023';
    END IF;
  END LOOP;

  IF NULLIF(trim(p_resumen), '') IS NULL OR NOT public.foda_came_tiene_tres_por_cruce(p_resumen) THEN
    RAISE EXCEPTION 'El análisis CAME debe incluir exactamente 3 estrategias numeradas en cada cruce FO, DO, FA y DA.'
      USING ERRCODE = '22023';
  END IF;

  DELETE FROM public.matriz_foda
    WHERE ciclo_id = p_ciclo_id;

  INSERT INTO public.matriz_foda (
    ciclo_id,
    cuadrante,
    codigo_factor,
    descripcion_consolidada
  )
  SELECT
    p_ciclo_id,
    factor.cuadrante::public.cuadrante_foda,
    factor.codigo_factor,
    factor.descripcion_consolidada
  FROM jsonb_to_recordset(p_factores) AS factor(
    cuadrante text,
    codigo_factor text,
    descripcion_consolidada text
  );

  UPDATE public.foda_analisis_ejecutivo
    SET resumen_situacional = trim(p_resumen)
    WHERE ciclo_id = p_ciclo_id;

  IF NOT FOUND THEN
    INSERT INTO public.foda_analisis_ejecutivo (ciclo_id, resumen_situacional)
    VALUES (p_ciclo_id, trim(p_resumen));
  END IF;

  UPDATE public.foda_estado_analisis
    SET estado = 'borrador',
        actualizado_en = now(),
        actualizado_por = (SELECT auth.uid())
    WHERE ciclo_id = p_ciclo_id;
END;
$$;

CREATE OR REPLACE FUNCTION public.oficializar_foda_came(p_ciclo_id uuid)
RETURNS integer
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  estado_analisis text;
  aportes_abiertos boolean;
  cuadrante_nombre text;
  cantidad integer;
  factores jsonb;
  resumen text;
  nueva_version integer;
  usuario_id uuid;
BEGIN
  IF NOT public.es_planificador_foda() THEN
    RAISE EXCEPTION 'Solo Planificación puede registrar la oficialización del FODA-CAME.'
      USING ERRCODE = '42501';
  END IF;

  usuario_id := (SELECT auth.uid());
  SELECT estado.estado
    INTO estado_analisis
    FROM public.foda_estado_analisis AS estado
    WHERE estado.ciclo_id = p_ciclo_id
    FOR UPDATE;

  IF NOT FOUND OR estado_analisis <> 'borrador' THEN
    RAISE EXCEPTION 'Solo se puede oficializar un borrador guardado.'
      USING ERRCODE = 'P0001';
  END IF;

  SELECT estado.aportes_abiertos
    INTO aportes_abiertos
    FROM public.foda_estado_aportes AS estado
    WHERE estado.ciclo_id = p_ciclo_id
    FOR UPDATE;

  IF NOT FOUND OR COALESCE(aportes_abiertos, true) THEN
    RAISE EXCEPTION 'Cierra la recepción de aportes antes de oficializar.'
      USING ERRCODE = 'P0001';
  END IF;

  FOREACH cuadrante_nombre IN ARRAY ARRAY['fortaleza', 'oportunidad', 'debilidad', 'amenaza'] LOOP
    SELECT count(*)
      INTO cantidad
      FROM public.matriz_foda AS factor
      WHERE factor.ciclo_id = p_ciclo_id
        AND factor.cuadrante = cuadrante_nombre::public.cuadrante_foda;
    IF cantidad < 3 OR cantidad > 6 THEN
      RAISE EXCEPTION 'No se puede oficializar: el cuadrante % debe contener entre 3 y 6 factores; contiene %.',
        cuadrante_nombre, cantidad
        USING ERRCODE = '22023';
    END IF;
  END LOOP;

  SELECT jsonb_agg(jsonb_build_object(
      'cuadrante', factor.cuadrante::text,
      'codigo_factor', factor.codigo_factor,
      'descripcion_consolidada', factor.descripcion_consolidada
    ) ORDER BY factor.cuadrante::text, factor.codigo_factor)
    INTO factores
    FROM public.matriz_foda AS factor
    WHERE factor.ciclo_id = p_ciclo_id;

  SELECT analisis.resumen_situacional
    INTO resumen
    FROM public.foda_analisis_ejecutivo AS analisis
    WHERE analisis.ciclo_id = p_ciclo_id;

  IF NOT FOUND OR NOT public.foda_came_tiene_tres_por_cruce(resumen) THEN
    RAISE EXCEPTION 'No se puede oficializar: el CAME debe tener exactamente 3 estrategias numeradas en cada cruce FO, DO, FA y DA.'
      USING ERRCODE = '22023';
  END IF;

  SELECT COALESCE(max(version.numero_version), 0) + 1
    INTO nueva_version
    FROM public.foda_versiones_oficiales AS version
    WHERE version.ciclo_id = p_ciclo_id;

  INSERT INTO public.foda_versiones_oficiales (
    ciclo_id,
    numero_version,
    factores,
    resumen_came,
    oficializado_por
  )
  VALUES (p_ciclo_id, nueva_version, factores, resumen, usuario_id);

  UPDATE public.foda_estado_analisis
    SET estado = 'oficial',
        version_oficial_actual = nueva_version,
        actualizado_en = now(),
        actualizado_por = usuario_id
    WHERE ciclo_id = p_ciclo_id;

  RETURN nueva_version;
END;
$$;

CREATE OR REPLACE FUNCTION public.iniciar_nueva_revision_foda(p_ciclo_id uuid)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
  IF NOT public.es_planificador_foda() THEN
    RAISE EXCEPTION 'Solo Planificación puede iniciar una nueva revisión.'
      USING ERRCODE = '42501';
  END IF;

  UPDATE public.foda_estado_analisis
    SET estado = 'borrador',
        actualizado_en = now(),
        actualizado_por = (SELECT auth.uid())
    WHERE ciclo_id = p_ciclo_id
      AND estado = 'oficial';

  IF NOT FOUND THEN
    RAISE EXCEPTION 'El ciclo no tiene una versión oficial que pueda revisarse.'
      USING ERRCODE = 'P0001';
  END IF;
END;
$$;

CREATE OR REPLACE FUNCTION public.descartar_borrador_foda(p_ciclo_id uuid)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  estado_actual public.foda_estado_analisis%ROWTYPE;
  factores jsonb;
  resumen text;
BEGIN
  IF NOT public.es_planificador_foda() THEN
    RAISE EXCEPTION 'Solo Planificación puede descartar un borrador.'
      USING ERRCODE = '42501';
  END IF;

  SELECT *
    INTO estado_actual
    FROM public.foda_estado_analisis
    WHERE ciclo_id = p_ciclo_id
    FOR UPDATE;

  IF NOT FOUND OR estado_actual.estado <> 'borrador' THEN
    RAISE EXCEPTION 'No hay un borrador que se pueda descartar.'
      USING ERRCODE = 'P0001';
  END IF;

  IF estado_actual.version_oficial_actual IS NULL THEN
    DELETE FROM public.matriz_foda WHERE ciclo_id = p_ciclo_id;
    DELETE FROM public.foda_analisis_ejecutivo WHERE ciclo_id = p_ciclo_id;
    UPDATE public.foda_estado_analisis
      SET estado = 'sin_borrador',
          actualizado_en = now(),
          actualizado_por = (SELECT auth.uid())
      WHERE ciclo_id = p_ciclo_id;
    RETURN;
  END IF;

  SELECT version.factores, version.resumen_came
    INTO factores, resumen
    FROM public.foda_versiones_oficiales AS version
    WHERE version.ciclo_id = p_ciclo_id
      AND version.numero_version = estado_actual.version_oficial_actual;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'No se encontró la versión oficial que debe restaurarse.'
      USING ERRCODE = 'P0002';
  END IF;

  DELETE FROM public.matriz_foda WHERE ciclo_id = p_ciclo_id;
  INSERT INTO public.matriz_foda (
    ciclo_id,
    cuadrante,
    codigo_factor,
    descripcion_consolidada
  )
  SELECT
    p_ciclo_id,
    factor.cuadrante::public.cuadrante_foda,
    factor.codigo_factor,
    factor.descripcion_consolidada
  FROM jsonb_to_recordset(factores) AS factor(
    cuadrante text,
    codigo_factor text,
    descripcion_consolidada text
  );

  UPDATE public.foda_analisis_ejecutivo
    SET resumen_situacional = resumen
    WHERE ciclo_id = p_ciclo_id;
  IF NOT FOUND THEN
    INSERT INTO public.foda_analisis_ejecutivo (ciclo_id, resumen_situacional)
    VALUES (p_ciclo_id, resumen);
  END IF;

  UPDATE public.foda_estado_analisis
    SET estado = 'oficial',
        actualizado_en = now(),
        actualizado_por = (SELECT auth.uid())
    WHERE ciclo_id = p_ciclo_id;
END;
$$;

CREATE OR REPLACE FUNCTION public.limpiar_modulo_foda(p_ciclo_id uuid)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  estado_analisis text;
  version_oficial integer;
  aportes_abiertos boolean;
BEGIN
  IF NOT public.es_planificador_foda() THEN
    RAISE EXCEPTION 'Solo Planificación puede limpiar el módulo FODA.'
      USING ERRCODE = '42501';
  END IF;

  SELECT estado.estado, estado.version_oficial_actual
    INTO estado_analisis, version_oficial
    FROM public.foda_estado_analisis AS estado
    WHERE estado.ciclo_id = p_ciclo_id
    FOR UPDATE;

  IF NOT FOUND OR estado_analisis <> 'sin_borrador' OR version_oficial IS NOT NULL THEN
    RAISE EXCEPTION 'Descarta el borrador desde la revisión; el módulo solo se limpia antes de generar análisis.'
      USING ERRCODE = 'P0001';
  END IF;

  SELECT estado.aportes_abiertos
    INTO aportes_abiertos
    FROM public.foda_estado_aportes AS estado
    WHERE estado.ciclo_id = p_ciclo_id
    FOR UPDATE;

  IF NOT FOUND OR NOT COALESCE(aportes_abiertos, false) THEN
    RAISE EXCEPTION 'Reabre la recepción antes de limpiar los aportes.'
      USING ERRCODE = 'P0001';
  END IF;

  DELETE FROM public.foda_aportes_participantes WHERE ciclo_id = p_ciclo_id;
  DELETE FROM public.matriz_foda WHERE ciclo_id = p_ciclo_id;
  DELETE FROM public.foda_analisis_ejecutivo WHERE ciclo_id = p_ciclo_id;
END;
$$;

CREATE OR REPLACE FUNCTION public.bloquear_edicion_foda_oficial()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  ciclos_a_verificar uuid[];
  ciclo_a_verificar uuid;
  estado_actual text;
BEGIN
  IF TG_OP = 'DELETE' THEN
    ciclos_a_verificar := ARRAY[OLD.ciclo_id];
  ELSIF TG_OP = 'UPDATE' THEN
    ciclos_a_verificar := ARRAY[OLD.ciclo_id, NEW.ciclo_id];
  ELSE
    ciclos_a_verificar := ARRAY[NEW.ciclo_id];
  END IF;

  FOREACH ciclo_a_verificar IN ARRAY ciclos_a_verificar LOOP
    SELECT estado.estado
      INTO estado_actual
      FROM public.foda_estado_analisis AS estado
      WHERE estado.ciclo_id = ciclo_a_verificar
      FOR SHARE;

    IF NOT FOUND THEN
      RAISE EXCEPTION 'No se encontró el estado del análisis para el ciclo %.', ciclo_a_verificar
        USING ERRCODE = 'P0002';
    END IF;

    IF estado_actual = 'oficial' THEN
      RAISE EXCEPTION 'La versión oficial del FODA-CAME está bloqueada.'
        USING ERRCODE = 'P0001';
    END IF;
  END LOOP;

  IF TG_OP = 'DELETE' THEN RETURN OLD; END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS bloquear_edicion_matriz_foda_oficial ON public.matriz_foda;
CREATE TRIGGER bloquear_edicion_matriz_foda_oficial
  BEFORE INSERT OR UPDATE OR DELETE ON public.matriz_foda
  FOR EACH ROW EXECUTE FUNCTION public.bloquear_edicion_foda_oficial();

DROP TRIGGER IF EXISTS bloquear_edicion_came_oficial ON public.foda_analisis_ejecutivo;
CREATE TRIGGER bloquear_edicion_came_oficial
  BEFORE INSERT OR UPDATE OR DELETE ON public.foda_analisis_ejecutivo
  FOR EACH ROW EXECUTE FUNCTION public.bloquear_edicion_foda_oficial();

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

    IF EXISTS (
      SELECT 1
      FROM public.foda_estado_analisis AS analisis
      WHERE analisis.ciclo_id = ciclo_a_verificar
        AND analisis.estado = 'oficial'
    ) THEN
      RAISE EXCEPTION 'El FODA-CAME de este ciclo ya es oficial; no se pueden modificar sus aportes.'
        USING ERRCODE = 'P0001';
    END IF;
  END LOOP;

  IF TG_OP = 'DELETE' THEN RETURN OLD; END IF;
  RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION public.bloquear_reapertura_aportes_foda_oficial()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
  IF NEW.aportes_abiertos AND EXISTS (
    SELECT 1
    FROM public.foda_estado_analisis AS analisis
    WHERE analisis.ciclo_id = NEW.ciclo_id
      AND analisis.estado = 'oficial'
  ) THEN
    RAISE EXCEPTION 'No se puede reabrir la recepción mientras el FODA-CAME sea oficial.'
      USING ERRCODE = 'P0001';
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS bloquear_reapertura_aportes_foda_oficial
  ON public.foda_estado_aportes;
CREATE TRIGGER bloquear_reapertura_aportes_foda_oficial
  BEFORE UPDATE ON public.foda_estado_aportes
  FOR EACH ROW EXECUTE FUNCTION public.bloquear_reapertura_aportes_foda_oficial();

REVOKE ALL ON FUNCTION public.inicializar_estado_analisis_foda() FROM PUBLIC;
REVOKE ALL ON FUNCTION public.foda_came_tiene_tres_por_cruce(text) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.guardar_analisis_foda_came(uuid, jsonb, text) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.oficializar_foda_came(uuid) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.iniciar_nueva_revision_foda(uuid) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.descartar_borrador_foda(uuid) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.limpiar_modulo_foda(uuid) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.bloquear_edicion_foda_oficial() FROM PUBLIC;
REVOKE ALL ON FUNCTION public.bloquear_reapertura_aportes_foda_oficial() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.guardar_analisis_foda_came(uuid, jsonb, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.oficializar_foda_came(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.iniciar_nueva_revision_foda(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.descartar_borrador_foda(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.limpiar_modulo_foda(uuid) TO authenticated;

NOTIFY pgrst, 'reload schema';

COMMIT;
