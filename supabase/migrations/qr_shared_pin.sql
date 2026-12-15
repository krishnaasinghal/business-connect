-- Run after dynamic_qr.sql; also works if qr_activation.sql was already applied.
begin;
alter table public.dynamic_qrs add column if not exists card_number bigint generated always as identity;
create unique index if not exists dynamic_qrs_card_number_unique on public.dynamic_qrs(card_number);
alter table public.dynamic_qrs add column if not exists activation_attempts integer not null default 0;
alter table public.dynamic_qrs add column if not exists activation_window timestamptz;
create schema if not exists qr_private;
revoke all on schema qr_private from public, anon, authenticated;
create table if not exists qr_private.settings (id boolean primary key default true check(id), pin text not null check(pin ~ '^[0-9]{4}$'));
revoke all on qr_private.settings from public, anon, authenticated;
-- Choose your common four-digit PIN here before running. Change later with UPDATE.
insert into qr_private.settings(id,pin) values(true,'2580') on conflict(id) do nothing;
create or replace function public.qr_numeric_label() returns trigger language plpgsql set search_path='' as $$
begin new.label := new.card_number::text; return new; end $$;
drop trigger if exists qr_numeric_label on public.dynamic_qrs;
create trigger qr_numeric_label before insert on public.dynamic_qrs for each row execute function public.qr_numeric_label();
create or replace function public.dynamic_qr_status(p_code uuid) returns jsonb language sql security definer set search_path='' as $$
 select jsonb_build_object('card_number',card_number,'status',case when not enabled then 'paused' when destination is null then 'unassigned' else 'active' end) from public.dynamic_qrs where code=p_code;
$$;
revoke all on function public.dynamic_qr_status(uuid) from public;
grant execute on function public.dynamic_qr_status(uuid) to anon, authenticated;
drop function if exists public.activate_dynamic_qr(uuid,uuid,text);
create or replace function public.activate_dynamic_qr(p_code uuid,p_key text,p_destination text) returns boolean language plpgsql security definer set search_path='' as $$
declare r public.dynamic_qrs%rowtype; expected text;
begin
 if p_destination is null or char_length(p_destination)>4000 or p_destination !~ '^https?://[^[:space:]]+$' or p_key is null or p_key !~ '^[0-9]{4}$' then return false; end if;
 select * into r from public.dynamic_qrs where code=p_code for update;
 if not found or not r.enabled or r.destination is not null then return false; end if;
 if r.activation_window is null or r.activation_window < now()-interval '15 minutes' then r.activation_attempts:=0; r.activation_window:=now(); end if;
 if r.activation_attempts>=5 then return false; end if;
 select pin into expected from qr_private.settings where id=true;
 if expected is null or p_key<>expected then
 update public.dynamic_qrs set activation_attempts=r.activation_attempts+1,activation_window=r.activation_window where code=p_code; return false;
 end if;
 update public.dynamic_qrs set destination=p_destination,activation_attempts=0,activation_window=null where code=p_code;
 return true;
end $$;
revoke all on function public.activate_dynamic_qr(uuid,text,text) from public;
grant execute on function public.activate_dynamic_qr(uuid,text,text) to anon, authenticated;
commit;
