-- Run in Supabase > SQL Editor. READ-ONLY checks; nothing is changed.

-- 1) Tables WITHOUT Row Level Security (rowsecurity must be true for all)
select tablename, rowsecurity from pg_tables
where schemaname='public' order by rowsecurity, tablename;

-- 2) Tables with RLS on but NO policy (these are fully locked)
select c.relname from pg_class c join pg_namespace n on n.oid=c.relnamespace
where n.nspname='public' and c.relkind='r' and c.relrowsecurity
and not exists (select 1 from pg_policies p where p.schemaname='public' and p.tablename=c.relname);

-- 3) Every policy, to review who can read/write what
select tablename, policyname, cmd, roles, qual, with_check from pg_policies
where schemaname='public' order by tablename, cmd;

-- 4) Tables the anonymous (not logged in) role can touch - should be EMPTY
select table_name, privilege_type from information_schema.role_table_grants
where grantee='anon' and table_schema='public';

-- ONLY after reviewing 1-3, for each table showing rowsecurity=false:
-- alter table public.<table_name> enable row level security;
-- (then add a policy, e.g. business_id = the user's business, or the app will show no data)
