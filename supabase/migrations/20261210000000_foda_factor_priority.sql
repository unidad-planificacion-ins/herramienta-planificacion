BEGIN;

ALTER TABLE public.matriz_foda
  ADD COLUMN IF NOT EXISTS prioridad integer;

ALTER TABLE public.matriz_foda
  DISABLE TRIGGER bloquear_edicion_matriz_foda_oficial;

WITH factores_ordenados AS (
  SELECT
    ctid AS fila_id,
    row_number() OVER (
      PARTITION BY ciclo_id, cuadrante
      ORDER BY
        COALESCE(NULLIF(substring(codigo_factor FROM '[0-9]+$'), '')::integer, 2147483647),
        codigo_factor
    )::integer AS prioridad
  FROM public.matriz_foda
  WHERE prioridad IS NULL
)
UPDATE public.matriz_foda AS factor
  SET prioridad = orden.prioridad
  FROM factores_ordenados AS orden
  WHERE factor.ctid = orden.fila_id;

ALTER TABLE public.matriz_foda
  ENABLE TRIGGER bloquear_edicion_matriz_foda_oficial;

ALTER TABLE public.matriz_foda
  ALTER COLUMN prioridad SET DEFAULT 1,
  ALTER COLUMN prioridad SET NOT NULL;

CREATE UNIQUE INDEX IF NOT EXISTS matriz_foda_ciclo_cuadrante_prioridad_idx
  ON public.matriz_foda (ciclo_id, cuadrante, prioridad);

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
  prioridades_distintas integer;
  prioridad_minima integer;
  prioridad_maxima integer;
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
      OR COALESCE(NULLIF(entry.value->>'prioridad', '')::integer, 0) < 1
  ) THEN
    RAISE EXCEPTION 'Los factores FODA contienen datos incompletos, códigos inválidos o prioridades no válidas.'
      USING ERRCODE = '22023';
  END IF;

  FOREACH cuadrante_nombre IN ARRAY ARRAY['fortaleza', 'oportunidad', 'debilidad', 'amenaza'] LOOP
    SELECT count(*), count(DISTINCT factor.prioridad), min(factor.prioridad), max(factor.prioridad)
      INTO cantidad, prioridades_distintas, prioridad_minima, prioridad_maxima
      FROM jsonb_to_recordset(p_factores) AS factor(
        cuadrante text,
        prioridad integer
      )
      WHERE factor.cuadrante = cuadrante_nombre;

    IF cantidad < 3 OR cantidad > 6 THEN
      RAISE EXCEPTION 'El cuadrante % debe contener entre 3 y 6 factores; contiene %.',
        cuadrante_nombre, cantidad
        USING ERRCODE = '22023';
    END IF;
    IF prioridades_distintas <> cantidad OR prioridad_minima <> 1 OR prioridad_maxima <> cantidad THEN
      RAISE EXCEPTION 'Las prioridades del cuadrante % deben ser consecutivas y sin duplicados.',
        cuadrante_nombre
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
    descripcion_consolidada,
    prioridad
  )
  SELECT
    p_ciclo_id,
    factor.cuadrante::public.cuadrante_foda,
    factor.codigo_factor,
    factor.descripcion_consolidada,
    factor.prioridad
  FROM jsonb_to_recordset(p_factores) AS factor(
    cuadrante text,
    codigo_factor text,
    descripcion_consolidada text,
    prioridad integer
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
    descripcion_consolidada,
    prioridad
  )
  SELECT
    p_ciclo_id,
    factor.cuadrante::public.cuadrante_foda,
    factor.codigo_factor,
    factor.descripcion_consolidada,
    COALESCE(factor.prioridad, NULLIF(substring(factor.codigo_factor FROM '[0-9]+$'), '')::integer, 1)
  FROM jsonb_to_recordset(factores) AS factor(
    cuadrante text,
    codigo_factor text,
    descripcion_consolidada text,
    prioridad integer
  );

  UPDATE public.foda_analisis_ejecutivo
    SET resumen_situacional = resumen
    WHERE ciclo_id = p_ciclo_id;
  IF NOT FOUND THEN
    INSERT INTO public.foda_analisis_ejecutivo (ciclo_id, resumen_situacional)
    VALUES (p_ciclo_id, resumen);
  END IF;

  UPDATE public.foda_estado_analisis
    SET actualizado_en = now(),
        actualizado_por = (SELECT auth.uid())
    WHERE ciclo_id = p_ciclo_id;
END;
$$;

CREATE OR REPLACE FUNCTION public.restaurar_version_foda_mantenimiento(
  p_ciclo_id uuid,
  p_numero_version integer
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  factores jsonb;
  resumen text;
BEGIN
  SELECT version.factores, version.resumen_came
    INTO factores, resumen
    FROM public.foda_versiones_oficiales AS version
    WHERE version.ciclo_id = p_ciclo_id
      AND version.numero_version = p_numero_version;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'No se encontró la versión oficial % que debe restaurarse.', p_numero_version
      USING ERRCODE = 'P0002';
  END IF;

  UPDATE public.foda_estado_analisis
    SET estado = 'borrador',
        version_oficial_actual = NULL,
        actualizado_en = now(),
        actualizado_por = (SELECT auth.uid())
    WHERE ciclo_id = p_ciclo_id;

  DELETE FROM public.matriz_foda
    WHERE ciclo_id = p_ciclo_id;

  INSERT INTO public.matriz_foda (
    ciclo_id,
    cuadrante,
    codigo_factor,
    descripcion_consolidada,
    prioridad
  )
  SELECT
    p_ciclo_id,
    factor.cuadrante::public.cuadrante_foda,
    factor.codigo_factor,
    factor.descripcion_consolidada,
    COALESCE(factor.prioridad, NULLIF(substring(factor.codigo_factor FROM '[0-9]+$'), '')::integer, 1)
  FROM jsonb_to_recordset(factores) AS factor(
    cuadrante text,
    codigo_factor text,
    descripcion_consolidada text,
    prioridad integer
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
        version_oficial_actual = p_numero_version,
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
      'descripcion_consolidada', factor.descripcion_consolidada,
      'prioridad', factor.prioridad
    ) ORDER BY factor.cuadrante::text, factor.prioridad)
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

  SELECT GREATEST(
      COALESCE((
        SELECT max(version.numero_version)
        FROM public.foda_versiones_oficiales AS version
        WHERE version.ciclo_id = p_ciclo_id
      ), 0),
      COALESCE((
        SELECT max(evento.version_afectada)
        FROM public.foda_mantenimiento_eventos AS evento
        WHERE evento.ciclo_id = p_ciclo_id
          AND evento.version_afectada IS NOT NULL
          AND evento.realizado_en > COALESCE((
            SELECT max(limpieza.realizado_en)
            FROM public.foda_mantenimiento_eventos AS limpieza
            WHERE limpieza.ciclo_id = p_ciclo_id
              AND limpieza.accion = 'eliminar_foda_ciclo'
          ), '-infinity'::timestamptz)
      ), 0)
    ) + 1
    INTO nueva_version;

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

REVOKE ALL ON FUNCTION public.guardar_analisis_foda_came(uuid, jsonb, text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.guardar_analisis_foda_came(uuid, jsonb, text) TO authenticated;
REVOKE ALL ON FUNCTION public.oficializar_foda_came(uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.oficializar_foda_came(uuid) TO authenticated;
REVOKE ALL ON FUNCTION public.descartar_borrador_foda(uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.descartar_borrador_foda(uuid) TO authenticated;
REVOKE ALL ON FUNCTION public.restaurar_version_foda_mantenimiento(uuid, integer) FROM PUBLIC, anon, authenticated;

NOTIFY pgrst, 'reload schema';

COMMIT;
