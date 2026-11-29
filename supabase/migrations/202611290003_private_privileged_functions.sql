begin;
create policy mc_admin_no_client_access on public.mentalcare_admin as restrictive for all to authenticated using(false) with check(false);
create or replace function mc_private.verified_email() returns boolean language sql stable security definer set search_path='' as $$
 select exists(select 1 from auth.users u where u.id=auth.uid() and u.email_confirmed_at is not null
 and u.email is not null and not coalesce(u.is_anonymous,false)
 and (lower(u.email) not in ('admin@mentalcare.id','admin@mentalcare.co.id')
 or (lower(u.email)='admin@mentalcare.id' and exists(select 1 from public.mentalcare_admin a where a.user_id=u.id))));
$$;
alter function public.mc_is_admin() set schema mc_private;
revoke all on function mc_private.mc_is_admin() from public,anon;
grant execute on function mc_private.mc_is_admin() to authenticated;
create function public.mc_is_admin() returns boolean
language sql stable security invoker set search_path='' as $$
 select mc_private.mc_is_admin();
$$;
revoke all on function public.mc_is_admin() from public,anon;
grant execute on function public.mc_is_admin() to authenticated;
alter function public.mc_create_booking(bigint,text,text) set schema mc_private;
revoke all on function mc_private.mc_create_booking(bigint,text,text) from public,anon;
grant execute on function mc_private.mc_create_booking(bigint,text,text) to authenticated;
create function public.mc_create_booking(p_counselor_id bigint,p_schedule text,p_method text) returns bigint
language sql security invoker set search_path='' as $$
 select mc_private.mc_create_booking(p_counselor_id,p_schedule,p_method);
$$;
revoke all on function public.mc_create_booking(bigint,text,text) from public,anon;
grant execute on function public.mc_create_booking(bigint,text,text) to authenticated;
alter function public.mc_submit_proof(bigint,text) set schema mc_private;
revoke all on function mc_private.mc_submit_proof(bigint,text) from public,anon;
grant execute on function mc_private.mc_submit_proof(bigint,text) to authenticated;
create function public.mc_submit_proof(p_booking_id bigint,p_path text) returns void
language sql security invoker set search_path='' as $$
 select mc_private.mc_submit_proof(p_booking_id,p_path);
$$;
revoke all on function public.mc_submit_proof(bigint,text) from public,anon;
grant execute on function public.mc_submit_proof(bigint,text) to authenticated;
alter function public.mc_review_booking(bigint,text) set schema mc_private;
revoke all on function mc_private.mc_review_booking(bigint,text) from public,anon;
grant execute on function mc_private.mc_review_booking(bigint,text) to authenticated;
create function public.mc_review_booking(p_booking_id bigint,p_status text) returns void
language sql security invoker set search_path='' as $$
 select mc_private.mc_review_booking(p_booking_id,p_status);
$$;
revoke all on function public.mc_review_booking(bigint,text) from public,anon;
grant execute on function public.mc_review_booking(bigint,text) to authenticated;
alter function public.mc_register_seminar(bigint) set schema mc_private;
revoke all on function mc_private.mc_register_seminar(bigint) from public,anon;
grant execute on function mc_private.mc_register_seminar(bigint) to authenticated;
create function public.mc_register_seminar(p_seminar_id bigint) returns boolean
language sql security invoker set search_path='' as $$
 select mc_private.mc_register_seminar(p_seminar_id);
$$;
revoke all on function public.mc_register_seminar(bigint) from public,anon;
grant execute on function public.mc_register_seminar(bigint) to authenticated;
alter function public.mc_stories_feed() set schema mc_private;
revoke all on function mc_private.mc_stories_feed() from public,anon;
grant execute on function mc_private.mc_stories_feed() to authenticated;
create function public.mc_stories_feed() returns table(id bigint,body text,created_at timestamptz)
language sql stable security invoker set search_path='' as $$
 select * from mc_private.mc_stories_feed();
$$;
revoke all on function public.mc_stories_feed() from public,anon;
grant execute on function public.mc_stories_feed() to authenticated;
commit;