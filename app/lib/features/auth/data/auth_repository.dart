import 'package:supabase_flutter/supabase_flutter.dart';

/// Seul point de contact entre l'app et Supabase Auth.
/// Les écrans n'appellent jamais Supabase directement : ils passent par ici.
class AuthRepository {
  // Le client est reçu de l'extérieur (injection) plutôt que créé ici :
  // dans les tests, on pourra en fournir un faux.
  AuthRepository(this._auth);

  final GoTrueClient _auth; // GoTrue = nom du service d'auth de Supabase

  /// Utilisateur connecté, ou null si personne ne l'est.
  /// Supabase garde la session sur le téléphone : après un redémarrage
  /// de l'app, l'utilisateur est toujours connecté.
  User? get currentUser => _auth.currentUser;

  /// Flux d'événements : connexion, déconnexion, renouvellement du jeton…
  /// Servira à basculer automatiquement entre l'écran de connexion et l'accueil.
  Stream<AuthState> get authStateChanges => _auth.onAuthStateChange;

  /// Inscription. Si la confirmation d'email est exigée, la réponse contient
  /// un utilisateur mais PAS de session : il doit d'abord cliquer le lien reçu.
  Future<AuthResponse> signUp({
    required String email,
    required String password,
  }) {
    // trim() sur l'email seulement : un espace dans un mot de passe peut être voulu.
    return _auth.signUp(email: email.trim(), password: password);
  }

  /// Connexion. En cas d'échec (mauvais mot de passe, email inconnu…),
  /// Supabase lève une AuthException : c'est l'écran qui l'attrapera
  /// pour afficher un message, car c'est lui qui sait comment le montrer.
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) {
    return _auth.signInWithPassword(email: email.trim(), password: password);
  }

  Future<void> signOut() => _auth.signOut();
}
