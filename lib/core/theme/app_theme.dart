import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

/// Centralized design tokens for the Tapsihan POS & Inventory app.
///
/// Aesthetic: Warm printed receipt / ledger book.
/// High contrast (WCAG AA/AAA), flat surfaces with crisp borders,
/// large touch targets (>= 56dp), and Nunito Sans typography (unslashed zeros).
class AppTheme {
  AppTheme._();

  // ---------------------------------------------------------------------------
  // Color Palette (2 main brand colors + semantic states + warm neutrals)
  // ---------------------------------------------------------------------------
  static const Color background = Color(0xFFFAF7F2); // Warm off-white paper
  static const Color surface = Color(0xFFFFFFFF); // Crisp receipt card
  static const Color surfaceMuted = Color(0xFFF2ECE1); // Warm cream header

  static const Color primary = Color(0xFF9E2A2B); // Deep tapa red
  static const Color primaryDark = Color(0xFF7D1F20);
  static const Color primaryLight = Color(0xFFFCECEC);

  static const Color secondary = Color(0xFF4A3525); // Espresso brown
  static const Color secondaryLight = Color(0xFFEFE9E4);

  static const Color ink = Color(0xFF1C1917); // High-contrast charcoal ink
  static const Color inkMuted = Color(0xFF44403C); // Dark gray (>= 9:1 AA/AAA)

  static const Color border = Color(0xFFD6CFC2); // Ledger rule
  static const Color borderStrong = Color(0xFFA89F91);

  static const Color success = Color(0xFF1B6B3A); // Forest green
  static const Color successLight = Color(0xFFE8F5ED);

  static const Color warning = Color(0xFF9A4D06); // Warm amber-brown
  static const Color warningLight = Color(0xFFFEF3C7);

  static const Color danger = Color(0xFFB91C1C); // Clear alert red
  static const Color dangerLight = Color(0xFFFEE2E2);

  // Category flat tile backgrounds (for photo-less meal cards)
  static const Color silogTileBg = Color(0xFFEADBC8); // Warm tan
  static const Color ulamTileBg = Color(0xFFE8C5BE); // Soft brick
  static const Color drinksTileBg = Color(0xFFC8DFE0); // Muted teal
  static const Color extrasTileBg = Color(0xFFE6DEC8); // Sand

  // ---------------------------------------------------------------------------
  // Spacing & Sizing
  // ---------------------------------------------------------------------------
  static const double minTouchTarget = 56.0;
  static const double primaryButtonHeight = 64.0;

  static const double spacingXs = 8.0;
  static const double spacingSm = 12.0;
  static const double spacingMd = 16.0;
  static const double spacingLg = 24.0;

  static const double radiusSm = 8.0;
  static const double radiusMd = 12.0;
  static const double radiusLg = 16.0;

  static const double borderWidth = 1.5;

  // ---------------------------------------------------------------------------
  // Tabular figures helper for aligned ₱ prices (uses main font, no slash 0)
  // ---------------------------------------------------------------------------
  static const List<FontFeature> tabularFigures = [
    FontFeature.tabularFigures(),
  ];

  // ---------------------------------------------------------------------------
  // Material 3 ThemeData
  // ---------------------------------------------------------------------------
  static ThemeData light() {
    final fontFamily = GoogleFonts.nunitoSans().fontFamily;

    final textTheme = TextTheme(
      headlineMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 30,
        fontWeight: FontWeight.w800,
        color: ink,
        height: 1.2,
      ),
      headlineSmall: TextStyle(
        fontFamily: fontFamily,
        fontSize: 28,
        fontWeight: FontWeight.w800,
        color: ink,
        height: 1.2,
      ),
      titleLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: ink,
        height: 1.25,
      ),
      titleMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: ink,
        height: 1.3,
      ),
      bodyLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 20,
        fontWeight: FontWeight.w400,
        color: ink,
        height: 1.35,
      ),
      bodyMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 18,
        fontWeight: FontWeight.w400,
        color: ink,
        height: 1.35,
      ),
      labelLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: ink,
        height: 1.2,
      ),
    );

    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: primary,
      onPrimary: Colors.white,
      primaryContainer: primaryLight,
      onPrimaryContainer: primaryDark,
      secondary: secondary,
      onSecondary: Colors.white,
      secondaryContainer: secondaryLight,
      onSecondaryContainer: secondary,
      error: danger,
      onError: Colors.white,
      errorContainer: dangerLight,
      onErrorContainer: danger,
      surface: surface,
      onSurface: ink,
      onSurfaceVariant: inkMuted,
      outline: borderStrong,
      outlineVariant: border,
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        toolbarHeight: 68,
        titleTextStyle: textTheme.headlineSmall,
        shape: const Border(
          bottom: BorderSide(color: border, width: borderWidth),
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          side: const BorderSide(color: border, width: borderWidth),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: border,
        thickness: borderWidth,
        space: 1,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        elevation: 0,
        height: 84,
        indicatorColor: primary,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 30,
            color: isSelected ? Colors.white : inkMuted,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: fontFamily,
            fontSize: 16,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            color: isSelected ? primary : inkMuted,
          );
        }),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(minTouchTarget, minTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMd),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          backgroundColor: surface,
          elevation: 0,
          minimumSize: const Size(minTouchTarget, minTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          side: const BorderSide(color: borderStrong, width: borderWidth),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMd),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusLg),
          side: const BorderSide(color: borderStrong, width: 2),
        ),
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyLarge,
      ),
    );
  }
}
