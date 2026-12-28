# État du projet — greed (nom provisoire)

_Dernière mise à jour : 2026-12-28_

## Vision
Jeu mobile Flutter mêlant missions en réel dans une ville (énigmes, défis sportifs)
et jeu sur mobile (collection de cartes, bot IA qui propose missions/indices selon
le profil et les choix du joueur). Inspiration : Greed Island (Hunter x Hunter).
Objectif : portfolio d'abord (profil dev + data/ML), vrai produit à terme.

## Atout
Expérience de game master en escape game → conception d'énigmes terrain.

## Décisions prises
- Boucle de jeu : bot propose mission → joueur va sur place → preuve → carte gagnée → bot adapte la suite.
- MVP restreint : 1 quartier, 5-10 missions, ~10 cartes. Bot scripté avant LLM.
- Stack : Flutter, archi feature-first (`lib/features/<f>/{data,domain,presentation}` + `lib/core/{theme,widgets}`). Riverpod REPORTÉ (2026-12-22) : StatefulWidget pour l'instant, à réévaluer.
- Backend : Supabase (Postgres + PostGIS, auth, storage, realtime).
- Missions/lieux/cartes pilotés par la donnée (en base, pas en dur).
- Bot IA appelé via le backend uniquement (aucune clé API dans l'app), sortie JSON structurée.
- Validation des missions prévue côté serveur (anti-triche avancé reporté).
- Tests sur vrai téléphone en priorité (GPS réel) ; émulateur/SDK sur SSD Samsung_T51 si besoin.
- (2026-11-06) Package `com.helbram.greed`, projet Flutter dans `greed/app/`. Android + iOS, focus Android.
- (2026-11-06) Géoloc uniquement app ouverte (premier plan), pas de suivi en arrière-plan.
- (2026-11-06) Auth : Supabase directement. Missions : JSON local d'abord → PROPOSÉ 2026-12-28 de passer directement par la BDD (à valider).
- (2026-12-22) Pseudo obligatoire à l'inscription : table `public.profiles` + trigger sur auth.users + RLS. Pseudo 3-12 car. `[A-Za-z0-9_]`, unique insensible à la casse. Profils lisibles par tous les joueurs connectés, modifiables par leur propriétaire uniquement.
- (2026-11-06) Design géré par l'utilisateur. Idée accueil : tour Eiffel rétro/artistique, ciel bleu clair (transition de couleur future), nuages blancs, encadré connexion style Probably Stolen.
- L'utilisateur lance lui-même les commandes (je fournis la commande).

## Ordre de dev
Carte + géofence + 1 mission validable → système de cartes → profil joueur
→ bot scripté → bot LLM → défis sportifs → social/classement.

## Jalon 1 (3-4 semaines)
- [ ] Game design doc d'une page (boucle, 5 missions, 10 cartes)
- [ ] Test papier avec 2-3 personnes (moi = bot par SMS)
- [ ] Projet Flutter initialisé + auth Supabase + carte des missions proches
- [ ] 1 mission validable par géofence, 1 par énigme
- [ ] Gain de carte + écran de collection
- [ ] Test terrain avec 2-3 personnes

## Reporté
Anti-triche avancé (mock location…), multijoueur, classement, monétisation, stores.

## Points de vigilance
- RGPD : géoloc = donnée sensible → consentement clair, conservation minimale.
- Sécurité physique des missions (pas de traversée dangereuse, propriété privée…).
- Événements dans l'espace public → accord mairie possible.
- Propriété intellectuelle : univers, noms et cartes originaux (inspiration HxH, pas de reprise).

## Environnement (mis à jour 2026-12-28)
- Flutter 3.50.0 (snap). Material est désormais le paquet `material_ui` (import `package:material_ui/material_ui.dart`).
- Projet Android : Gradle 9.5.0, AGP 9.3.1, Kotlin 2.4.20, cible JVM 17.
- Java utilisé par Flutter : JBR 25 d'Android Studio (`~/Documents/android-studio-rabbit2-patch1-linux/android-studio/jbr`).
  → Ne pas supprimer Android Studio sans `flutter config --jdk-dir=/usr/lib/jvm/java-17-openjdk-amd64` d'abord (Java 21 système = JRE seul, sans javac).
- SDK Android interne : ~/Android/Sdk (ANDROID_HOME dans ~/.bashrc). Émulateur non utilisé, tests sur téléphone.
- Disque : partition Linux agrandie à 100 Go le 2026-12-28 (suppression de la partition image d'usine Dell p6 + growpart/resize2fs). ~18 Go libres après images Supabase. Nettoyage encore possible : anciens snaps, ~/.dartServer, cache Chrome, PyTorch GPU (~4,6 Go, à décider).
- SSD Samsung_T5 en exFAT : archives uniquement (pas d'outils/Docker). OpenClassroom archivé dans /media/helbram/Samsung_T5/archives/.
- Téléphone : Xiaomi 24129PN74G, Android 16 / HyperOS 3. Câble USB sans données → adb sans fil (se désactive seul). Activer « Installer via USB » et valider vite la popup. Après « Lost connection » : `flutter attach --dart-define-from-file=env.json`.
- NordVPN : bloque le réseau local et Docker. Allowlist ajoutée : `172.16.0.0/12` (Docker). Pour adb sans fil, couper le VPN ou activer lan-discovery.

## Supabase (mis à jour 2026-12-28)
- Projet en ligne `greed`, région Europe. Auth email + mot de passe.
- Clés : `app/env.json` (ignoré par git), modèle `app/env.example.json`. Lancement : `flutter run --dart-define-from-file=env.json`.
- `supabase_flutter` 2.18.3 : paramètre `publishableKey` (`anonKey` déprécié).
- Pas de serveur Node : logique protégée = RLS + fonctions SQL (RPC) + Edge Functions si clé secrète/service externe.
- « Confirm email » DÉSACTIVÉ sur le projet en ligne (2026-12-08, via Management API ; mailer_autoconfirm=true vérifié). ⚠️ À réactiver + deep link + SMTP avant tests avec des amis.
- Local (2026-12-28) : CLI via `npx supabase` (3.8.0), dossier `greed/supabase/` (config.jsonc), Docker 29.10. `npx supabase start` OK (VPN coupé ; avec VPN + allowlist : à vérifier). Images ≈ 9,3 Go, 12 conteneurs. Studio http://127.0.0.1:54323, API :54321, DB :54322, Mailpit :54324. Clés locales = défauts publics. `supabase stop` garde les données (volumes).
- Option RAM : `npx supabase start -x realtime,storage-api,edge-runtime,logflare,vector` (noms à vérifier).
- Workflow : migrations dans `supabase/migrations/` → `db reset` en local → `link` + `db push` vers le projet en ligne une fois validé.
- Utilisateur à l'aise en SQL → pas de tuto, lire le guide RLS.

## Code existant (2026-12-28)
- `app/lib/main.dart` : init Supabase, `AppTheme.light/dark`, `ThemeMode.system`, encore l'écran démo (MyHomePage) avec Encadre animé (TweenAnimationBuilder, easeOutBack).
- `core/theme/app_theme.dart` : thèmes clair/sombre depuis une couleur graine (`0xFF091C29`).
- `core/widgets/chamfer_border.dart` (ShapeBorder double trait, forme en % : encoche droite, coins bas coupés, couleur en paramètre) + `encadre.dart` (bandeau titre rectangulaire, onClose, ne navigue jamais). Tests : `test/core/widgets/encadre_test.dart`.
- `features/auth/data/auth_repository.dart` (signUp/signIn/signOut) + `test/auth_signup_test.dart` (intégration, skip sans TEST_EMAIL) → à adapter au pseudo.
- `test/widget_test.dart` (compteur démo) ÉCHOUE depuis le retrait du compteur → à remplacer avec le nouvel écran d'accueil.
- `encadre.dart` utilise encore `Colors.black` pour la bordure (pas le thème) — choix de l'utilisateur à confirmer.

## Feuille de route (2026-12-28, durées = estimations, confiance basse)
1. BDD joueurs : migration `profiles` + trigger + RLS + `is_username_available` (2-4 h)
2. Écrans inscription (pseudo) / connexion (6-10 h)
3. go_router + redirection selon connexion + thème (4-6 h)
4. Contenu missions (en parallèle, par l'utilisateur) : 5 missions, 1 quartier, 10 cartes
5. BDD missions/cartes + PostGIS + seed (6-10 h)
6. Carte + missions proches + géoloc (10-15 h)
7. Validation mission côté serveur (géofence PostGIS + énigme) + gain de carte (10-15 h)
8. Écran collection (5-8 h)
9. Bot scripté (6-10 h) → 10. Test terrain → 11. Bot LLM via Edge Function (10-15 h)
Design : en continu, par l'utilisateur. Questions ouvertes : heures/semaine ; « création des missions » = contenu (supposé) ; missions directement en BDD.

## Prochaine étape
Étape 1 : `npx supabase migration new create_profiles` (par l'utilisateur) → j'écris le SQL validé (pseudo 3-12, profils visibles par les connectés) → `npx supabase db reset` → tests SQL dans Studio. Vérifier d'abord `npx supabase status` avec NordVPN connecté.
