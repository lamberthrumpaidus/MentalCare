begin;
grant update(label) on public.moods to authenticated;
grant delete on public.moods to authenticated;
commit;