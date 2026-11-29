begin;
create or replace function mc_private.verified_email() returns boolean language sql stable security definer set search_path='' as $$
 select exists(select 1 from auth.users u where u.id=auth.uid() and u.email_confirmed_at is not null
 and u.email is not null and not coalesce(u.is_anonymous,false)
 and (lower(u.email) not in ('admin@mentalcare.id','admin@mentalcare.co.id')
 or (lower(u.email)='admin@mentalcare.co.id' and exists(select 1 from public.mentalcare_admin a where a.user_id=u.id))));
$$;
create or replace function mc_private.mc_is_admin() returns boolean language sql stable security definer set search_path='' as $$
 select mc_private.verified_email() and exists(select 1 from public.mentalcare_admin a join auth.users u on u.id=a.user_id where a.user_id=auth.uid() and lower(u.email)='admin@mentalcare.co.id');
$$;
-- Provision the existing confirmed account separately using trusted database administration.
commit;