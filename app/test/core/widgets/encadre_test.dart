import 'package:flutter_test/flutter_test.dart';
import 'package:greed/core/widgets/encadre.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('affiche titre et contenu, et le bouton appelle onClose', (
    tester,
  ) async {
    var fermetures = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Encadre(
            title: 'Difficulté',
            onClose: () => fermetures++,
            child: const Text('contenu'),
          ),
        ),
      ),
    );
    expect(find.text('Difficulté'), findsOneWidget);
    expect(find.text('contenu'), findsOneWidget);

    await tester.tap(find.byTooltip('Fermer'));
    expect(fermetures, 1); // le widget n'a pas navigué : il a juste prévenu
  });

  testWidgets('pas de bouton Fermer sans onClose', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Encadre(title: 'T', child: SizedBox()),
        ),
      ),
    );
    expect(find.byTooltip('Fermer'), findsNothing);
  });
}
