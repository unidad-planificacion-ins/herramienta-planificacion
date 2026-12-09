ALTER TABLE public.matriz_riesgos
  ADD COLUMN IF NOT EXISTS evidencia_materializacion_storage_path text,
  ADD COLUMN IF NOT EXISTS evidencia_materializacion_url text;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint
    WHERE conname = 'matriz_riesgos_evidencia_materializacion_url_http_check'
      AND conrelid = 'public.matriz_riesgos'::regclass
  ) THEN
    ALTER TABLE public.matriz_riesgos
      ADD CONSTRAINT matriz_riesgos_evidencia_materializacion_url_http_check
      CHECK (
        evidencia_materializacion_url IS NULL
        OR evidencia_materializacion_url ~* '^https?://'
      );
  END IF;
END;
$$;

COMMENT ON COLUMN public.matriz_riesgos.evidencia_materializacion_storage_path
  IS 'Ruta del archivo de respaldo de la materialización en el bucket evidencias-ins.';

COMMENT ON COLUMN public.matriz_riesgos.evidencia_materializacion_url
  IS 'Enlace HTTP/HTTPS al respaldo externo de la materialización.';
