-- A person can only ask for access. They cannot approve themselves.
--
-- Before: the insert rule on public.user_approvals checked only that the row
-- belonged to the person adding it, so a request could be saved already
-- "approved", or under somebody else's email address.
--
-- The table is shared by SlateRun and TradeLab. Both already send
-- status 'pending' and the account's own email, so neither app needs a change.
-- Safe to run more than once.

begin;

drop policy if exists users_insert_own on public.user_approvals;

create policy users_insert_own on public.user_approvals
  for insert to authenticated
  with check (
    (select auth.uid()) = user_id
    and status = 'pending'
    and reviewed_at is null
    and lower(email) = lower((select auth.jwt()) ->> 'email')
  );

commit;
