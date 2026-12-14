-- Supabase > SQL Editor. Replace the email, then run. Read-only.
select u.email, p.user_id is not null as has_profile, p.business_id, p.role, p.active,
       b.id is not null as business_exists
from auth.users u
left join public.profiles p on p.user_id = u.id
left join public.businesses b on b.id = p.business_id
where u.email = 'PUT_THE_LOGIN_EMAIL_HERE';

-- Policies on the tables used at sign-in
select tablename, policyname, cmd, qual from pg_policies
where schemaname='public' and tablename in ('businesses','profiles','branches');
