-- Read-only inventory. Run in Supabase SQL Editor; no data or policy changes.
begin read only;
select n.nspname as schema_name,c.relname as table_name,c.relrowsecurity as rls_enabled,c.relforcerowsecurity as force_rls
from pg_class c join pg_namespace n on n.oid=c.relnamespace
where n.nspname='public' and c.relkind in ('r','p') order by 2;
select schemaname,tablename,policyname,permissive,roles,cmd,qual,with_check
from pg_policies where schemaname='public' order by tablename,policyname;
select routine_schema,routine_name,grantee,privilege_type
from information_schema.routine_privileges where routine_schema='public' and grantee in ('PUBLIC','anon','authenticated') order by routine_name,grantee;
select p.oid::regprocedure as routine,p.prosecdef as security_definer,p.proconfig as configuration
from pg_proc p join pg_namespace n on n.oid=p.pronamespace where n.nspname='public' order by 1;
select table_name,grantee,privilege_type from information_schema.table_privileges
where table_schema='public' and grantee in ('PUBLIC','anon','authenticated') order by table_name,grantee,privilege_type;
commit;
