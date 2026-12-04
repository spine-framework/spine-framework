-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/036_system_settings.sql:system_settings:file" type="file" identity="system_settings" parent="~/.framework/migrations/archive/consolidated-previous/036_system_settings.sql"]
-- Migration: generic system_settings table for framework configuration and per-scope overrides.
-- Supports global, app, account, source, principal, and tool-scoped configuration values.

CREATE TABLE IF NOT EXISTS public.system_settings (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  scope text NOT NULL DEFAULT 'global',
  scope_id text,
  key text NOT NULL,
  value jsonb NOT NULL DEFAULT '{}',
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE UNIQUE INDEX IF NOT EXISTS idx_system_settings_scope
  ON public.system_settings (key, scope, scope_id)
  WHERE scope_id IS NOT NULL;

CREATE UNIQUE INDEX IF NOT EXISTS idx_system_settings_global
  ON public.system_settings (key, scope)
  WHERE scope_id IS NULL;

CREATE INDEX IF NOT EXISTS idx_system_settings_key ON public.system_settings (key);

CREATE OR REPLACE FUNCTION public.updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER set_system_settings_updated_at
  BEFORE UPDATE ON public.system_settings
  FOR EACH ROW EXECUTE FUNCTION public.updated_at_column();

ALTER TABLE public.system_settings ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS system_settings_read ON public.system_settings;
CREATE POLICY system_settings_read ON public.system_settings FOR SELECT
  USING (true);

DROP POLICY IF EXISTS system_settings_modify ON public.system_settings;
CREATE POLICY system_settings_modify ON public.system_settings FOR ALL
  USING (
    public.person_is_system_admin(public.current_actor_id())
    OR public.current_actor_id() IS NULL
  );

-- Seed the default admin-data logging configuration.
INSERT INTO public.system_settings (scope, key, value)
VALUES (
  'global',
  'logging',
  '{"levels": ["timing", "errors"], "overrides": []}'::jsonb
)
ON CONFLICT (key, scope) WHERE scope_id IS NULL DO UPDATE
  SET value = EXCLUDED.value;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/036_system_settings.sql:system_settings:file"]
