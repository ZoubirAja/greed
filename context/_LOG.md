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
