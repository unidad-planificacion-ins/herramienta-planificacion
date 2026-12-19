BEGIN;

DO $$
DECLARE
  valores_configurados jsonb;
  actividades_actualizadas integer;
BEGIN
  IF EXISTS (
    SELECT anio_requerido
    FROM (VALUES (2026), (2027)) AS anios_requeridos(anio_requerido)
    WHERE NOT EXISTS (
      SELECT 1
      FROM public.ciclos_anuales AS ciclo
      WHERE ciclo.anio = anio_requerido
    )
  ) THEN
    RAISE EXCEPTION 'No se encontraron ciclos anuales para 2026 y 2027. No se realizaron cambios.';
  END IF;

  SELECT configuracion.valores
  INTO valores_configurados
  FROM public.configuracion_ponderacion_gerencial AS configuracion
  WHERE configuracion.id = 1;

  IF valores_configurados IS NULL OR NOT EXISTS (
    SELECT 1
    FROM jsonb_array_elements(valores_configurados) AS elemento(valor)
    WHERE (elemento.valor #>> '{}')::numeric = 1
  ) THEN
    RAISE EXCEPTION 'La ponderación 1 no está habilitada en la configuración gerencial. Habilítela antes de ejecutar este script.';
  END IF;

  UPDATE public.actividades_poa AS actividad
  SET ponderacion = 1
  FROM public.ciclos_anuales AS ciclo
  WHERE actividad.ciclo_id = ciclo.id
    AND ciclo.anio IN (2026, 2027)
    AND actividad.ponderacion IS DISTINCT FROM 1;

  GET DIAGNOSTICS actividades_actualizadas = ROW_COUNT;
  RAISE NOTICE 'Actividades actualizadas a ponderación 1: %', actividades_actualizadas;
END;
$$;

SELECT
  ciclo.anio,
  COUNT(actividad.id) AS total_actividades,
  COUNT(actividad.id) FILTER (WHERE actividad.ponderacion = 1) AS actividades_con_ponderacion_1,
  COUNT(actividad.id) FILTER (WHERE actividad.ponderacion IS DISTINCT FROM 1) AS actividades_pendientes
FROM public.ciclos_anuales AS ciclo
LEFT JOIN public.actividades_poa AS actividad
  ON actividad.ciclo_id = ciclo.id
WHERE ciclo.anio IN (2026, 2027)
GROUP BY ciclo.anio
ORDER BY ciclo.anio;

COMMIT;
