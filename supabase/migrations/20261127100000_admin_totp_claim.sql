-- One TOTP code, one irreversible action (2026-11-27).
-- Idempotent. Run with the release (in production the owner runs it).
--
-- The erasure of an account on the owner's request (POST /admin/support-erasures) asks the
-- administrator for a TOTP code, the same step-up as the plan change. The backend has Supabase
-- Auth verify the code first, then claims its keyed digest here: the same register of used codes
-- as the plan change (admin_plan_totp_replay, 20261121222500_admin_plan_totp.sql), so a code
-- that authorised one action cannot authorise a second one within 2 minutes (TOTP validity
-- plus clock skew). Only the backend (service_role) may call it.

create or replace function public.admin_totp_claim(p_admin_id uuid, p_code_digest text)
returns boolean
language plpgsql
security invoker
set search_path = public
as $$
declare
    v_claimed uuid;
begin
    if current_user <> 'service_role' then
        raise exception 'Forbidden' using errcode = '42501';
    end if;
    if p_code_digest !~ '^[a-f0-9]{64}$' then
        raise exception 'Invalid proof digest' using errcode = '22023';
    end if;
    insert into public.admin_plan_totp_replay (admin_id, code_digest, used_at)
    values (p_admin_id, p_code_digest, now())
    on conflict (admin_id, code_digest) do update
        set used_at = excluded.used_at
        where public.admin_plan_totp_replay.used_at < now() - interval '2 minutes'
    returning admin_id into v_claimed;
    return v_claimed is not null;
end;
$$;

revoke all on function public.admin_totp_claim(uuid, text) from public, anon, authenticated;
grant execute on function public.admin_totp_claim(uuid, text) to service_role;

-- To undo:
--   drop function if exists public.admin_totp_claim(uuid, text);
