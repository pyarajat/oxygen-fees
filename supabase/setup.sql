-- Oxygen Cricket Academy fees: database setup for a new Supabase project.
-- Paste into the project's SQL Editor and run once.
-- Then add the first admin (replace the email):
--   insert into public.fees_members (email, role) values ('admin@example.com', 'admin');

create table public.fees_members (
  email text primary key check (email = lower(email)),
  role text not null check (role in ('admin','viewer')),
  added_at timestamptz not null default now()
);

create table public.fees_students (
  id text primary key,
  name text not null,
  batch text not null default '',
  phone text not null default '',
  fee numeric(10,2) not null default 0 check (fee >= 0),
  start_month text not null check (start_month ~ '^\d{4}-\d{2}$'),
  end_month text check (end_month ~ '^\d{4}-\d{2}$'),
  sample boolean not null default false,
  created_at timestamptz not null default now()
);

create table public.fees_payments (
  id text primary key,
  student_id text not null references public.fees_students(id) on delete cascade,
  month text not null check (month ~ '^\d{4}-\d{2}$'),
  amount numeric(10,2) not null check (amount > 0),
  fee numeric(10,2) not null default 0,
  mode text not null check (mode in ('Cash','Online')),
  paid_on date not null,
  note text not null default '',
  sample boolean not null default false,
  created_at timestamptz not null default now()
);
create index fees_payments_month_idx on public.fees_payments (month);
create index fees_payments_student_idx on public.fees_payments (student_id);

create table public.fees_ledger (
  id text primary key,
  type text not null check (type in ('in','out')),
  student_id text references public.fees_students(id) on delete set null,
  cat text not null,
  amount numeric(10,2) not null check (amount > 0),
  mode text not null check (mode in ('Cash','Online')),
  entry_date date not null,
  month text not null check (month ~ '^\d{4}-\d{2}$'),
  note text not null default '',
  sample boolean not null default false,
  created_at timestamptz not null default now()
);
create index fees_ledger_month_idx on public.fees_ledger (month);
create index fees_ledger_student_idx on public.fees_ledger (student_id);

-- Role of the signed-in user, only for a confirmed email.
create or replace function public.fees_role() returns text
language sql stable security definer set search_path = '' as $$
  select m.role from public.fees_members m
  join auth.users u on lower(u.email) = m.email
  where u.id = auth.uid() and u.email_confirmed_at is not null
$$;
create or replace function public.fees_is_member() returns boolean
language sql stable security definer set search_path = '' as $$ select public.fees_role() is not null $$;
create or replace function public.fees_is_admin() returns boolean
language sql stable security definer set search_path = '' as $$ select public.fees_role() = 'admin' $$;
revoke execute on function public.fees_role(), public.fees_is_member(), public.fees_is_admin() from public, anon;
grant execute on function public.fees_role(), public.fees_is_member(), public.fees_is_admin() to authenticated;

alter table public.fees_members enable row level security;
alter table public.fees_students enable row level security;
alter table public.fees_payments enable row level security;
alter table public.fees_ledger enable row level security;

create policy fees_members_read on public.fees_members for select to authenticated using ((select public.fees_is_member()));
create policy fees_members_insert on public.fees_members for insert to authenticated with check ((select public.fees_is_admin()));
create policy fees_members_update on public.fees_members for update to authenticated using ((select public.fees_is_admin())) with check ((select public.fees_is_admin()));
create policy fees_members_delete on public.fees_members for delete to authenticated using ((select public.fees_is_admin()) and email <> lower(coalesce(auth.jwt()->>'email','')));

create policy fees_students_read on public.fees_students for select to authenticated using ((select public.fees_is_member()));
create policy fees_students_insert on public.fees_students for insert to authenticated with check ((select public.fees_is_admin()));
create policy fees_students_update on public.fees_students for update to authenticated using ((select public.fees_is_admin())) with check ((select public.fees_is_admin()));
create policy fees_students_delete on public.fees_students for delete to authenticated using ((select public.fees_is_admin()));

create policy fees_payments_read on public.fees_payments for select to authenticated using ((select public.fees_is_member()));
create policy fees_payments_insert on public.fees_payments for insert to authenticated with check ((select public.fees_is_admin()));
create policy fees_payments_update on public.fees_payments for update to authenticated using ((select public.fees_is_admin())) with check ((select public.fees_is_admin()));
create policy fees_payments_delete on public.fees_payments for delete to authenticated using ((select public.fees_is_admin()));

create policy fees_ledger_read on public.fees_ledger for select to authenticated using ((select public.fees_is_member()));
create policy fees_ledger_insert on public.fees_ledger for insert to authenticated with check ((select public.fees_is_admin()));
create policy fees_ledger_update on public.fees_ledger for update to authenticated using ((select public.fees_is_admin())) with check ((select public.fees_is_admin()));
create policy fees_ledger_delete on public.fees_ledger for delete to authenticated using ((select public.fees_is_admin()));

revoke all on public.fees_members, public.fees_students, public.fees_payments, public.fees_ledger from anon;

-- Signed-in users reach the tables only through the row level security policies above.
grant select, insert, update, delete on public.fees_members, public.fees_students, public.fees_payments, public.fees_ledger to authenticated;

alter publication supabase_realtime add table public.fees_students, public.fees_payments, public.fees_ledger, public.fees_members;
