import 'package:material_ui/material_ui.dart';

/// SHOP13 design tokens — ASOS-style white/grey/black minimal palette
/// (owner reference 19 Dec evening: bilkul exact es varga, white grey).
/// Every screen must use these tokens instead of hard-coded values.
abstract final class AppColors {
  static const cream = Color(0xFFFFFFFF);
  static const white = Color(0xFFFFFFFF);
  static const softOrange = Color(0xFF9E9E9E);
  static const peach = Color(0xFFF1F1F1);
  static const terracotta = Color(0xFF111111);
  static const terracottaDark = Color(0xFF000000);
  static const charcoal = Color(0xFF111111);
  static const warmGrey = Color(0xFF767676);
  static const border = Color(0xFFE7E7E7);
  static const success = Color(0xFF3E7C4F);
  static const error = Color(0xFFB3261E);
}

abstract final class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
  static const xxl = 48.0;
  static const page = 20.0;
  static const maxContentWidth = 1240.0;
}

abstract final class AppRadius {
  static const sm = 12.0;
  static const md = 18.0;
  static const lg = 26.0;
  static const xl = 34.0;
  static const pill = 999.0;
}

abstract final class AppMotion {
  static const fast = Duration(milliseconds: 180);
  static const normal = Duration(milliseconds: 320);
  static const slow = Duration(milliseconds: 560);
  static const flyToCart = Duration(milliseconds: 1250);
  static const easeOut = Curves.easeOutCubic;
  static const easeInOut = Curves.easeInOutCubic;
  static const spring = Curves.easeOutBack;
}

abstract final class AppShadows {
  static const soft = [
    BoxShadow(color: Color(0x12292522), blurRadius: 12, offset: Offset(0, 5)),
  ];
  static const card = [
    BoxShadow(color: Color(0x0D292522), blurRadius: 8, offset: Offset(0, 3)),
  ];
}

ThemeData buildAppTheme() {
  const scheme = ColorScheme.light(
    primary: AppColors.terracotta,
    onPrimary: AppColors.white,
    primaryContainer: AppColors.peach,
    onPrimaryContainer: AppColors.charcoal,
    secondary: AppColors.softOrange,
    onSecondary: AppColors.charcoal,
    surface: AppColors.cream,
    onSurface: AppColors.charcoal,
    surfaceContainerLowest: AppColors.white,
    surfaceContainerLow: Color(0xFFFFF1E6),
    surfaceContainer: AppColors.peach,
    outline: AppColors.border,
    outlineVariant: AppColors.border,
    error: AppColors.error,
  );

  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.cream,
    splashFactory: InkSparkle.splashFactory,
  );

  const display = TextStyle(
    fontFamilyFallback: ['Georgia', 'Times New Roman', 'serif'],
    fontWeight: FontWeight.w600,
    color: AppColors.charcoal,
    letterSpacing: -0.4,
    height: 1.08,
  );

  return base.copyWith(
    textTheme: base.textTheme.copyWith(
      displayLarge: display.copyWith(fontSize: 52),
      displayMedium: display.copyWith(fontSize: 40),
      headlineLarge: display.copyWith(fontSize: 32),
      headlineMedium: display.copyWith(fontSize: 26),
      headlineSmall: display.copyWith(fontSize: 21),
      titleLarge: const TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.w700,
        color: AppColors.charcoal,
      ),
      titleMedium: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.charcoal,
      ),
      bodyLarge: const TextStyle(
        fontSize: 16,
        color: AppColors.charcoal,
        height: 1.45,
      ),
      bodyMedium: const TextStyle(
        fontSize: 14.5,
        color: AppColors.charcoal,
        height: 1.45,
      ),
      bodySmall: const TextStyle(
        fontSize: 13,
        color: AppColors.warmGrey,
        height: 1.4,
      ),
      labelLarge: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.cream,
      foregroundColor: AppColors.charcoal,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.charcoal,
        foregroundColor: AppColors.white,
        minimumSize: const Size(48, 54),
        padding: const EdgeInsets.symmetric(horizontal: 26),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        textStyle: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.charcoal,
        side: const BorderSide(color: AppColors.border),
        minimumSize: const Size(48, 54),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        textStyle: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.white,
      hintStyle: const TextStyle(color: AppColors.warmGrey),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(color: AppColors.terracotta, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(color: AppColors.error),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: AppColors.white,
      selectedColor: AppColors.charcoal,
      side: const BorderSide(color: AppColors.border),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    ),
    cardTheme: CardThemeData(
      color: AppColors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: const BorderSide(color: AppColors.border),
      ),
    ),
    dividerTheme: const DividerThemeData(color: AppColors.border, thickness: 1),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.charcoal,
      contentTextStyle: const TextStyle(color: AppColors.white, fontSize: 14.5),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.cream,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
    ),
  );
}

/// True when the platform/user asks for reduced motion.
bool reducedMotion(BuildContext context) =>
    MediaQuery.maybeDisableAnimationsOf(context) ?? false;
