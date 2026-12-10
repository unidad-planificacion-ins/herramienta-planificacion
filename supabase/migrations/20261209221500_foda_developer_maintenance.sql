BEGIN;

CREATE TABLE IF NOT EXISTS public.foda_mantenimiento_autorizados (
  usuario_id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  autorizado_en timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE public.foda_mantenimiento_autorizados ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.foda_mantenimiento_autorizados FROM PUBLIC, anon, authenticated;

CREATE TABLE IF NOT EXISTS public.foda_mantenimiento_eventos (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  ciclo_id uuid NOT NULL REFERENCES public.ciclos_anuales(id),
  accion text NOT NULL CHECK (accion IN (
    'revertir_oficializacion',
    'eliminar_version',
    'eliminar_foda_ciclo'
  )),
  version_afectada integer,
  version_restaurada integer,
  motivo text NOT NULL,
  realizado_por uuid NOT NULL REFERENCES auth.users(id),
  realizado_en timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS foda_mantenimiento_eventos_ciclo_idx
  ON public.foda_mantenimiento_eventos (ciclo_id, realizado_en DESC);

ALTER TABLE public.foda_mantenimiento_eventos ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.foda_mantenimiento_eventos FROM PUBLIC, anon, authenticated;

DO $$
DECLARE
  desarrollador_id uuid;
BEGIN
  SELECT usuario.id
    INTO desarrollador_id
    FROM auth.users AS usuario
    JOIN public.perfiles_usuarios AS perfil ON perfil.id = usuario.id
    WHERE lower(usuario.email) = 'roberto.rodas@salud.gob.sv'
      AND perfil.rol = 'admin_planificacion';

  IF desarrollador_id IS NULL THEN
    RAISE EXCEPTION 'No se encontró la cuenta de desarrollador autorizada con rol admin_planificacion.';
  END IF;

  INSERT INTO public.foda_mantenimiento_autorizados (usuario_id)
  VALUES (desarrollador_id)
  ON CONFLICT (usuario_id) DO NOTHING;
END;
$$;

CREATE OR REPLACE FUNCTION public.puede_mantener_foda_pruebas()
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT (SELECT auth.uid()) IS NOT NULL
    AND public.es_planificador_foda()
    AND EXISTS (
      SELECT 1
      FROM public.foda_mantenimiento_autorizados AS autorizado
      WHERE autorizado.usuario_id = (SELECT auth.uid())
    );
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
        version_oficial_actual = p_numero_version,
        actualizado_en = now(),
        actualizado_por = (SELECT auth.uid())
    WHERE ciclo_id = p_ciclo_id;
END;
$$;

CREATE OR REPLACE FUNCTION public.revertir_ultima_oficializacion_foda(
  p_ciclo_id uuid,
  p_motivo text
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  estado_actual public.foda_estado_analisis%ROWTYPE;
  version_anulada integer;
  version_restaurada integer;
  estado_resultante text;
BEGIN
  IF NOT public.puede_mantener_foda_pruebas() THEN
    RAISE EXCEPTION 'Esta herramienta está reservada a la cuenta autorizada con rol Planificador INS.'
      USING ERRCODE = '42501';
  END IF;
  IF char_length(trim(COALESCE(p_motivo, ''))) < 10
    OR char_length(trim(COALESCE(p_motivo, ''))) > 500 THEN
    RAISE EXCEPTION 'El motivo de la reversión debe tener entre 10 y 500 caracteres.'
      USING ERRCODE = '22023';
  END IF;

  SELECT *
    INTO estado_actual
    FROM public.foda_estado_analisis
    WHERE ciclo_id = p_ciclo_id
    FOR UPDATE;

  IF NOT FOUND OR estado_actual.estado <> 'oficial'
    OR estado_actual.version_oficial_actual IS NULL THEN
    RAISE EXCEPTION 'El ciclo no tiene una versión oficial activa que pueda revertirse.'
      USING ERRCODE = 'P0001';
  END IF;

  version_anulada := estado_actual.version_oficial_actual;
  SELECT max(version.numero_version)
    INTO version_restaurada
    FROM public.foda_versiones_oficiales AS version
    WHERE version.ciclo_id = p_ciclo_id
      AND version.numero_version < version_anulada;

  IF NOT EXISTS (
    SELECT 1
    FROM public.foda_versiones_oficiales AS version
    WHERE version.ciclo_id = p_ciclo_id
      AND version.numero_version = version_anulada
  ) THEN
    RAISE EXCEPTION 'No se encontró la versión oficial activa que debe revertirse.'
      USING ERRCODE = 'P0002';
  END IF;

  DELETE FROM public.foda_versiones_oficiales
    WHERE ciclo_id = p_ciclo_id
      AND numero_version = version_anulada;

  IF version_restaurada IS NULL THEN
    UPDATE public.foda_estado_analisis
      SET estado = 'borrador',
          version_oficial_actual = NULL,
          actualizado_en = now(),
          actualizado_por = (SELECT auth.uid())
      WHERE ciclo_id = p_ciclo_id;
    estado_resultante := 'borrador';
  ELSE
    PERFORM public.restaurar_version_foda_mantenimiento(p_ciclo_id, version_restaurada);
    estado_resultante := 'oficial';
  END IF;

  INSERT INTO public.foda_mantenimiento_eventos (
    ciclo_id,
    accion,
    version_afectada,
    version_restaurada,
    motivo,
    realizado_por
  )
  VALUES (
    p_ciclo_id,
    'revertir_oficializacion',
    version_anulada,
    version_restaurada,
    trim(p_motivo),
    (SELECT auth.uid())
  );

  RETURN jsonb_build_object(
    'version_anulada', version_anulada,
    'version_restaurada', version_restaurada,
    'estado_resultante', estado_resultante
  );
END;
$$;

CREATE OR REPLACE FUNCTION public.eliminar_version_oficial_foda(
  p_ciclo_id uuid,
  p_numero_version integer,
  p_motivo text
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  estado_actual public.foda_estado_analisis%ROWTYPE;
  version_restaurada integer;
  estado_resultante text;
BEGIN
  IF NOT public.puede_mantener_foda_pruebas() THEN
    RAISE EXCEPTION 'Esta herramienta está reservada a la cuenta autorizada con rol Planificador INS.'
      USING ERRCODE = '42501';
  END IF;
  IF p_numero_version IS NULL OR p_numero_version <= 0 THEN
    RAISE EXCEPTION 'Selecciona una versión oficial válida.'
      USING ERRCODE = '22023';
  END IF;
  IF char_length(trim(COALESCE(p_motivo, ''))) < 10
    OR char_length(trim(COALESCE(p_motivo, ''))) > 500 THEN
    RAISE EXCEPTION 'El motivo de la eliminación debe tener entre 10 y 500 caracteres.'
      USING ERRCODE = '22023';
  END IF;

  SELECT *
    INTO estado_actual
    FROM public.foda_estado_analisis
    WHERE ciclo_id = p_ciclo_id
    FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'No se encontró el estado del análisis para este ciclo.'
      USING ERRCODE = 'P0002';
  END IF;

  PERFORM 1
    FROM public.foda_versiones_oficiales AS version
    WHERE version.ciclo_id = p_ciclo_id
      AND version.numero_version = p_numero_version
    FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'No existe la versión oficial % en este ciclo.', p_numero_version
      USING ERRCODE = 'P0002';
  END IF;

  IF estado_actual.version_oficial_actual = p_numero_version
    AND estado_actual.estado = 'borrador' THEN
    RAISE EXCEPTION 'Descarta o finaliza primero el borrador de revisión antes de eliminar su versión oficial de referencia.'
      USING ERRCODE = 'P0001';
  END IF;

  IF estado_actual.estado = 'oficial'
    AND estado_actual.version_oficial_actual = p_numero_version THEN
    SELECT max(version.numero_version)
      INTO version_restaurada
      FROM public.foda_versiones_oficiales AS version
      WHERE version.ciclo_id = p_ciclo_id
        AND version.numero_version < p_numero_version;
  END IF;

  DELETE FROM public.foda_versiones_oficiales
    WHERE ciclo_id = p_ciclo_id
      AND numero_version = p_numero_version;

  IF estado_actual.estado = 'oficial'
    AND estado_actual.version_oficial_actual = p_numero_version THEN
    IF version_restaurada IS NULL THEN
      UPDATE public.foda_estado_analisis
        SET estado = 'borrador',
            version_oficial_actual = NULL,
            actualizado_en = now(),
            actualizado_por = (SELECT auth.uid())
        WHERE ciclo_id = p_ciclo_id;
      estado_resultante := 'borrador';
    ELSE
      PERFORM public.restaurar_version_foda_mantenimiento(p_ciclo_id, version_restaurada);
      estado_resultante := 'oficial';
    END IF;
  ELSE
    UPDATE public.foda_estado_analisis
      SET actualizado_en = now(),
          actualizado_por = (SELECT auth.uid())
      WHERE ciclo_id = p_ciclo_id;
    estado_resultante := estado_actual.estado;
  END IF;

  INSERT INTO public.foda_mantenimiento_eventos (
    ciclo_id,
    accion,
    version_afectada,
    version_restaurada,
    motivo,
    realizado_por
  )
  VALUES (
    p_ciclo_id,
    'eliminar_version',
    p_numero_version,
    version_restaurada,
    trim(p_motivo),
    (SELECT auth.uid())
  );

  RETURN jsonb_build_object(
    'version_eliminada', p_numero_version,
    'version_restaurada', version_restaurada,
    'estado_resultante', estado_resultante
  );
END;
$$;

CREATE OR REPLACE FUNCTION public.eliminar_foda_ciclo_pruebas(
  p_ciclo_id uuid,
  p_motivo text
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  estado_actual public.foda_estado_analisis%ROWTYPE;
BEGIN
  IF NOT public.puede_mantener_foda_pruebas() THEN
    RAISE EXCEPTION 'Esta herramienta está reservada a la cuenta autorizada con rol Planificador INS.'
      USING ERRCODE = '42501';
  END IF;
  IF char_length(trim(COALESCE(p_motivo, ''))) < 10
    OR char_length(trim(COALESCE(p_motivo, ''))) > 500 THEN
    RAISE EXCEPTION 'El motivo de la eliminación debe tener entre 10 y 500 caracteres.'
      USING ERRCODE = '22023';
  END IF;

  PERFORM 1
    FROM public.ciclos_anuales
    WHERE id = p_ciclo_id
    FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'No se encontró el ciclo seleccionado.'
      USING ERRCODE = 'P0002';
  END IF;

  SELECT *
    INTO estado_actual
    FROM public.foda_estado_analisis
    WHERE ciclo_id = p_ciclo_id
    FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'No se encontró el estado del análisis para este ciclo.'
      USING ERRCODE = 'P0002';
  END IF;

  PERFORM 1
    FROM public.foda_estado_aportes
    WHERE ciclo_id = p_ciclo_id
    FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'No se encontró el estado de recepción de aportes para este ciclo.'
      USING ERRCODE = 'P0002';
  END IF;

  UPDATE public.foda_estado_analisis
    SET estado = 'borrador',
        version_oficial_actual = NULL,
        actualizado_en = now(),
        actualizado_por = (SELECT auth.uid())
    WHERE ciclo_id = p_ciclo_id;

  UPDATE public.foda_estado_aportes
    SET aportes_abiertos = true,
        actualizado_en = now(),
        actualizado_por = (SELECT auth.uid())
    WHERE ciclo_id = p_ciclo_id;

  DELETE FROM public.foda_aportes_participantes
    WHERE ciclo_id = p_ciclo_id;
  DELETE FROM public.matriz_foda
    WHERE ciclo_id = p_ciclo_id;
  DELETE FROM public.foda_analisis_ejecutivo
    WHERE ciclo_id = p_ciclo_id;
  DELETE FROM public.foda_versiones_oficiales
    WHERE ciclo_id = p_ciclo_id;

  UPDATE public.foda_estado_analisis
    SET estado = 'sin_borrador',
        version_oficial_actual = NULL,
        actualizado_en = now(),
        actualizado_por = (SELECT auth.uid())
    WHERE ciclo_id = p_ciclo_id;

  INSERT INTO public.foda_mantenimiento_eventos (
    ciclo_id,
    accion,
    motivo,
    realizado_por
  )
  VALUES (
    p_ciclo_id,
    'eliminar_foda_ciclo',
    trim(p_motivo),
    (SELECT auth.uid())
  );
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

REVOKE ALL ON FUNCTION public.puede_mantener_foda_pruebas() FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.restaurar_version_foda_mantenimiento(uuid, integer) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.revertir_ultima_oficializacion_foda(uuid, text) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.eliminar_version_oficial_foda(uuid, integer, text) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.eliminar_foda_ciclo_pruebas(uuid, text) FROM PUBLIC, anon;

GRANT EXECUTE ON FUNCTION public.puede_mantener_foda_pruebas() TO authenticated;
GRANT EXECUTE ON FUNCTION public.revertir_ultima_oficializacion_foda(uuid, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.eliminar_version_oficial_foda(uuid, integer, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.eliminar_foda_ciclo_pruebas(uuid, text) TO authenticated;

NOTIFY pgrst, 'reload schema';

COMMIT;
