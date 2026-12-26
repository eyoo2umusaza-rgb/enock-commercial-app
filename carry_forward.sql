-- Run once in Supabase > SQL Editor.
-- Adds "balance brought forward" for supplier settlements.

create table if not exists public.supplier_carry (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses(id) on delete cascade,
  branch_id uuid,
  supplier_key text not null,
  supplier_name text not null,
  amount numeric(14,2) not null check (amount >= 0),
  paid numeric(14,2) not null default 0 check (paid >= 0),
  payments jsonb not null default '[]'::jsonb,
  invoices jsonb not null default '[]'::jsonb,
  note text,
  created_by uuid references auth.users(id),
  created_at timestamptz not null default now(),
  check (paid <= amount)
);
create index if not exists supplier_carry_biz_idx on public.supplier_carry (business_id, supplier_key);
alter table public.supplier_carry enable row level security;

create policy "carry read own business" on public.supplier_carry
  for select using (business_id = my_business_id());
create policy "carry insert staff" on public.supplier_carry
  for insert with check (business_id = my_business_id() and my_role() in ('owner','manager','accountant'));
create policy "carry update staff" on public.supplier_carry
  for update using (business_id = my_business_id() and my_role() in ('owner','manager','accountant'))
  with check (business_id = my_business_id() and my_role() in ('owner','manager','accountant'));
-- No delete policy: a settlement can never be deleted from the app.
