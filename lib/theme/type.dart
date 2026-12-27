import 'package:material_ui/material_ui.dart';

import 'brand.dart';

abstract final class HootText {
  static TextStyle _style(
    String family,
    int weight,
    double size,
    double line, [
    double spacing = 0,
  ]) => TextStyle(
    fontFamily: family,
    fontWeight: FontWeight.values[weight ~/ 100 - 1],
    fontVariations: [FontVariation('wght', weight.toDouble())],
    fontSize: size,
    height: line / size,
    letterSpacing: spacing,
    leadingDistribution: TextLeadingDistribution.even,
    color: Brand.purple900,
    decoration: TextDecoration.none,
  );

  static final headingFont = 'Gabarito';
  static final bodyFont = 'Figtree';
  static final displayTime = _style(headingFont, 700, 144, 136, -4);
  static final displayBrand = _style(headingFont, 800, 72, 72, -1);
  static final headingTitle = _style(headingFont, 800, 32, 38, -.4);
  static final headingXL = _style(headingFont, 800, 40, 44, -.5);
  static final headingLG = _style(headingFont, 700, 28, 34);
  static final headingMD = _style(headingFont, 700, 20, 26);
  static final actionXL = _style(headingFont, 700, 30, 34);
  static final actionLG = _style(headingFont, 700, 20, 24);
  static final bodyLG = _style(bodyFont, 500, 17, 26);
  static final bodyMD = _style(bodyFont, 500, 15, 20);
  static final labelMD = _style(bodyFont, 600, 14, 18);
  static final labelSM = _style(bodyFont, 600, 12, 16);
}

extension TextStyleColor on TextStyle {
  TextStyle on(Color color) => copyWith(color: color);
}
