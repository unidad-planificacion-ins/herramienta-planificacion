BEGIN;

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
BEGIN
  IF NOT public.es_planificador_foda() THEN
    RAISE EXCEPTION 'Solo Planificación puede guardar el análisis FODA-CAME.'
      USING ERRCODE = '42501';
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

  IF jsonb_array_length(p_factores) = 0 OR EXISTS (
    SELECT 1
    FROM jsonb_array_elements(p_factores) AS entry(value)
    WHERE jsonb_typeof(entry.value) <> 'object'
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

  IF NULLIF(trim(p_resumen), '') IS NULL THEN
    RAISE EXCEPTION 'El análisis CAME no puede estar vacío.'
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
END;
$$;

REVOKE ALL ON FUNCTION public.guardar_analisis_foda_came(uuid, jsonb, text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.guardar_analisis_foda_came(uuid, jsonb, text) TO authenticated;

NOTIFY pgrst, 'reload schema';

COMMIT;
