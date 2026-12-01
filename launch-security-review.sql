-- TITANS TACKLE: READ-ONLY PRODUCTION ACCESS REVIEW
-- Paste into Supabase SQL Editor and RUN.
-- This script DOES NOT change or delete rows, tables, policies or accounts.
-- Share the output with a reviewer; do not share user emails or GPS/photo contents.

-- 1. Expected tables: public.hikes, public.family_profiles, public.family_game_progress
select n.nspname as schema_name, c.relname as table_name,
       c.relrowsecurity as row_level_security_enabled,
       c.relforcerowsecurity as force_row_level_security,
       has_table_privilege('anon', c.oid, 'SELECT') as anon_has_select_grant,
       has_table_privilege('authenticated', c.oid, 'SELECT') as signed_in_has_select_grant
from pg_class c
join pg_namespace n on n.oid = c.relnamespace
where n.nspname = 'public'
  and c.relname in ('hikes','family_profiles','family_game_progress')
  and c.relkind in ('r','p')
order by c.relname;

-- 2. Exact policy conditions (inspect ownership checks for every operation)
select schemaname, tablename, policyname, permissive, roles, cmd, qual, with_check
from pg_policies
where schemaname = 'public'
  and tablename in ('hikes','family_profiles','family_game_progress')
order by tablename, cmd, policyname;

-- 3. Column names/types only; no personal records returned
select table_name, column_name, data_type, is_nullable
from information_schema.columns
where table_schema='public'
and table_name in ('hikes','family_profiles','family_game_progress')
order by table_name, ordinal_position;

-- IMPORTANT: Successful RLS policy listing does NOT prove users are isolated.
-- Before public launch, test with TWO separate authenticated test accounts:
-- A must not read/update/delete B's profiles, hikes or game-progress rows.
-- Confirm anonymous requests cannot read any private tables.
-- Do NOT use your production service_role/secret key for those tests.
