# Journal des sessions

## 2026-11-04 — Démarrage
- Nettoyage disque pour Flutter : 7 Go → 15 Go libres (venvs OpenClassroom, backup FAISS, installeurs).
- Incident : `$OC` non défini → `rm -rf` sur chemins inexistants, rien supprimé. Leçon : chemins absolus dans les commandes destructives.
- Reprise des décisions d'une conversation précédente (stack, MVP, ordre de dev) → voir _STATE.md.
- Création de context/.

## 2026-11-17 — Mise en place de l'environnement
- SDK Android installé en interne via Android Studio (+ cmdline-tools). Licence acceptée via l'assistant.
- Flutter 3.38.4 → 3.50.0 ; `app/` régénéré (Gradle 9.5 / AGP 9.3 / Kotlin 2.4).
- Échecs de build successifs : Java 25 trop récent pour Gradle 8.14 (résolu par régénération), Java 21 = JRE sans javac (retour au JBR 25), disque plein (nettoyage + archivage OpenClassroom sur SSD).
- `flutter clean` supprime `.dart_tool` → erreurs partout dans VS Code → `flutter pub get`.
- Premier build APK debug réussi.

## 2026-11-18 → 2026-12-28 — Supabase, téléphone, widget Encadre, disque
- Supabase en ligne : clés via env.json (erreur initiale : nom du projet au lieu du ref de 20 car.), `publishableKey`, confirmation email désactivée via Management API (introuvable dans le dashboard).
- `AuthRepository` + test d'intégration d'inscription.
- Téléphone Xiaomi : câble sans données → adb sans fil ; NordVPN bloquait l'appairage ; INSTALL_FAILED_USER_RESTRICTED → « Installer via USB » + popup. Premier `flutter run` OK.
- Thème : `primarySwatch` sans effet en Material 3 → `ColorScheme.fromSeed` ; `AppTheme` créé par l'utilisateur.
- Widget `Encadre` + `ChamferBorder` : explications Path/Rect (coordonnées absolues : `r.bottom * 0.03` ≠ 3 % de la hauteur → `r.top + r.height * pct`), double trait dessiné à la main (Flutter n'a pas de BorderStyle.double), bandeau rectangulaire par-dessus la bordure, animation pop (TweenAnimationBuilder).
- Décisions : pseudo + RLS dès l'inscription, Riverpod reporté, Docker/Supabase local.
- Disque : 4,4 Go libres → partition image d'usine Dell (p6, 19,7 Go, vérifiée : install.swm 2020, WinRE actif sur p4) supprimée, `/` agrandie à 100 Go en ligne (growpart + resize2fs). Redémarrage Linux/Windows à vérifier.
- Supabase local : `npx supabase init` + `start`. Échec « Connection timed out » avec NordVPN (firewall) → OK VPN coupé ; allowlist `172.16.0.0/12` ajoutée. Images 9,3 Go.
- Leçon : un fichier ouvert dans l'éditeur peut écraser des modifications faites par Claude (commentaires perdus une fois).

