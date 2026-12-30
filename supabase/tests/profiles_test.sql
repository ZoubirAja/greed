-- Tests de la migration create_profiles.
-- Tout est dans une transaction annulée à la fin : la base reste intacte.
begin;

do $$
declare
  u1 uuid := '00000000-0000-0000-0000-000000000001';
  u2 uuid := '00000000-0000-0000-0000-000000000002';
  n int;
begin
  -- T1 : pseudo valide -> le trigger crée le profil
  insert into auth.users (id, email, raw_user_meta_data)
  values (u1, 'gon@test.local', '{"username": "Gon"}');
  assert exists (select 1 from public.profiles where id = u1 and username = 'Gon'),
    'T1 KO : profil non créé';
  raise notice 'T1 OK : pseudo valide -> profil créé';

  -- T2 : trop court. Le sous-bloc begin/exception annule l'insert raté.
  begin
    insert into auth.users (id, email, raw_user_meta_data)
    values (gen_random_uuid(), 'ab@test.local', '{"username": "ab"}');
    raise exception 'T2 KO : pseudo trop court accepté';
  exception when check_violation then
    raise notice 'T2 OK : pseudo trop court refusé';
  end;

  -- T3 : accent interdit
  begin
    insert into auth.users (id, email, raw_user_meta_data)
    values (gen_random_uuid(), 'leo@test.local', '{"username": "Léo"}');
    raise exception 'T3 KO : accent accepté';
  exception when check_violation then
    raise notice 'T3 OK : accent refusé';
  end;

  -- T4 : même pseudo, autre casse
  begin
    insert into auth.users (id, email, raw_user_meta_data)
    values (gen_random_uuid(), 'gon2@test.local', '{"username": "gon"}');
    raise exception 'T4 KO : doublon gon accepté';
  exception when unique_violation then
    raise notice 'T4 OK : doublon insensible à la casse refusé';
  end;

  -- T5 : aucun pseudo -> inscription refusée
  begin
    insert into auth.users (id, email, raw_user_meta_data)
    values (gen_random_uuid(), 'vide@test.local', '{}');
    raise exception 'T5 KO : inscription sans pseudo acceptée';
  exception when not_null_violation then
    raise notice 'T5 OK : inscription sans pseudo refusée';
  end;

  -- T6 : fonction de disponibilité
  assert public.is_username_available('GON') = false, 'T6 KO : GON annoncé libre';
  assert public.is_username_available('Kirua') = true, 'T6 KO : Kirua annoncé pris';
  raise notice 'T6 OK : is_username_available correcte';

  -- Second joueur, pour les tests RLS
  insert into auth.users (id, email, raw_user_meta_data)
  values (u2, 'kirua@test.local', '{"username": "Kirua"}');

  -- On se fait passer pour Gon connecté (ce que fait l'API avec le jeton du joueur)
  perform set_config('request.jwt.claims',
    json_build_object('sub', u1, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';

  -- T7 : modifier le profil d'un autre -> 0 ligne touchée
  update public.profiles set username = 'Pirate' where id = u2;
  get diagnostics n = row_count;
  assert n = 0, 'T7 KO : profil d''un autre modifiable';
  raise notice 'T7 OK : impossible de modifier le profil d''un autre';

  -- T8 : modifier son propre profil -> 1 ligne
  update public.profiles set username = 'Gon_2' where id = u1;
  get diagnostics n = row_count;
  assert n = 1, 'T8 KO : son propre profil non modifiable';
  raise notice 'T8 OK : son propre profil modifiable';

  -- T9 : un joueur connecté voit tous les profils
  select count(*) into n from public.profiles;
  assert n = 2, 'T9 KO : ' || n || ' profils visibles au lieu de 2';
  raise notice 'T9 OK : joueur connecté -> % profils visibles', n;

  -- T10 : visiteur non connecté (anon) -> rien de visible
  execute 'set local role anon';
  begin
    select count(*) into n from public.profiles;
    assert n = 0, 'T10 KO : anon voit ' || n || ' profils';
    raise notice 'T10 OK : visiteur non connecté -> 0 profil visible';
  exception when insufficient_privilege then
    raise notice 'T10 OK : visiteur non connecté -> accès refusé';
  end;

  execute 'reset role';
end;
$$;

rollback;
