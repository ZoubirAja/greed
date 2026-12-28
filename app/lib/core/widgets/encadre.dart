import 'package:material_ui/material_ui.dart';

import 'chamfer_border.dart';

/// Panneau à coins coupés, avec un bandeau de titre et un bouton de fermeture
/// optionnel. Ne navigue jamais lui-même : l'écran parent fournit [onClose]
/// (ex. `() => context.pop()` avec go_router).
class Encadre extends StatelessWidget {
  const Encadre({
    super.key,
    required this.title,
    required this.child,
    this.onClose,
  });

  final String title;
  final Widget child;

  /// Action du bouton "Fermer". null = pas de bouton.
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    // Couleurs du thème : l'encadré suit la couleur graine et le mode clair/sombre.
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return DecoratedBox(
      decoration: ShapeDecoration(
        color:
            scheme.surfaceContainerHigh, // fond légèrement distinct de l'écran
        shape: ChamferBorder(color: scheme.primaryContainer),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min, // hauteur = celle du contenu
        crossAxisAlignment:
            CrossAxisAlignment.stretch, // bandeau sur toute la largeur
        children: [
          // Bandeau de titre
          ColoredBox(
            color: scheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 0, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis, // titre trop long → "…"
                      style: textTheme.headlineSmall?.copyWith(
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                  if (onClose != null)
                    IconButton(
                      onPressed: onClose,
                      tooltip:
                          'Fermer', // accessibilité (lecteur d'écran) + tests
                      icon: const Icon(Icons.close),
                      color: scheme.onPrimaryContainer,
                    ),
                ],
              ),
            ),
          ),
          // Contenu libre fourni par l'écran
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 45, 16),
            child: child,
          ),
        ],
      ),
    );
  }
}
