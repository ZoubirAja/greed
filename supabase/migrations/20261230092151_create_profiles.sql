-- Profil public d'un joueur : 1 ligne par compte, même id que auth.users.
-- Suppression du compte → profil supprimé (on delete cascade).
create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  username text not null,
  created_at timestamptz not null default now(),
  -- 3 à 12 caractères : lettres sans accent, chiffres, underscore
  constraint username_format check (username ~ '^[A-Za-z0-9_]{3,12}$')
);

-- Unicité insensible à la casse : "Gon" et "gon" = même pseudo
create unique index profiles_username_lower_idx
  on public.profiles (lower(username));

-- RLS : sans policy, personne ne peut lire ni écrire via l'API
alter table public.profiles enable row level security;

-- Tous les joueurs connectés voient tous les profils
create policy "Profils lisibles par les joueurs connectés"
  on public.profiles for select
  to authenticated
  using (true);

-- Chacun ne modifie que son propre profil
create policy "Chacun modifie uniquement son profil"
  on public.profiles for update
  to authenticated
  using ((select auth.uid()) = id)        -- lignes visées
  with check ((select auth.uid()) = id);  -- état après modification
-- Pas de policy insert/delete : le trigger crée, la cascade supprime.

-- Crée le profil automatiquement à l'inscription.
-- Le pseudo arrive via signUp(data: {'username': ...}) → raw_user_meta_data.
create function public.handle_new_user()
returns trigger
language plpgsql
security definer      -- droits du propriétaire : peut écrire malgré la RLS
set search_path = ''  -- sécurité : noms toujours qualifiés (public.…)
as $$
begin
  insert into public.profiles (id, username)
  values (new.id, new.raw_user_meta_data ->> 'username');
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- Vérifie un pseudo AVANT l'inscription (utilisable sans être connecté)
create function public.is_username_available(p_username text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select not exists (
    select 1 from public.profiles
    where lower(username) = lower(p_username)
  );
$$;

grant execute on function public.is_username_available(text) to anon, authenticated;