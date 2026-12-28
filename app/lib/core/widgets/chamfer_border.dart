import 'package:material_ui/material_ui.dart';

/// Bordure de panneau : coins du bas coupés et encoche sur le bord droit.
/// Toujours dessinée en double trait (épaisseurs et écart fixes).
class ChamferBorder extends ShapeBorder {
  const ChamferBorder({required this.color});

  /// Couleur des deux traits (fournie par l'écran, ex. scheme.primary).
  final Color color;

  /// Épaisseur du trait extérieur.
  static const double _outerWidth = 2;

  /// Écart entre les deux traits, en pixels logiques.
  static const double _gap = 3;

  /// Épaisseur du trait intérieur (même couleur que [color]).
  static const double _innerWidth = 1;

  /// Épaisseur totale : trait ext. + écart + trait int.
  double get _thickness => _outerWidth + _gap + _innerWidth;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(_thickness);

  Path _path(Rect r) {
    double x(double pct) => r.left + r.width * pct;
    double y(double pct) => r.top + r.height * pct;
    final double corner = r.width * 0.03;

    return Path()
      ..moveTo(r.left, r.top) // coin haut-gauche (non coupé)
      ..lineTo(r.right, r.top) // bord haut (coin haut-droite non coupé)
      ..lineTo(r.right, y(0.6)) // bord droit, jusqu'à l'encoche
      ..lineTo(x(0.92), y(0.7)) // diagonale de l'encoche, vers l'intérieur
      ..lineTo(x(0.92), r.bottom - corner) // descente jusqu'à la coupe bas-droite
      ..lineTo(x(0.89), r.bottom) // coupe bas-droite (45°)
      ..lineTo(x(0.03), r.bottom) // bord bas
      ..lineTo(r.left, r.bottom - corner) // coupe bas-gauche (45°)
      ..close(); // bord gauche, retour au départ
  }

  /// Forme extérieure : sert au remplissage et au découpage (clip).
  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => _path(rect);

  /// Forme intérieure : l'extérieure moins l'épaisseur du contour.
  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      _path(rect.deflate(_thickness));

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    // Trait extérieur : centré à w/2 du bord pour ne pas déborder du widget.
    final outer = BorderSide(color: color, width: _outerWidth);
    canvas.drawPath(_path(rect.deflate(_outerWidth / 2)), outer.toPaint());
    // Trait intérieur : même couleur, épaisseur fixe.
    // Position = trait ext. + écart + moitié du trait int. (le trait est centré).
    final inner = BorderSide(color: color, width: _innerWidth);
    canvas.drawPath(
      _path(rect.deflate(_outerWidth + _gap + _innerWidth / 2)),
      inner.toPaint(),
    );
  }

  @override
  ShapeBorder scale(double t) => this;
}
