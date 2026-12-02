-- Keep-alive heartbeat. Supabase pauses free projects after 7 days without *database*
-- activity; the old ping (auth settings endpoint) never reached Postgres, so it did not count.
-- The daily GitHub Action now calls rpc_keepalive(), which writes one row.
-- The table has row-level security with no policies, so nobody can read or change it
-- directly; the function only updates the timestamp and returns it.

create table if not exists public.keepalive (
  id        smallint primary key default 1 check (id = 1),
  pinged_at timestamptz not null default now(),
  pings     bigint not null default 0
);
alter table public.keepalive enable row level security;
revoke all on public.keepalive from anon, authenticated;
insert into public.keepalive (id) values (1) on conflict (id) do nothing;

create or replace function public.rpc_keepalive()
returns timestamptz
language sql
volatile
security definer
set search_path = public
as $$
  update public.keepalive set pinged_at = now(), pings = pings + 1 where id = 1
  returning pinged_at;
$$;

revoke execute on function public.rpc_keepalive() from public;
grant execute on function public.rpc_keepalive() to anon, authenticated, service_role;
