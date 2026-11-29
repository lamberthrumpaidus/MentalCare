begin;
create schema if not exists mc_private;
revoke all on schema mc_private from public,anon,authenticated;
grant usage on schema mc_private to authenticated;
create function mc_private.verified_email() returns boolean language sql stable security definer set search_path='' as $$
 select exists(select 1 from auth.users u where u.id=auth.uid() and u.email_confirmed_at is not null and u.email is not null and not coalesce(u.is_anonymous,false));
$$;
revoke all on function mc_private.verified_email() from public,anon;
grant execute on function mc_private.verified_email() to authenticated;
create policy mc_require_verified on public.profiles as restrictive for all to authenticated using((select mc_private.verified_email())) with check((select mc_private.verified_email()));
create policy mc_require_verified on public.moods as restrictive for all to authenticated using((select mc_private.verified_email())) with check((select mc_private.verified_email()));
create policy mc_require_verified on public.journals as restrictive for all to authenticated using((select mc_private.verified_email())) with check((select mc_private.verified_email()));
create policy mc_require_verified on public.counselors as restrictive for all to authenticated using((select mc_private.verified_email())) with check((select mc_private.verified_email()));
create policy mc_require_verified on public.seminars as restrictive for all to authenticated using((select mc_private.verified_email())) with check((select mc_private.verified_email()));
create policy mc_require_verified on public.bookings as restrictive for all to authenticated using((select mc_private.verified_email())) with check((select mc_private.verified_email()));
create policy mc_require_verified on public.seminar_signups as restrictive for all to authenticated using((select mc_private.verified_email())) with check((select mc_private.verified_email()));
create policy mc_require_verified on public.stories as restrictive for all to authenticated using((select mc_private.verified_email())) with check((select mc_private.verified_email()));
create policy mc_proof_verified on storage.objects as restrictive for all to authenticated using(bucket_id<>'mentalcare-proofs' or (select mc_private.verified_email())) with check(bucket_id<>'mentalcare-proofs' or (select mc_private.verified_email()));
create or replace function public.mc_is_admin() returns boolean language sql stable security definer set search_path='' as $$
 select mc_private.verified_email() and exists(select 1 from public.mentalcare_admin a join auth.users u on u.id=a.user_id where a.user_id=auth.uid() and lower(u.email)='admin@mentalcare.id');
$$;
create or replace function public.mc_stories_feed() returns table(id bigint,body text,created_at timestamptz)
language sql stable security definer set search_path='' as $$
 select s.id,s.body,s.created_at from public.stories s where mc_private.verified_email() order by s.id desc limit 100
$$;
alter table public.seminar_signups add column seminar_title text not null default '';
revoke insert on public.seminar_signups from authenticated;
create function public.mc_register_seminar(p_seminar_id bigint) returns boolean language plpgsql security definer set search_path='' as $$
declare s public.seminars%rowtype; inserted bigint;
begin
 if not mc_private.verified_email() or public.mc_is_admin() then raise exception 'Unauthorized'; end if;
 select * into s from public.seminars where id=p_seminar_id and active;
 if not found then raise exception 'Seminar unavailable'; end if;
 insert into public.seminar_signups(user_id,seminar_id,seminar_title) values(auth.uid(),s.id,s.title)
 on conflict(user_id,seminar_id) do nothing returning id into inserted;
 return inserted is not null;
end; $$;
revoke all on function public.mc_register_seminar(bigint) from public,anon;
grant execute on function public.mc_register_seminar(bigint) to authenticated;
create or replace function public.mc_create_booking(p_counselor_id bigint,p_schedule text,p_method text)
returns bigint language plpgsql security definer set search_path='' as $$
declare c public.counselors%rowtype; booking_id bigint;
begin
 if not mc_private.verified_email() or public.mc_is_admin() then raise exception 'Unauthorized'; end if;
 if p_schedule is null or char_length(btrim(p_schedule)) not between 1 and 100 then raise exception 'Invalid schedule'; end if;
 select * into c from public.counselors where id=p_counselor_id and active;
 if not found then raise exception 'Counselor unavailable'; end if;
 insert into public.bookings(user_id,counselor_id,counselor_name,schedule,amount,payment_method)
 values(auth.uid(),c.id,c.name,btrim(p_schedule),c.price,p_method) returning id into booking_id;
 return booking_id;
end; $$;
create or replace function public.mc_submit_proof(p_booking_id bigint,p_path text)
returns void language plpgsql security definer set search_path='' as $$
begin
 if not mc_private.verified_email() or public.mc_is_admin() then raise exception 'Unauthorized'; end if;
 if p_path is null or split_part(p_path,'/',1)<>auth.uid()::text or split_part(p_path,'/',2)<>p_booking_id::text
 or not exists(select 1 from storage.objects o where o.bucket_id='mentalcare-proofs' and o.name=p_path)
 then raise exception 'Invalid proof'; end if;
 update public.bookings set proof_path=p_path,status='Menunggu verifikasi',updated_at=now()
 where id=p_booking_id and user_id=auth.uid() and status in ('Belum dibayar','Ditolak');
 if not found then raise exception 'Booking cannot be updated'; end if;
end; $$;
create or replace function public.mc_review_booking(p_booking_id bigint,p_status text)
returns void language plpgsql security definer set search_path='' as $$
begin
 if not mc_private.verified_email() or not public.mc_is_admin() then raise exception 'Unauthorized'; end if;
 if p_status is null or p_status not in ('Disetujui','Ditolak') then raise exception 'Invalid status'; end if;
 update public.bookings set status=p_status,updated_at=now()
 where id=p_booking_id and status='Menunggu verifikasi' and proof_path is not null;
 if not found then raise exception 'No pending transaction'; end if;
end; $$;
commit;