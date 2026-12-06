-- Cashlane: family sharing
-- Run this once in Supabase: SQL Editor -> New query -> paste -> Run.
-- It is safe to run again. It adds sharing on top of the existing ledgers table;
-- nothing that exists is deleted.

-- Who has been given access to whose ledger.
create table if not exists public.shares (
  owner       uuid        not null references auth.users (id) on delete cascade,
  email       text        not null check (email = lower(email)),
  owner_email text        not null,
  created_at  timestamptz not null default now(),
  primary key (owner, email)
);
alter table public.shares enable row level security;

-- The signed-in user's email, only once they have confirmed it.
-- Access is matched on this, so nobody can get in by signing up with someone else's unconfirmed address.
create or replace function public.my_email()
returns text language sql stable security definer set search_path = ''
as $$ select lower(email) from auth.users where id = auth.uid() and email_confirmed_at is not null $$;
revoke all on function public.my_email() from public, anon;
grant execute on function public.my_email() to authenticated;

-- The owner sees, adds and removes their own invitations.
drop policy if exists "shares: owner reads" on public.shares;
create policy "shares: owner reads" on public.shares for select to authenticated using (owner = auth.uid());
drop policy if exists "shares: owner invites" on public.shares;
create policy "shares: owner invites" on public.shares for insert to authenticated
  with check (owner = auth.uid() and owner_email = public.my_email());
drop policy if exists "shares: owner removes" on public.shares;
create policy "shares: owner removes" on public.shares for delete to authenticated using (owner = auth.uid());
-- An invited person sees the invitation and can leave.
drop policy if exists "shares: member reads" on public.shares;
create policy "shares: member reads" on public.shares for select to authenticated using (email = public.my_email());
drop policy if exists "shares: member leaves" on public.shares;
create policy "shares: member leaves" on public.shares for delete to authenticated using (email = public.my_email());

grant select, insert, delete on public.shares to authenticated;

-- Invited people can read and change the owner's ledger (never create or delete it).
drop policy if exists "ledgers: family reads" on public.ledgers;
create policy "ledgers: family reads" on public.ledgers for select to authenticated
  using (exists (select 1 from public.shares s where s.owner = ledgers.user_id and s.email = public.my_email()));
drop policy if exists "ledgers: family updates" on public.ledgers;
create policy "ledgers: family updates" on public.ledgers for update to authenticated
  using (exists (select 1 from public.shares s where s.owner = ledgers.user_id and s.email = public.my_email()))
  with check (exists (select 1 from public.shares s where s.owner = ledgers.user_id and s.email = public.my_email()));
