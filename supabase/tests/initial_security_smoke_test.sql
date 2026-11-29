-- Transactional smoke test; all synthetic users and data are rolled back.
do $test$
declare
 a uuid := 'c0000000-0000-4000-8000-000000000001';
 b uuid := 'c0000000-0000-4000-8000-000000000002';
 ad uuid := 'c0000000-0000-4000-8000-000000000003';
 uv uuid := 'c0000000-0000-4000-8000-000000000004';
 bid bigint; cid bigint; sid bigint; rejected boolean;
begin
 if exists(select 1 from public.mentalcare_admin) then raise exception 'Run only on the initial empty-admin test setup'; end if;
 select id into cid from public.counselors where active limit 1;
 select id into sid from public.seminars where active limit 1;
 begin
  insert into auth.users(id,email,email_confirmed_at,raw_user_meta_data,raw_app_meta_data,created_at,updated_at)
  values (a,'test-a@example.invalid',now(),'{"full_name":"Synthetic A"}','{}',now(),now()),
   (b,'test-b@example.invalid',now(),'{"full_name":"Synthetic B"}','{}',now(),now()),
   (ad,'admin@mentalcare.id',now(),'{"full_name":"Synthetic Admin"}','{}',now(),now()),
   (uv,'test-unverified@example.invalid',null,'{"full_name":"Synthetic Pending"}','{}',now(),now());
  insert into public.mentalcare_admin(user_id) values(ad);
  execute 'set local role authenticated';
  perform set_config('request.jwt.claim.sub',a::text,true);
  perform set_config('request.jwt.claims',json_build_object('sub',a,'role','authenticated')::text,true);
  if public.mc_is_admin() then raise exception 'User unexpectedly has admin privileges'; end if;
  insert into public.journals(user_id,title,body) values(a,'Synthetic test','Temporary test only');
  insert into public.moods(user_id,label) values(a,'Senang');
  insert into public.stories(user_id,body) values(a,'Synthetic anonymous feed test');
  bid:=public.mc_create_booking(cid,'Synthetic test slot','QRIS');
  if not public.mc_register_seminar(sid) or public.mc_register_seminar(sid) then raise exception 'Seminar duplicate handling failed'; end if;
  rejected:=false;
  begin
    perform public.mc_review_booking(bid,'Disetujui');
  exception when others then rejected:=true;
  end;
  if not rejected then raise exception 'User could approve booking'; end if;
  perform set_config('request.jwt.claim.sub',b::text,true);
  perform set_config('request.jwt.claims',json_build_object('sub',b,'role','authenticated')::text,true);
  if exists(select 1 from public.journals where user_id=a) or exists(select 1 from public.moods where user_id=a) or exists(select 1 from public.bookings where id=bid) then raise exception 'Cross-account isolation failed'; end if;
  if not exists(select 1 from public.mc_stories_feed() where body='Synthetic anonymous feed test') then raise exception 'Anonymous story feed failed'; end if;
  perform set_config('request.jwt.claim.sub',ad::text,true);
  perform set_config('request.jwt.claims',json_build_object('sub',ad,'role','authenticated')::text,true);
  if not public.mc_is_admin() then raise exception 'Admin identity failed'; end if;
  if exists(select 1 from public.journals where user_id=a) or exists(select 1 from public.moods where user_id=a) then raise exception 'Admin can see private journal or mood'; end if;
  if not exists(select 1 from public.bookings where id=bid) then raise exception 'Admin cannot read booking'; end if;
  rejected:=false;
  begin
    perform public.mc_review_booking(bid,'Disetujui');
  exception when others then rejected:=true;
  end;
  if not rejected then raise exception 'Admin approved booking without receipt'; end if;
  perform set_config('request.jwt.claim.sub',uv::text,true);
  perform set_config('request.jwt.claims',json_build_object('sub',uv,'role','authenticated')::text,true);
  if exists(select 1 from public.counselors) or exists(select 1 from public.mc_stories_feed()) then raise exception 'Unverified account can access data'; end if;
  rejected:=false;
  begin
    perform public.mc_create_booking(cid,'Synthetic test slot','QRIS');
  exception when others then rejected:=true;
  end;
  if not rejected then raise exception 'Unverified account can create booking'; end if;
  execute 'reset role';
  raise exception using errcode='MC001', message='All smoke tests passed; rollback synthetic rows';
 exception when sqlstate 'MC001' then
  raise notice 'MentalCare transactional smoke test passed.';
 end;
end;
$test$;