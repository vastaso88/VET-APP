-- The weekly and monthly question quotas can be edited in the admin portal (Pricing).
-- Apply after 20261216150000_align_pricing_entitlements.sql. Idempotent.
--
-- No row is created here on purpose: an API older than this change accepts exactly the 15
-- rows of the first pricing migration and closes every plan when it finds more. A row
-- appears only when an admin saves a quota, so save one only after the API is deployed.

begin;

alter table public.pricing_plan_features
  drop constraint if exists pricing_plan_features_feature_check;
alter table public.pricing_plan_features
  add constraint pricing_plan_features_feature_check check (feature in
    ('max_pets','max_chats_per_pet','daily_questions','max_devices','daily_sonnet_answers',
       'weekly_questions','monthly_questions'));

create or replace function public.admin_pricing_save_feature(
  p_admin_id uuid, p_plan text, p_feature text, p_enabled boolean,
  p_quota integer, p_code_digest text
) returns void language plpgsql security invoker set search_path=public as $$
declare
  v_before public.pricing_plan_features%rowtype;
  v_after public.pricing_plan_features%rowtype;
begin
  if current_user <> 'service_role' then raise exception 'Forbidden' using errcode='42501'; end if;
  if p_plan not in ('plus','pro','ultra')
    or p_feature not in ('max_pets','max_chats_per_pet','daily_questions','max_devices','daily_sonnet_answers',
       'weekly_questions','monthly_questions')
    or p_enabled is null or p_quota is null or p_quota < 0 or p_quota > 2000 then
    raise exception 'Invalid feature configuration' using errcode='22023';
  end if;
  perform public.admin_pricing_consume_totp(p_admin_id,p_code_digest);
  select * into v_before from public.pricing_plan_features
    where plan=p_plan and feature=p_feature for update;
  insert into public.pricing_plan_features(plan,feature,enabled,quota,updated_by)
  values(p_plan,p_feature,p_enabled,p_quota,p_admin_id)
  on conflict (plan,feature) do update set
    enabled=excluded.enabled, quota=excluded.quota,
    updated_at=now(), updated_by=excluded.updated_by
  returning * into v_after;
  insert into public.pricing_admin_audit
    (admin_id,entity_type,entity_key,before_value,after_value)
  values(p_admin_id,'feature',p_plan||':'||p_feature,
         to_jsonb(v_before),to_jsonb(v_after));
end $$;
revoke all on function public.admin_pricing_save_feature(uuid,text,text,boolean,integer,text)
  from public,anon,authenticated;
grant execute on function public.admin_pricing_save_feature(uuid,text,text,boolean,integer,text)
  to service_role;

commit;
