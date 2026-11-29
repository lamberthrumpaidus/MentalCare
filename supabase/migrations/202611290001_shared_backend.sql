-- MentalCare shared backend: initial migration for a NEW Supabase project.
-- Review and test before deployment. Do not import existing sensitive local data automatically.
begin;

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text not null,
  full_name text not null check (char_length(btrim(full_name)) between 3 and 80),
  created_at timestamptz not null default now()
);
-- Only a trusted database operator can provision this singleton after creating the
-- administrator in Supabase Auth. Never allow a client to assign its own role.
create table public.mentalcare_admin (
  singleton boolean primary key default true check (singleton),
  user_id uuid unique not null references auth.users(id) on delete restrict
);
alter table public.mentalcare_admin enable row level security;
revoke all on public.mentalcare_admin from anon, authenticated;
create function public.mc_is_admin() returns boolean
language sql stable security definer set search_path = '' as $$
  select exists(select 1 from public.mentalcare_admin where user_id = (select auth.uid()));
$$;
revoke all on function public.mc_is_admin() from public;
grant execute on function public.mc_is_admin() to authenticated;
create function public.mc_create_profile() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  insert into public.profiles(id,email,full_name)
  values(new.id,coalesce(new.email,''),case when char_length(btrim(coalesce(new.raw_user_meta_data->>'full_name',''))) between 3 and 80
    then btrim(new.raw_user_meta_data->>'full_name') else 'Pengguna MentalCare' end);
  return new;
end;
$$;
create trigger mc_create_profile after insert on auth.users
for each row execute function public.mc_create_profile();

create table public.moods (
 id bigint generated always as identity primary key, user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 label text not null check (label in ('Senang','Biasa saja','Sedih','Cemas')), created_at timestamptz not null default now()
);
create table public.journals (
 id bigint generated always as identity primary key, user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 title text not null check(char_length(btrim(title)) between 1 and 200),
 body text not null check(char_length(btrim(body)) between 1 and 20000), created_at timestamptz not null default now()
);
create table public.counselors (
 id bigint generated always as identity primary key, name text not null, specialty text not null, bio text not null, price integer not null check(price>=0), active boolean not null default true
);
create table public.seminars (
 id bigint generated always as identity primary key, title text not null, summary text not null, schedule text not null, price integer not null check(price>=0), active boolean not null default true
);
create table public.bookings (
 id bigint generated always as identity primary key, user_id uuid not null references auth.users(id) on delete restrict,
 counselor_id bigint not null references public.counselors(id), counselor_name text not null,
 schedule text not null, amount integer not null check(amount>=0),
 payment_method text not null check(payment_method in ('Transfer Bank','QRIS')),
 status text not null default 'Belum dibayar' check(status in ('Belum dibayar','Menunggu verifikasi','Disetujui','Ditolak')),
 proof_path text, created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create unique index mc_active_slot on public.bookings(counselor_id,schedule)
 where status in ('Menunggu verifikasi','Disetujui');
create table public.seminar_signups (
 id bigint generated always as identity primary key, user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 seminar_id bigint not null references public.seminars(id), created_at timestamptz not null default now(), unique(user_id,seminar_id)
);
create table public.stories (
 id bigint generated always as identity primary key, user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 body text not null check(char_length(btrim(body)) between 5 and 700), created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;
alter table public.moods enable row level security;
alter table public.journals enable row level security;
alter table public.counselors enable row level security;
alter table public.seminars enable row level security;
alter table public.bookings enable row level security;
alter table public.seminar_signups enable row level security;
alter table public.stories enable row level security;

revoke all on public.profiles,public.moods,public.journals,public.counselors,public.seminars,public.bookings,public.seminar_signups,public.stories from anon, authenticated;
grant select on public.profiles to authenticated;
grant update(full_name) on public.profiles to authenticated;
grant select,insert,delete on public.moods to authenticated;
grant select,insert,delete on public.journals to authenticated;
grant update(title,body) on public.journals to authenticated;
grant select,insert,update on public.counselors,public.seminars to authenticated;
grant select on public.bookings to authenticated;
grant select,insert on public.seminar_signups to authenticated;
grant insert,delete on public.stories to authenticated;
grant usage,select on all sequences in schema public to authenticated;

create policy mc_profiles_read on public.profiles for select to authenticated using(id=(select auth.uid()) or (select public.mc_is_admin()));
create policy mc_profiles_update on public.profiles for update to authenticated using(id=(select auth.uid())) with check(id=(select auth.uid()));
-- Admin has no privileged access to private mood or journal content.
create policy mc_moods_own on public.moods for all to authenticated using(user_id=(select auth.uid()) and not (select public.mc_is_admin())) with check(user_id=(select auth.uid()) and not (select public.mc_is_admin()));
create policy mc_journals_own on public.journals for all to authenticated using(user_id=(select auth.uid()) and not (select public.mc_is_admin())) with check(user_id=(select auth.uid()) and not (select public.mc_is_admin()));
create policy mc_counselors_read on public.counselors for select to authenticated using(active or (select public.mc_is_admin()));
create policy mc_counselors_manage on public.counselors for all to authenticated using((select public.mc_is_admin())) with check((select public.mc_is_admin()));
create policy mc_seminars_read on public.seminars for select to authenticated using(active or (select public.mc_is_admin()));
create policy mc_seminars_manage on public.seminars for all to authenticated using((select public.mc_is_admin())) with check((select public.mc_is_admin()));
create policy mc_bookings_read on public.bookings for select to authenticated using(user_id=(select auth.uid()) or (select public.mc_is_admin()));
create policy mc_signups_read on public.seminar_signups for select to authenticated using(user_id=(select auth.uid()) or (select public.mc_is_admin()));
create policy mc_signups_insert on public.seminar_signups for insert to authenticated with check(user_id=(select auth.uid()) and not (select public.mc_is_admin()) and exists(select 1 from public.seminars s where s.id=seminar_id and s.active));
create policy mc_stories_read on public.stories for select to authenticated using(user_id=(select auth.uid()) or (select public.mc_is_admin()));
create policy mc_stories_insert on public.stories for insert to authenticated with check(user_id=(select auth.uid()) and not (select public.mc_is_admin()));
create policy mc_stories_delete on public.stories for delete to authenticated using(user_id=(select auth.uid()) or (select public.mc_is_admin()));

-- Private bucket. Object names are <user_uuid>/<booking_id>/<random_filename>.
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values('mentalcare-proofs','mentalcare-proofs',false,5242880,array['image/jpeg','image/png','image/webp']);
create policy mc_proof_insert on storage.objects for insert to authenticated
with check(bucket_id='mentalcare-proofs' and (storage.foldername(name))[1]=(select auth.uid())::text
 and exists(select 1 from public.bookings b where b.user_id=(select auth.uid())
 and b.id::text=(storage.foldername(name))[2] and b.status in ('Belum dibayar','Ditolak')));
create policy mc_proof_read on storage.objects for select to authenticated
using(bucket_id='mentalcare-proofs' and ((storage.foldername(name))[1]=(select auth.uid())::text
 or ((select public.mc_is_admin()) and exists(select 1 from public.bookings b where b.proof_path=name))));

create function public.mc_create_booking(p_counselor_id bigint,p_schedule text,p_method text)
returns bigint language plpgsql security definer set search_path='' as $$
declare c public.counselors%rowtype; booking_id bigint;
begin
 if auth.uid() is null or public.mc_is_admin() then raise exception 'Unauthorized'; end if;
 if p_schedule is null or char_length(btrim(p_schedule)) not between 1 and 100 then raise exception 'Invalid schedule'; end if;
 select * into c from public.counselors where id=p_counselor_id and active;
 if not found then raise exception 'Counselor unavailable'; end if;
 insert into public.bookings(user_id,counselor_id,counselor_name,schedule,amount,payment_method)
 values(auth.uid(),c.id,c.name,btrim(p_schedule),c.price,p_method) returning id into booking_id;
 return booking_id;
end; $$;
create function public.mc_submit_proof(p_booking_id bigint,p_path text)
returns void language plpgsql security definer set search_path='' as $$
begin
 if auth.uid() is null or public.mc_is_admin() then raise exception 'Unauthorized'; end if;
 if p_path is null or split_part(p_path,'/',1)<>auth.uid()::text or split_part(p_path,'/',2)<>p_booking_id::text
 or not exists(select 1 from storage.objects o where o.bucket_id='mentalcare-proofs' and o.name=p_path)
 then raise exception 'Invalid proof'; end if;
 update public.bookings set proof_path=p_path,status='Menunggu verifikasi',updated_at=now()
 where id=p_booking_id and user_id=auth.uid() and status in ('Belum dibayar','Ditolak');
 if not found then raise exception 'Booking cannot be updated'; end if;
end; $$;
create function public.mc_review_booking(p_booking_id bigint,p_status text)
returns void language plpgsql security definer set search_path='' as $$
begin
 if not public.mc_is_admin() then raise exception 'Unauthorized'; end if;
 if p_status is null or p_status not in ('Disetujui','Ditolak') then raise exception 'Invalid status'; end if;
 update public.bookings set status=p_status,updated_at=now()
 where id=p_booking_id and status='Menunggu verifikasi' and proof_path is not null;
 if not found then raise exception 'No pending transaction'; end if;
end; $$;
revoke all on function public.mc_create_booking(bigint,text,text),public.mc_submit_proof(bigint,text),public.mc_review_booking(bigint,text) from public;
grant execute on function public.mc_create_booking(bigint,text,text),public.mc_submit_proof(bigint,text),public.mc_review_booking(bigint,text) to authenticated;

create function public.mc_stories_feed() returns table(id bigint,body text,created_at timestamptz)
language sql stable security definer set search_path='' as $$
  select s.id,s.body,s.created_at from public.stories s
  where auth.uid() is not null order by s.id desc limit 100
$$;
revoke all on function public.mc_stories_feed() from public,anon;
grant execute on function public.mc_stories_feed() to authenticated;
create function public.mc_sync_profile_email() returns trigger
language plpgsql security definer set search_path='' as $$
begin
  update public.profiles set email=coalesce(new.email,'') where id=new.id;
  return new;
end;
$$;
create trigger mc_sync_profile_email after update of email on auth.users
for each row when (old.email is distinct from new.email) execute function public.mc_sync_profile_email();
revoke all on function public.mc_create_profile(),public.mc_sync_profile_email() from public,anon,authenticated;
insert into public.counselors(name,specialty,bio,price) values
('Konselor Maya','Manajemen stres dan kecemasan','Profil demonstrasi pendampingan mahasiswa.',150000),
('Konselor Raka','Relasi dan komunikasi','Profil demonstrasi komunikasi sehat.',150000),
('Konselor Nisa','Dukungan emosional','Profil demonstrasi pengelolaan perasaan.',150000);
insert into public.seminars(title,summary,schedule,price) values
('Mengelola Stres Sehari-hari','Strategi sederhana untuk tekanan akademik.','Sabtu, 10.00',50000),
('Komunikasi dan Hubungan Sehat','Membangun relasi yang saling menghargai.','Minggu, 13.00',50000),
('Mengenal Emosi Diri','Belajar mengenali suasana hati.','Jumat, 16.00',50000);
commit;
