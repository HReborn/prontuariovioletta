-- Rode este arquivo uma vez no Supabase: SQL Editor → New query → colar → Run.
-- Antes, troque o e-mail no passo 4 pelo e-mail do admin que você criou.

-- 1. Perfis de acesso guardados numa tabela separada
create type public.app_role as enum ('admin', 'profissional', 'consulta', 'auditor');

create table public.user_roles (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade not null,
  role public.app_role not null,
  unique (user_id, role)
);
alter table public.user_roles enable row level security;
grant select on public.user_roles to authenticated;
grant all on public.user_roles to service_role;

create policy "Cada um vê o próprio perfil" on public.user_roles
  for select to authenticated using (user_id = auth.uid());

-- 2. Função que diz se alguém tem um perfil
create or replace function public.has_role(_user_id uuid, _role public.app_role)
returns boolean language sql stable security definer set search_path = public
as $$ select exists (select 1 from public.user_roles where user_id = _user_id and role = _role) $$;

-- 3. Tabela usuarios: só quem está logado lê; só admin cadastra, altera ou exclui
alter table public.usuarios enable row level security;
revoke all on public.usuarios from anon;
grant select, insert, update, delete on public.usuarios to authenticated;

create policy "Logados leem usuarios" on public.usuarios
  for select to authenticated using (true);
create policy "Admin cadastra usuarios" on public.usuarios
  for insert to authenticated with check (public.has_role(auth.uid(), 'admin'));
create policy "Admin altera usuarios" on public.usuarios
  for update to authenticated using (public.has_role(auth.uid(), 'admin'));
create policy "Admin exclui usuarios" on public.usuarios
  for delete to authenticated using (public.has_role(auth.uid(), 'admin'));

-- 4. Torna admin o usuário que você criou (troque o e-mail)
insert into public.user_roles (user_id, role)
select id, 'admin' from auth.users where email = 'SEU_EMAIL_DE_ADMIN@exemplo.com';
