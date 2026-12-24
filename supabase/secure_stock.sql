-- Optional hardening for a single administrator. Run once in SQL Editor after
-- replacing the address. Other mobile clients will lose access to these tables.
begin;
do $block$
declare
  admin_id uuid;
  target text;
begin
  select id into strict admin_id from auth.users
    where lower(email) = lower('REPLACE_WITH_CONFIRMED_EMAIL')
      and email_confirmed_at is not null;
  foreach target in array array['users','equipments','assignments'] loop
    execute format('alter table public.%I enable row level security',target);
    execute format('revoke all on public.%I from anon, public',target);
    execute format('grant select, insert, update, delete on public.%I to authenticated',target);
    -- Restrictive policies also constrain preexisting permissive policies.
    execute format('create policy itstock_admin_only on public.%I as restrictive for all to public using ((select auth.uid()) = %L::uuid) with check ((select auth.uid()) = %L::uuid)',target,admin_id,admin_id);
    execute format('create policy itstock_admin_access on public.%I for all to authenticated using ((select auth.uid()) = %L::uuid) with check ((select auth.uid()) = %L::uuid)',target,admin_id,admin_id);
  end loop;
end;
$block$;
commit;
