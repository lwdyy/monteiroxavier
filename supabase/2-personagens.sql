-- =====================================================================
-- Catálogo Cleiton Xavier · Personagens
-- Rode UMA vez no Supabase: SQL Editor → New query → cole tudo → Run.
-- Pode rodar de novo sem problema: nada é apagado.
-- =====================================================================

-- 1. A lista de personagens (os itens já têm a coluna personagem_ids)
create table if not exists public.personagens (
  id        text primary key,
  nome      text not null,
  criado_em timestamptz not null default now()
);

alter table public.itens
  add column if not exists personagem_ids text[] not null default '{}';

-- 2. Quem pode ver e quem pode editar (igual às outras tabelas):
--    qualquer pessoa com o link vê; só quem está na lista de editores muda.
alter table public.personagens enable row level security;

drop policy if exists "personagens: todos veem"        on public.personagens;
drop policy if exists "personagens: editores incluem"  on public.personagens;
drop policy if exists "personagens: editores alteram"  on public.personagens;
drop policy if exists "personagens: editores apagam"   on public.personagens;

create policy "personagens: todos veem"
  on public.personagens for select
  to anon, authenticated
  using (true);

create policy "personagens: editores incluem"
  on public.personagens for insert
  to authenticated
  with check (public.is_editor());

create policy "personagens: editores alteram"
  on public.personagens for update
  to authenticated
  using (public.is_editor())
  with check (public.is_editor());

create policy "personagens: editores apagam"
  on public.personagens for delete
  to authenticated
  using (public.is_editor());

grant select on public.personagens to anon, authenticated;
grant insert, update, delete on public.personagens to authenticated;

-- 3. Atualizar em tempo real nos outros aparelhos
do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime')
     and not exists (
       select 1 from pg_publication_tables
       where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'personagens'
     ) then
    alter publication supabase_realtime add table public.personagens;
  end if;
end $$;
