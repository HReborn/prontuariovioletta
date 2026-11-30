-- Rode depois do seguranca.sql: SQL Editor → New query → colar → Run.

create table public.residentes (
  id uuid primary key default gen_random_uuid(),
  identificador text not null unique,
  nome text not null,
  setor text not null,
  data_nascimento date,
  data_admissao date,
  profissional text,
  observacoes text,
  ativo boolean not null default true,
  created_at timestamptz not null default now()
);

grant select, insert, update, delete on public.residentes to authenticated;
grant all on public.residentes to service_role;
alter table public.residentes enable row level security;

-- Quem está logado vê os residentes
create policy "Logados leem residentes" on public.residentes
  for select to authenticated using (true);
-- Admin e profissional avaliador cadastram e alteram (inclui inativar/reativar)
create policy "Admin e profissional cadastram residentes" on public.residentes
  for insert to authenticated
  with check (public.has_role(auth.uid(), 'admin') or public.has_role(auth.uid(), 'profissional'));
create policy "Admin e profissional alteram residentes" on public.residentes
  for update to authenticated
  using (public.has_role(auth.uid(), 'admin') or public.has_role(auth.uid(), 'profissional'));
-- Só admin exclui definitivamente
create policy "Admin exclui residentes" on public.residentes
  for delete to authenticated using (public.has_role(auth.uid(), 'admin'));
