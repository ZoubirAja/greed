# État du projet — greed (nom provisoire)

_Dernière mise à jour : 2026-11-18_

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
- Stack : Flutter + Riverpod, archi en couches (data / domain / presentation).
- Backend : Supabase (Postgres + PostGIS, auth, storage, realtime).
- Missions/lieux/cartes pilotés par la donnée (en base, pas en dur).
- Bot IA appelé via le backend uniquement (aucune clé API dans l'app), sortie JSON structurée.
- Validation des missions prévue côté serveur (anti-triche avancé reporté).
- Tests sur vrai téléphone en priorité (GPS réel) ; émulateur/SDK sur SSD Samsung_T51 si besoin.
- (2026-11-06) Package `com.helbram.greed`, projet Flutter dans `greed/app/`. Android + iOS, focus Android.
- (2026-11-06) Géoloc uniquement app ouverte (premier plan), pas de suivi en arrière-plan.
- (2026-11-06) Auth : Supabase directement. Missions : JSON local d'abord.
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

## Environnement (mis à jour 2026-11-17)
- Flutter 3.50.0 (snap). Material est désormais le paquet `material_ui` (import `package:material_ui/material_ui.dart`).
- Projet Android : Gradle 9.5.0, AGP 9.3.1, Kotlin 2.4.20, cible JVM 17.
- Java utilisé par Flutter : JBR 25 d'Android Studio (`~/Documents/android-studio-rabbit2-patch1-linux/android-studio/jbr`).
  → Ne pas supprimer Android Studio sans `flutter config --jdk-dir=/usr/lib/jvm/java-17-openjdk-amd64` d'abord (Java 21 système = JRE seul, sans javac).
- SDK Android interne : ~/Android/Sdk (ANDROID_HOME dans ~/.bashrc). Émulateur non utilisé, tests sur téléphone.
- Partition Linux 80 Go, très juste (~10 Go libres). SSD Samsung_T5 en exFAT (pas de liens symboliques/droits Unix → archiver en .tar/.zip). OpenClassroom archivé dans /media/helbram/Samsung_T5/archives/.
- `flutter build apk --debug` OK (2026-11-17). Téléphone pas encore détecté par adb (câble ?).

## Supabase (mis à jour 2026-11-18)
- Projet `greed`, région Europe. Auth email + mot de passe.
- Clés : `app/env.json` (ignoré par git), modèle `app/env.example.json`. Lancement : `flutter run --dart-define-from-file=env.json`.
- `supabase_flutter` 2.18.3 : paramètre `publishableKey` (`anonKey` déprécié).
- Pas de serveur Node : logique protégée = RLS + fonctions SQL (RPC) + Edge Functions si clé secrète/service externe.
- ⚠️ « Confirm email » : réglage non trouvé dans le dashboard, état inconnu → à déterminer au 1er test signUp (session null = confirmation exigée). À RÉACTIVER (+ deep link + SMTP) avant tests avec des amis.
- Docker : Supabase local via CLI (`supabase start`) + migrations dans git, prévu à la création des premières tables. Attention disque (~9,5 Go libres).
- Utilisateur à l'aise en SQL → pas de tuto, lire le guide RLS avant les tables.

## Prochaine étape
Git/GitHub OK. Supabase initialisé dans main.dart (analyze OK). Suite : `auth_repository.dart` → écran de connexion minimal → redirection connecté/non connecté.
