-- Run once in Supabase > SQL Editor. Adds year-end closing.

create table if not exists public.fiscal_years (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses(id) on delete cascade,
  year int not null,
  closed_at timestamptz not null default now(),
  closed_by uuid references auth.users(id),
  snapshot jsonb not null default '{}'::jsonb,
  unique (business_id, year)
);
alter table public.fiscal_years enable row level security;

create policy "fy read own business" on public.fiscal_years
  for select using (business_id = my_business_id());
-- Only the owner can close a year. There is no update or delete policy,
-- so a closed year cannot be changed from the app.
create policy "fy owner closes year" on public.fiscal_years
  for insert with check (business_id = my_business_id() and my_role() = 'owner');

-- Database-level lock: records of a closed year cannot be deleted.
create or replace function public.block_closed_year() returns trigger
language plpgsql as $$
begin
  if exists (select 1 from public.fiscal_years f
             where f.business_id = old.business_id
               and f.year = extract(year from (old.created_at at time zone 'Africa/Maputo'))::int) then
    raise exception 'This record belongs to a closed financial year and cannot be deleted.';
  end if;
  return old;
end $$;

drop trigger if exists sales_closed_year on public.sales;
create trigger sales_closed_year before delete on public.sales
  for each row execute function public.block_closed_year();
drop trigger if exists purchases_closed_year on public.purchases;
create trigger purchases_closed_year before delete on public.purchases
  for each row execute function public.block_closed_year();
drop trigger if exists expenses_closed_year on public.expenses;
create trigger expenses_closed_year before delete on public.expenses
  for each row execute function public.block_closed_year();

-- To REOPEN a year (administrator only, use with care):
-- delete from public.fiscal_years where year = 2026;
