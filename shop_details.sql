-- Run once in Supabase > SQL Editor
alter table public.branches
  add column if not exists nuit text,
  add column if not exists address text,
  add column if not exists phone text;

-- ONLY if saving in the app says "not allowed to edit shops", run this too:
-- create policy "owner updates own branches" on public.branches for update
-- using (exists (select 1 from public.profiles p where p.user_id=auth.uid() and p.role='owner' and p.business_id=branches.business_id))
-- with check (exists (select 1 from public.profiles p where p.user_id=auth.uid() and p.role='owner' and p.business_id=branches.business_id));
