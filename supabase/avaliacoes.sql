-- Rode depois do residentes.sql: SQL Editor → New query → colar → Run.

create table public.avaliacoes (
  id uuid primary key default gen_random_uuid(),
  residente_id uuid not null references public.residentes(id) on delete cascade,
  data date not null,
  motivo text,
  profissional text not null,
  classificacao_sugerida text not null,
  classificacao_final text not null,
  respostas jsonb not null default '[]',
  criado_por uuid default auth.uid() references auth.users(id),
  created_at timestamptz not null default now()
);

grant select, insert, update, delete on public.avaliacoes to authenticated;
grant all on public.avaliacoes to service_role;
alter table public.avaliacoes enable row level security;

-- Quem está logado vê as avaliações
create policy "Logados leem avaliacoes" on public.avaliacoes
  for select to authenticated using (true);
-- Admin e profissional avaliador registram avaliações
create policy "Admin e profissional registram avaliacoes" on public.avaliacoes
  for insert to authenticated
  with check (public.has_role(auth.uid(), 'admin') or public.has_role(auth.uid(), 'profissional'));
-- Só admin altera ou exclui
create policy "Admin altera avaliacoes" on public.avaliacoes
  for update to authenticated using (public.has_role(auth.uid(), 'admin'));
create policy "Admin exclui avaliacoes" on public.avaliacoes
  for delete to authenticated using (public.has_role(auth.uid(), 'admin'));
