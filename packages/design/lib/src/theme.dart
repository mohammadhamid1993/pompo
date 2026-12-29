import 'package:material_ui/material_ui.dart';

abstract final class BomboColors {
  static const ink = Color(0xFF0E2A5E);
  static const inkSoft = Color(0xFF526A95);
  static const pool = Color(0xFF1AA7EC);
  static const deep = Color(0xFF0B63C5);
  static const sky = Color(0xFFDDF3FF);
  static const foam = Color(0xFFF4FBFF);
  static const line = Color(0xFFCFE4F4);
  static const sponge = Color(0xFFFFC72E);
  static const spongeDark = Color(0xFFE79A00);
  static const spongePale = Color(0xFFFFF2CB);
  static const brown = Color(0xFF8A5A00);
  static const bombo = Color(0xFFFF5B45);
  static const bomboDark = Color(0xFFD8392B);
  static const bomboPale = Color(0xFFFFE5E1);
  static const pink = Color(0xFFFFB3D1);
  static const pinkPale = Color(0xFFFFEAF3);
  static const berry = Color(0xFFB3215F);
  static const mintDark = Color(0xFF08755A);
  static const mintPale = Color(0xFFD8F6EC);
}

abstract final class BomboText {
  static const _package = 'bombo_design';
  static const h1 = TextStyle(
    package: _package,
    fontFamily: 'Marhey',
    fontWeight: FontWeight.w700,
    fontSize: 28,
    height: 1.35,
    color: BomboColors.ink,
  );
  static final h2 = h1.copyWith(fontSize: 20, height: 1.4);
  static final h3 = h1.copyWith(fontSize: 16, height: 1.45);
  static final button = h1.copyWith(fontSize: 17, height: 1.4);
  static const body = TextStyle(
    package: _package,
    fontFamily: 'Vazirmatn',
    fontWeight: FontWeight.w400,
    fontSize: 15,
    height: 1.55,
    color: BomboColors.ink,
  );
  static final small = body.copyWith(fontSize: 13, height: 1.5);
}

ThemeData bomboTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: BomboColors.pool,
    primary: BomboColors.deep,
    onPrimary: Colors.white,
    secondary: BomboColors.sponge,
    onSecondary: BomboColors.ink,
    error: BomboColors.bomboDark,
    surface: BomboColors.foam,
    onSurface: BomboColors.ink,
  );
  return ThemeData(
    colorScheme: scheme,
    // For the styles not named below, such as tab labels. Without it they ask
    // Google for an Arabic font.
    fontFamily: 'Vazirmatn',
    package: BomboText._package,
    scaffoldBackgroundColor: BomboColors.foam,
    textTheme: TextTheme(
      headlineMedium: BomboText.h1,
      titleLarge: BomboText.h2,
      titleMedium: BomboText.h3,
      labelLarge: BomboText.button,
      bodyLarge: BomboText.body,
      bodyMedium: BomboText.body,
      bodySmall: BomboText.small,
    ),
  );
}
