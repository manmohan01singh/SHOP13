import 'package:material_ui/material_ui.dart';

/// SHOP13 design tokens — White + Grey (owner revert)
/// palette (owner reference 19 Dec night), black kept for primary.
/// Every screen must use these tokens instead of hard-coded values.
abstract final class AppColors {
  static const cream = Color(0xFFFFFFFF); // page background
  static const white = Color(0xFFFFFFFF);
  // Audit P1-5 contrast: softOrange #9E9E9E (2.7:1 on white) and
  // warmGrey #767676 (4.0:1 on peach) darkened; success darkened for
  // its light tint; border darkened so indicators are visible.
  static const softOrange = Color(0xFF616161); // mid grey (legacy name)
  static const peach = Color(0xFFF1F1F1); // grey surface (legacy name)
  static const terracotta = Color(0xFF111111);
  static const terracottaDark = Color(0xFF000000);
  static const charcoal = Color(0xFF111111);
  static const warmGrey = Color(0xFF595959); // secondary text
  static const border = Color(0xFFE5E5E5); // soft visible border
  static const success = Color(0xFF111111); // black, palette rule
  static const error = Color(0xFF111111); // black, palette rule

  // Audit P1-18: semantic aliases for new code. The legacy names above
  // stay (many call sites); prefer these in anything new.
  static const ink = charcoal;
  static const surface = white;
  static const surfaceMuted = peach;
  static const muted = warmGrey;

  /// Form/control outlines: >=3:1 on white so fields, chips and radio
  /// borders read as interactive (audit P1-5).
  static const indicator = Color(0xFF616161);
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

  /// Bottom padding for scroll screens so the floating nav
  /// (~82dp + safe area) never covers the last row (audit P0-14).
  static const bottomNavClearance = 112.0;

  /// One primary-button height everywhere (was 48/52/54/56/58).
  static const buttonHeight = 54.0;
}

abstract final class AppRadius {
  // Owner direction 19-20 Dec: generously rounded cards/images.
  static const sm = 14.0;
  static const md = 20.0;
  static const lg = 26.0;
  static const xl = 32.0;
  static const pill = 999.0;
}

abstract final class AppMotion {
  static const fast = Duration(milliseconds: 180);
  static const normal = Duration(milliseconds: 320);
  static const slow = Duration(milliseconds: 560);
  static const flyToCart = Duration(milliseconds: 1000);
  static const easeOut = Curves.easeOutCubic;
  static const easeInOut = Curves.easeInOutCubic;
  static const spring = Curves.easeOutBack;
}

abstract final class AppShadows {
  static const soft = [
    BoxShadow(color: Color(0x14111111), blurRadius: 12, offset: Offset(0, 5)),
  ];
  static const card = [
    BoxShadow(color: Color(0x0F111111), blurRadius: 8, offset: Offset(0, 3)),
  ];
}

ThemeData buildAppTheme() {
  const scheme = ColorScheme.light(
    primary: AppColors.terracotta,
    onPrimary: AppColors.white,
    primaryContainer: AppColors.peach,
    onPrimaryContainer: AppColors.charcoal,
    secondary: AppColors.softOrange,
    onSecondary: AppColors.white,
    tertiary: AppColors.warmGrey,
    onTertiary: AppColors.white,
    surface: AppColors.cream,
    onSurface: AppColors.charcoal,
    surfaceContainerLowest: AppColors.white,
    surfaceContainerLow: AppColors.peach,
    surfaceContainer: AppColors.peach,
    surfaceContainerHigh: AppColors.peach,
    surfaceContainerHighest: Color(0xFFE7E7E7),
    inverseSurface: AppColors.charcoal,
    onInverseSurface: AppColors.white,
    outline: AppColors.indicator,
    outlineVariant: AppColors.border,
    error: AppColors.error,
  );

  final base = ThemeData(
    useMaterial3: true,
    // One clean sans stack on every platform (owner: font must improve;
    // a bundled font would add bundle weight, this costs nothing).
    fontFamilyFallback: const [
      'Inter',
      'Roboto',
      'Helvetica Neue',
      'Arial',
      'sans-serif',
    ],
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.cream,
    splashFactory: InkSparkle.splashFactory,
    focusColor: const Color(0x26111111),
    hoverColor: const Color(0x0F111111),
  );

  // ASOS-style sans display (Georgia serif read editorial, not retail).
  const display = TextStyle(
    fontWeight: FontWeight.w800,
    color: AppColors.charcoal,
    letterSpacing: -0.2,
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
      titleSmall: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: AppColors.charcoal,
        letterSpacing: -0.1,
      ),
      bodyLarge: const TextStyle(
        fontSize: 16,
        color: AppColors.charcoal,
        height: 1.4,
        letterSpacing: 0.1,
      ),
      bodyMedium: const TextStyle(
        fontSize: 14,
        color: AppColors.charcoal,
        height: 1.4,
        letterSpacing: 0.1,
      ),
      bodySmall: const TextStyle(
        fontSize: 13,
        color: AppColors.warmGrey,
        height: 1.4,
      ),
      labelLarge: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      labelMedium: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.charcoal,
      ),
      // 11px is the readable floor (audit P1-5); nothing smaller.
      labelSmall: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: AppColors.warmGrey,
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.cream,
      foregroundColor: AppColors.charcoal,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w800,
        color: AppColors.charcoal,
        letterSpacing: -0.2,
      ),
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
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.charcoal,
        side: const BorderSide(color: AppColors.indicator),
        minimumSize: const Size(48, 54),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.white,
      hintStyle: const TextStyle(color: AppColors.warmGrey),
      labelStyle: const TextStyle(
        color: AppColors.warmGrey,
        fontWeight: FontWeight.w600,
      ),
      floatingLabelStyle: const TextStyle(
        color: AppColors.charcoal,
        fontWeight: FontWeight.w700,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(color: AppColors.indicator),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(color: AppColors.indicator),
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
      side: const BorderSide(color: AppColors.indicator),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      // No colour here: a fixed charcoal label was invisible on the
      // selected (black) chip. Selected label is white below.
      labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      secondaryLabelStyle: const TextStyle(
        fontWeight: FontWeight.w700,
        fontSize: 14,
        color: AppColors.white,
      ),
      // Taller chips: closer to the 44dp touch target (audit P1-3).
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
      contentTextStyle: const TextStyle(color: AppColors.white, fontSize: 14),
      actionTextColor: AppColors.white,
      closeIconColor: AppColors.white,
      showCloseIcon: true,
      behavior: SnackBarBehavior.floating,
      // Float above the bottom nav / sticky CTAs (audit P1-34).
      insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
    ),
    // Audit P1-3: every text/icon button gets a 44dp minimum target.
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(44, 44),
        tapTargetSize: MaterialTapTargetSize.padded,
        foregroundColor: AppColors.charcoal,
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        minimumSize: const Size(44, 44),
        tapTargetSize: MaterialTapTargetSize.padded,
        foregroundColor: AppColors.charcoal,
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
