-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/037_logs_schema_fix.sql:logs_schema_fix:file" type="file" identity="logs_schema_fix" parent="~/.framework/migrations/archive/consolidated-previous/037_logs_schema_fix.sql"]
-- Migration: fix logs table schema drift by adding source/source_type/source_id/person_id/app_id/type_id/created_by
-- columns that existing code already writes, and enable RLS for tenant isolation.

ALTER TABLE public.logs
  ADD COLUMN IF NOT EXISTS source text,
  ADD COLUMN IF NOT EXISTS source_type text,
  ADD COLUMN IF NOT EXISTS source_id uuid,
  ADD COLUMN IF NOT EXISTS person_id uuid,
  ADD COLUMN IF NOT EXISTS app_id uuid,
  ADD COLUMN IF NOT EXISTS type_id uuid,
  ADD COLUMN IF NOT EXISTS created_by uuid;

-- Replace existing FKs (with either old or new names) with the canonical names.
ALTER TABLE public.logs DROP CONSTRAINT IF EXISTS fk_logs_app;
ALTER TABLE public.logs ADD CONSTRAINT fk_logs_app
  FOREIGN KEY (app_id) REFERENCES public.apps(id) ON DELETE SET NULL;

ALTER TABLE public.logs DROP CONSTRAINT IF EXISTS fk_logs_type;
ALTER TABLE public.logs ADD CONSTRAINT fk_logs_type
  FOREIGN KEY (type_id) REFERENCES public.types(id) ON DELETE RESTRICT;

ALTER TABLE public.logs DROP CONSTRAINT IF EXISTS fk_logs_created_by;
ALTER TABLE public.logs ADD CONSTRAINT fk_logs_created_by
  FOREIGN KEY (created_by) REFERENCES public.people(id) ON DELETE SET NULL;

ALTER TABLE public.logs DROP CONSTRAINT IF EXISTS fk_logs_person;
ALTER TABLE public.logs DROP CONSTRAINT IF EXISTS fk_logs_person_id;
ALTER TABLE public.logs ADD CONSTRAINT fk_logs_person_id
  FOREIGN KEY (person_id) REFERENCES public.people(id) ON DELETE SET NULL;

ALTER TABLE public.logs ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS logs_access ON public.logs;
CREATE POLICY logs_access ON public.logs FOR ALL
  USING (
    account_id IN (SELECT public.get_accessible_accounts(public.current_actor_id()))
    OR created_by = public.current_actor_id()
    OR person_id = public.current_actor_id()
    OR public.current_actor_id() IS NULL
  );
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/037_logs_schema_fix.sql:logs_schema_fix:file"]
