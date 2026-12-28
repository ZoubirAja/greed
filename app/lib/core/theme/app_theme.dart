import 'package:material_ui/material_ui.dart';

/// Thèmes de l'application : le SEUL endroit où l'on choisit les couleurs.
/// Les widgets lisent ensuite Theme.of(context).colorScheme, jamais de couleur en dur.
abstract final class AppTheme {
  // abstract final : on ne peut ni créer d'objet AppTheme, ni en hériter.
  // C'est juste une "boîte" de valeurs statiques.

  /// Couleur graine : Material 3 en dérive toute la palette (primary, surface…).
  static const Color _seed = Color(0xFF091C29); // ← à remplacer par ta couleur

  static final ThemeData light = _build(Brightness.light);
  static final ThemeData dark = _build(Brightness.dark);

  /// Même recette pour clair et sombre : seule la luminosité change,
  /// donc les deux thèmes restent cohérents.
  static ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: brightness,
    );
    return ThemeData(
      colorScheme: scheme,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surfaceContainer, // bandeau discret
        foregroundColor: scheme.primary, // titre et icônes colorés
      ),
    );
  }
}
