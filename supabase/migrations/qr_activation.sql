-- Run after dynamic_qr.sql. Existing permanent URLs and destinations are preserved.
begin;
alter table public.dynamic_qrs add column if not exists card_number bigint generated always as identity;
create unique index if not exists dynamic_qrs_card_number_unique on public.dynamic_qrs(card_number);
alter table public.dynamic_qrs add column if not exists activation_key uuid not null default gen_random_uuid();
-- Public callers can check only the status of a specific opaque QR identifier.
create or replace function public.dynamic_qr_status(p_code uuid) returns jsonb
language sql security definer set search_path='' as $$
 select jsonb_build_object('card_number',card_number,'status',case when not enabled then 'paused' when destination is null then 'unassigned' else 'active' end)
 from public.dynamic_qrs where code=p_code;
$$;
revoke all on function public.dynamic_qr_status(uuid) from public;
grant execute on function public.dynamic_qr_status(uuid) to anon, authenticated;
-- Atomic one-time activation; only the holder of the private activation key can claim it.
create or replace function public.activate_dynamic_qr(p_code uuid,p_key uuid,p_destination text) returns boolean
language plpgsql security definer set search_path='' as $$
begin
 if p_destination is null or char_length(p_destination)>4000 or p_destination !~ '^https?://[^[:space:]]+$' then return false; end if;
 update public.dynamic_qrs set destination=p_destination, activation_key=gen_random_uuid()
 where code=p_code and activation_key=p_key and enabled and destination is null;
 return found;
end;
$$;
revoke all on function public.activate_dynamic_qr(uuid,uuid,text) from public;
grant execute on function public.activate_dynamic_qr(uuid,uuid,text) to anon, authenticated;
commit;
