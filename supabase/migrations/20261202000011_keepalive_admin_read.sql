-- Let the service role (local scripts only, never the app) read the heartbeat row to check
-- when the keep-alive last ran. Users still cannot read or write it.
grant select on public.keepalive to service_role;
