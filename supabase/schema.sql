create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  pen_name text not null default 'New poet' check (char_length(pen_name) between 1 and 80),
  public_link text,
  created_at timestamptz not null default now()
);

create table public.poems (
  id uuid primary key default gen_random_uuid(),
  author_id uuid not null references public.profiles (id) on delete cascade,
  title text not null default '' check (char_length(title) <= 160),
  body text not null check (char_length(body) between 1 and 300000),
  status text not null default 'draft' check (status in ('draft', 'submitted')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.votes (
  reader_id uuid not null references public.profiles (id) on delete cascade,
  poem_id uuid not null references public.poems (id) on delete cascade,
  reaction text not null check (reaction in ('like', 'neutral', 'dislike')),
  created_at timestamptz not null default now(),
  primary key (reader_id, poem_id)
);

create table public.bookmarks (
  reader_id uuid not null references public.profiles (id) on delete cascade,
  poem_id uuid not null references public.poems (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (reader_id, poem_id)
);

alter table public.profiles enable row level security;
alter table public.poems enable row level security;
alter table public.votes enable row level security;
alter table public.bookmarks enable row level security;

create policy "Profiles are public"
  on public.profiles for select
  using (true);

create policy "Users create their profile"
  on public.profiles for insert to authenticated
  with check ((select auth.uid()) = id);

create policy "Users update their profile"
  on public.profiles for update to authenticated
  using ((select auth.uid()) = id)
  with check ((select auth.uid()) = id);

create policy "Readers see submitted poems and their own poems"
  on public.poems for select
  using (status = 'submitted' or (select auth.uid()) = author_id);

create policy "Authors create their own poems"
  on public.poems for insert to authenticated
  with check ((select auth.uid()) = author_id);

create policy "Authors update their own poems"
  on public.poems for update to authenticated
  using ((select auth.uid()) = author_id)
  with check ((select auth.uid()) = author_id);

create policy "Authors delete their own poems"
  on public.poems for delete to authenticated
  using ((select auth.uid()) = author_id);

create policy "Readers see only their own votes"
  on public.votes for select to authenticated
  using ((select auth.uid()) = reader_id);

create policy "Readers vote once on submitted poems"
  on public.votes for insert to authenticated
  with check (
    (select auth.uid()) = reader_id
    and exists (
      select 1 from public.poems
      where poems.id = poem_id and poems.status = 'submitted'
    )
  );

create policy "Readers change only their own votes"
  on public.votes for update to authenticated
  using ((select auth.uid()) = reader_id)
  with check ((select auth.uid()) = reader_id);

create policy "Readers see only their own bookmarks"
  on public.bookmarks for select to authenticated
  using ((select auth.uid()) = reader_id);

create policy "Readers bookmark submitted poems"
  on public.bookmarks for insert to authenticated
  with check (
    (select auth.uid()) = reader_id
    and exists (
      select 1 from public.poems
      where poems.id = poem_id and poems.status = 'submitted'
    )
  );

create policy "Readers remove only their own bookmarks"
  on public.bookmarks for delete to authenticated
  using ((select auth.uid()) = reader_id);

create function public.reaction_totals(p_poem_id uuid)
returns table (likes bigint, neutral bigint, dislikes bigint)
language sql
stable
security definer
set search_path = ''
as $$
  select
    count(*) filter (where v.reaction = 'like'),
    count(*) filter (where v.reaction = 'neutral'),
    count(*) filter (where v.reaction = 'dislike')
  from public.votes v
  join public.poems p on p.id = v.poem_id
  where v.poem_id = p_poem_id
    and p.author_id = (select auth.uid())
    and p.status = 'submitted';
$$;

revoke all on function public.reaction_totals(uuid) from public;
grant execute on function public.reaction_totals(uuid) to authenticated;

create function public.create_profile_for_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id) values (new.id);
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.create_profile_for_new_user();

insert into public.profiles (id)
  select id from auth.users
  on conflict (id) do nothing;

grant select on public.profiles, public.poems to anon, authenticated;
grant insert, update, delete on public.poems to authenticated;
grant insert, update on public.profiles to authenticated;
grant select, insert, update on public.votes to authenticated;
grant select, insert, delete on public.bookmarks to authenticated;
