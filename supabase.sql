-- Cole tudo no Supabase: SQL Editor > New query > Run
create or replace function public.dono() returns boolean language sql stable as
$$ select coalesce(auth.jwt()->>'email','') = 'botgg7742@gmail.com' $$;

create table public.mods (
  id bigint generated always as identity primary key,
  author_id uuid not null default auth.uid(),
  author_name text,
  section text not null check (section in ('oficial','comunidade','texturas','texturas_com','plugins','plugins_com')),
  path text not null,
  info jsonb not null,
  scan text not null default 'pendente' check (scan in ('pendente','limpo','bloqueado')),
  created_at timestamptz not null default now());

create table public.posts (
  id bigint generated always as identity primary key,
  author_id uuid not null default auth.uid(),
  author_name text,
  kind text not null check (kind in ('ideia','sugestao')),
  title text not null check (char_length(title) <= 100),
  body text not null check (char_length(body) <= 2000),
  status text not null default 'aberta' check (status in ('aberta','aprovada','fechada')),
  created_at timestamptz not null default now());

create table public.messages (
  id bigint generated always as identity primary key,
  author_id uuid not null default auth.uid(),
  author_name text,
  post_id bigint not null references public.posts on delete cascade,
  body text not null check (char_length(body) <= 2000),
  created_at timestamptz not null default now());

-- o nome vem da conta Google, ninguém escolhe
create or replace function public.por_nome() returns trigger language plpgsql as $$
begin
  new.author_name := coalesce(auth.jwt()->'user_metadata'->>'full_name', split_part(auth.jwt()->>'email','@',1));
  return new;
end $$;
create trigger nome before insert on public.mods for each row execute function public.por_nome();
create trigger nome before insert on public.posts for each row execute function public.por_nome();
create trigger nome before insert on public.messages for each row execute function public.por_nome();

alter table public.mods enable row level security;
alter table public.posts enable row level security;
alter table public.messages enable row level security;

create policy ver on public.mods for select using (scan = 'limpo' or author_id = auth.uid() or public.dono());
create policy enviar on public.mods for insert to authenticated with check (
  author_id = auth.uid() and scan = 'pendente' and path like auth.uid()::text || '/%'
  and (section in ('comunidade','texturas_com','plugins_com') or public.dono()));
create policy apagar on public.mods for delete using (public.dono());

create policy ver on public.posts for select to authenticated using (true);
create policy enviar on public.posts for insert to authenticated with check (author_id = auth.uid() and status = 'aberta');
create policy mudar on public.posts for update using (public.dono());

create policy ver on public.messages for select to authenticated using (true);
create policy enviar on public.messages for insert to authenticated with check (
  author_id = auth.uid() and exists (select 1 from public.posts p where p.id = post_id and p.status <> 'fechada'));

insert into storage.buckets (id, name, public, file_size_limit) values ('mods','mods',false,33554432);
create policy mods_enviar on storage.objects for insert to authenticated with check (
  bucket_id = 'mods' and (storage.foldername(name))[1] = auth.uid()::text);
create policy mods_ver on storage.objects for select using (
  bucket_id = 'mods' and (public.dono() or (storage.foldername(name))[1] = auth.uid()::text
  or exists (select 1 from public.mods m where m.path = name and m.scan = 'limpo')));
create policy mods_apagar on storage.objects for delete using (bucket_id = 'mods' and public.dono());
