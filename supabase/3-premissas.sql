-- =====================================================================
-- Catálogo Cleiton Xavier · Premissa das obras
-- Rode UMA vez no Supabase: SQL Editor → New query → cole tudo → Run.
-- Pode rodar de novo sem problema: nada é apagado.
-- =====================================================================

-- 1. Uma linha por obra (o nome é o mesmo que aparece em "Obras")
create table if not exists public.obras (
  nome          text primary key,
  premissa      text,
  fonte         text,
  atualizado_em timestamptz not null default now()
);

-- 2. Quem pode ver e quem pode editar: todos veem, só editores mudam
alter table public.obras enable row level security;

drop policy if exists "obras: todos veem"       on public.obras;
drop policy if exists "obras: editores incluem" on public.obras;
drop policy if exists "obras: editores alteram" on public.obras;
drop policy if exists "obras: editores apagam"  on public.obras;

create policy "obras: todos veem"
  on public.obras for select to anon, authenticated using (true);
create policy "obras: editores incluem"
  on public.obras for insert to authenticated with check (public.is_editor());
create policy "obras: editores alteram"
  on public.obras for update to authenticated using (public.is_editor()) with check (public.is_editor());
create policy "obras: editores apagam"
  on public.obras for delete to authenticated using (public.is_editor());

grant select on public.obras to anon, authenticated;
grant insert, update, delete on public.obras to authenticated;

-- 3. Atualizar em tempo real nos outros aparelhos
do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime')
     and not exists (
       select 1 from pg_publication_tables
       where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'obras'
     ) then
    alter publication supabase_realtime add table public.obras;
  end if;
end $$;
