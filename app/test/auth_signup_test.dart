import 'package:flutter_test/flutter_test.dart';
import 'package:greed/features/auth/data/auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const url = String.fromEnvironment('SUPABASE_URL');
const key = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
const email = String.fromEnvironment('TEST_EMAIL');
const password = String.fromEnvironment('TEST_PASSWORD');

void main() {
  test(
    'inscription sur le vrai Supabase',
    () async {
      final client = SupabaseClient(
        url,
        key,
        // Le mode par défaut (PKCE) exige un stockage local, absent dans un test.
        authOptions: const AuthClientOptions(
          authFlowType: AuthFlowType.implicit,
        ),
      );
      addTearDown(client.dispose); // libère le client même si le test échoue

      final repo = AuthRepository(client.auth);
      expect(repo.currentUser, isNull); // personne n'est connecté au départ

      final res = await repo.signUp(email: email, password: password);
      expect(res.user, isNotNull);

      // ignore: avoid_print
      print('Session reçue : ${res.session != null}');
    },
    skip: email.isEmpty || password.isEmpty
        ? 'TEST_EMAIL/TEST_PASSWORD absents'
        : false,
  );
}
