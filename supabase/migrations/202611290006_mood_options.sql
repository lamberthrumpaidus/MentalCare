begin;
alter table public.moods drop constraint moods_label_check;
alter table public.moods add constraint moods_label_check check(label in ('Senang','Biasa saja','Sedih','Cemas','Tenang','Marah','Lelah'));
commit;