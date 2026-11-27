alter table public.poems
  drop constraint if exists poems_body_check;

alter table public.poems
  add constraint poems_body_check
  check (char_length(body) between 1 and 300000);
