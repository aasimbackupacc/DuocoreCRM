-- ============================================================
-- 060_grant_table_privileges.sql — restore table/sequence grants
--                                  for `authenticated` & `service_role`
--
-- Fresh hosted Supabase projects pushed via `supabase db push`
-- may create `public` tables without `SELECT/INSERT/UPDATE/DELETE`
-- grants for `authenticated` and `service_role`, causing PostgREST
-- requests (e.g. `profiles` lookup on login) to fail with:
--   42501: permission denied for table profiles
--
-- Grant standard DML privileges across `public`, then re-apply the
-- intentional restrictions from migrations 027 and 054.
-- ============================================================

GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO authenticated, service_role;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO authenticated, service_role;

-- Migration 027: recipients may only mark notifications as read.
REVOKE UPDATE ON public.notifications FROM authenticated;
GRANT UPDATE (read_at) ON public.notifications TO authenticated;

-- Migration 054: pending_message_statuses is server/service_role-only.
REVOKE ALL ON TABLE public.pending_message_statuses FROM anon, authenticated;

-- Keep future tables/sequences in `public` usable by PostgREST.
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public
  GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO authenticated, service_role;
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public
  GRANT USAGE, SELECT ON SEQUENCES TO authenticated, service_role;
