-- Run once in the existing Business Connect database. Does not modify existing businesses.
create table public.dynamic_qrs (
 code uuid primary key default gen_random_uuid(),
 label text not null check (char_length(label) between 1 and 160),
 destination text check (destination is null or (char_length(destination)<=4000 and destination ~ '^https?://[^[:space:]]+$')),
 enabled boolean not null default true,
 scan_count bigint not null default 0,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
alter table public.dynamic_qrs enable row level security;
revoke all on public.dynamic_qrs from anon, authenticated;
grant select on public.dynamic_qrs to authenticated;
grant insert(label,destination,enabled) on public.dynamic_qrs to authenticated;
grant update(label,destination,enabled) on public.dynamic_qrs to authenticated;
create policy qr_admin_select on public.dynamic_qrs for select to authenticated using(public.is_admin());
create policy qr_admin_insert on public.dynamic_qrs for insert to authenticated with check(public.is_admin());
create policy qr_admin_update on public.dynamic_qrs for update to authenticated using(public.is_admin()) with check(public.is_admin());
create function public.qr_touch() returns trigger language plpgsql set search_path='' as $$ begin new.updated_at=now(); return new; end $$;
create trigger qr_touch before update of label,destination,enabled on public.dynamic_qrs for each row execute function public.qr_touch();
-- Only return a destination for the supplied opaque identifier; never expose the inventory.
create function public.resolve_dynamic_qr(p_code uuid) returns text language plpgsql security definer set search_path='' as $$
declare target text;
begin
 update public.dynamic_qrs set scan_count=scan_count+1 where code=p_code and enabled and destination is not null returning destination into target;
 return target;
end $$;
revoke all on function public.resolve_dynamic_qr(uuid) from public;
grant execute on function public.resolve_dynamic_qr(uuid) to anon, authenticated;
