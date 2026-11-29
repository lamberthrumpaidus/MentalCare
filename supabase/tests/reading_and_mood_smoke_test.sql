do $test$
declare a uuid:='c0000000-0000-4000-8000-000000000011'; b uuid:='c0000000-0000-4000-8000-000000000012'; ad uuid; article bigint; draft bigint; blocked boolean;
begin
 select user_id into strict ad from public.mentalcare_admin;
 select id into article from public.reading_articles where published order by id limit 1;
 begin
  insert into auth.users(id,email,email_confirmed_at,raw_user_meta_data,raw_app_meta_data,created_at,updated_at) values
  (a,'reading-test-a@example.invalid',now(),'{"full_name":"Synthetic A"}','{}',now(),now()),
  (b,'reading-test-b@example.invalid',now(),'{"full_name":"Synthetic B"}','{}',now(),now());
  execute 'set local role authenticated';
  perform set_config('request.jwt.claim.sub',ad::text,true);
  perform set_config('request.jwt.claims',json_build_object('sub',ad,'role','authenticated')::text,true);
  insert into public.reading_articles(title,category,body,source,source_url,published) values ('Synthetic draft','Test','Synthetic test data that must be rolled back','Test','https://example.invalid',false) returning id into draft;
  perform set_config('request.jwt.claim.sub',a::text,true);
  perform set_config('request.jwt.claims',json_build_object('sub',a,'role','authenticated')::text,true);
  if not exists(select 1 from public.reading_articles where id=article) or exists(select 1 from public.reading_articles where id=draft) then raise exception 'Article visibility failed'; end if;
  blocked:=false;
  begin
   insert into public.reading_articles(title,category,body,source,source_url,published) values ('Unauthorized test','Test','Synthetic test data that must be rolled back','Test','https://example.invalid',true);
  exception when insufficient_privilege then blocked:=true;
  end;
  if not blocked then raise exception 'User could publish article'; end if;
  insert into public.reading_activity(user_id,article_id,favorite,last_read_at) values(a,article,true,now());
  insert into public.moods(user_id,label) values(a,'Tenang');
  update public.moods set label='Lelah' where user_id=a;
  if not exists(select 1 from public.moods where user_id=a and label='Lelah') then raise exception 'Mood edit failed'; end if;
  perform set_config('request.jwt.claim.sub',b::text,true);
  perform set_config('request.jwt.claims',json_build_object('sub',b,'role','authenticated')::text,true);
  if exists(select 1 from public.reading_activity where user_id=a) or exists(select 1 from public.moods where user_id=a) then raise exception 'Cross account isolation failed'; end if;
  perform set_config('request.jwt.claim.sub',ad::text,true);
  perform set_config('request.jwt.claims',json_build_object('sub',ad,'role','authenticated')::text,true);
  if exists(select 1 from public.reading_activity where user_id=a) or exists(select 1 from public.moods where user_id=a) then raise exception 'Admin could read private activity'; end if;
  update public.reading_articles set published=true where id=draft;
  perform set_config('request.jwt.claim.sub',a::text,true);
  perform set_config('request.jwt.claims',json_build_object('sub',a,'role','authenticated')::text,true);
  if not exists(select 1 from public.reading_articles where id=draft) then raise exception 'Publication failed'; end if;
  delete from public.moods where user_id=a;
  if exists(select 1 from public.moods where user_id=a) then raise exception 'Mood deletion failed'; end if;
  execute 'reset role';
  raise exception using errcode='MC002',message='All tests passed; rollback synthetic rows';
 exception when sqlstate 'MC002' then raise notice 'All reading and mood checks passed'; end;
end;
$test$;