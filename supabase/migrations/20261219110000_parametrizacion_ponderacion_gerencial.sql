BEGIN;

CREATE TABLE IF NOT EXISTS public.configuracion_ponderacion_gerencial (
  id smallint PRIMARY KEY CHECK (id = 1),
  valores jsonb NOT NULL DEFAULT '[1, 1.5, 2]'::jsonb,
  texto_ayuda text NOT NULL DEFAULT 'Peso estratégico interno INS:
• 1.0: Operativa estándar
• 1.5: Prioritaria de unidad
• 2.0: Estratégica / Alto impacto',
  actualizado_en timestamptz NOT NULL DEFAULT now(),
  actualizado_por uuid REFERENCES auth.users(id) ON DELETE SET NULL,
  CONSTRAINT ponderacion_gerencial_valores_validos
    CHECK (
      jsonb_typeof(valores) = 'array'
      AND jsonb_array_length(valores) BETWEEN 1 AND 10
    )
);

INSERT INTO public.configuracion_ponderacion_gerencial (
  id, valores, texto_ayuda
) VALUES (
  1,
  '[1, 1.5, 2]'::jsonb,
  'Peso estratégico interno INS:
• 1.0: Operativa estándar
• 1.5: Prioritaria de unidad
• 2.0: Estratégica / Alto impacto'
) ON CONFLICT (id) DO NOTHING;

ALTER TABLE public.configuracion_ponderacion_gerencial ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS configuracion_ponderacion_gerencial_select
  ON public.configuracion_ponderacion_gerencial;
CREATE POLICY configuracion_ponderacion_gerencial_select
  ON public.configuracion_ponderacion_gerencial FOR SELECT TO authenticated
  USING (true);

DROP POLICY IF EXISTS configuracion_ponderacion_gerencial_update
  ON public.configuracion_ponderacion_gerencial;
CREATE POLICY configuracion_ponderacion_gerencial_update
  ON public.configuracion_ponderacion_gerencial FOR UPDATE TO authenticated
  USING (public.es_planificador_foda())
  WITH CHECK (public.es_planificador_foda());

REVOKE ALL ON TABLE public.configuracion_ponderacion_gerencial FROM PUBLIC, anon;
GRANT SELECT, UPDATE ON TABLE public.configuracion_ponderacion_gerencial TO authenticated;

CREATE OR REPLACE FUNCTION public.validar_configuracion_ponderacion_gerencial()
RETURNS trigger
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = public
AS $$
DECLARE
  elemento jsonb;
BEGIN
  IF jsonb_typeof(NEW.valores) <> 'array'
    OR jsonb_array_length(NEW.valores) < 1
    OR jsonb_array_length(NEW.valores) > 10 THEN
    RAISE EXCEPTION 'La configuración debe contener entre 1 y 10 valores.';
  END IF;

  FOR elemento IN SELECT value FROM jsonb_array_elements(NEW.valores)
  LOOP
    IF jsonb_typeof(elemento) <> 'number'
      OR (elemento #>> '{}')::numeric < 1
      OR (elemento #>> '{}')::numeric > 5 THEN
      RAISE EXCEPTION 'Todos los valores de ponderación deben ser números entre 1 y 5.';
    END IF;
  END LOOP;

  IF NULLIF(BTRIM(NEW.texto_ayuda), '') IS NULL THEN
    RAISE EXCEPTION 'El texto de ayuda no puede estar vacío.';
  END IF;

  RETURN NEW;
END;
$$;

REVOKE ALL ON FUNCTION public.validar_configuracion_ponderacion_gerencial() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.validar_configuracion_ponderacion_gerencial() TO authenticated;

DROP TRIGGER IF EXISTS configuracion_ponderacion_gerencial_validar
  ON public.configuracion_ponderacion_gerencial;
CREATE TRIGGER configuracion_ponderacion_gerencial_validar
  BEFORE INSERT OR UPDATE ON public.configuracion_ponderacion_gerencial
  FOR EACH ROW
  EXECUTE FUNCTION public.validar_configuracion_ponderacion_gerencial();

CREATE OR REPLACE FUNCTION public.validar_ponderacion_gerencial()
RETURNS trigger
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = public
AS $$
DECLARE
  configuracion jsonb;
BEGIN
  IF NEW.ponderacion IS NULL THEN
    NEW.ponderacion := 1;
  END IF;

  IF NEW.ponderacion < 1 OR NEW.ponderacion > 5 THEN
    RAISE EXCEPTION 'La ponderación gerencial debe estar entre 1 y 5.';
  END IF;

  SELECT valores INTO configuracion
  FROM public.configuracion_ponderacion_gerencial
  WHERE id = 1;

  IF configuracion IS NULL THEN
    configuracion := '[1, 1.5, 2]'::jsonb;
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM jsonb_array_elements(configuracion) elemento
    WHERE ABS((elemento #>> '{}')::numeric - NEW.ponderacion) < 0.0001
  ) THEN
    RAISE EXCEPTION 'La ponderación gerencial % no está configurada.', NEW.ponderacion;
  END IF;

  RETURN NEW;
END;
$$;

REVOKE ALL ON FUNCTION public.validar_ponderacion_gerencial() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.validar_ponderacion_gerencial() TO authenticated;

DROP TRIGGER IF EXISTS actividades_poa_validar_ponderacion ON public.actividades_poa;
CREATE TRIGGER actividades_poa_validar_ponderacion
  BEFORE INSERT OR UPDATE OF ponderacion ON public.actividades_poa
  FOR EACH ROW
  EXECUTE FUNCTION public.validar_ponderacion_gerencial();

NOTIFY pgrst, 'reload schema';

COMMIT;
