import 'package:flutter/material.dart';

/// Colour and shape tokens shared by every screen.
abstract final class AppTheme {
  static const Color seed = Color(0xFF4F7CFF);
  static const Color positive = Color(0xFF16A34A);
  static const Color negative = Color(0xFFDC2626);
  static const Color caution = Color(0xFFE0952B);

  static const double radius = 18;
  static const EdgeInsets pagePadding = EdgeInsets.fromLTRB(16, 8, 16, 24);

  static ThemeData light() => _base(Brightness.light);
  static ThemeData dark() => _base(Brightness.dark);

  static ThemeData _base(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: brightness == Brightness.light
          ? const Color(0xFFF6F7FB)
          : const Color(0xFF101216),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        centerTitle: false,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Surface colour for the raised panels used throughout the app.
  static Color panel(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return scheme.brightness == Brightness.light
        ? Colors.white
        : const Color(0xFF1A1D23);
  }

  static BoxDecoration panelDecoration(BuildContext context, {Color? border}) {
    final scheme = Theme.of(context).colorScheme;
    return BoxDecoration(
      color: panel(context),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: border ?? scheme.outlineVariant.withValues(alpha: 0.5),
      ),
    );
  }

  /// Green through amber to red, tracking an accuracy in the range 0..1.
  static Color accuracyColor(double accuracy) {
    if (accuracy >= 0.8) return positive;
    if (accuracy >= 0.6) return caution;
    return negative;
  }
}
