import 'package:material_ui/material_ui.dart';

/// Material 3 adaptive light and dark themes tuned for the GenUI dashboard.
abstract final class AppTheme {
  static const Color _seedTeal = Color(0xFF0D9488);

  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _seedTeal,
      brightness: Brightness.light,
    );
    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBackground: const Color(0xFFF4F7F7),
      cardColor: Colors.white,
    );
  }

  static ThemeData dark() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _seedTeal,
      brightness: Brightness.dark,
    );
    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBackground: const Color(0xFF0C1214),
      cardColor: const Color(0xFF151E21),
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required Color scaffoldBackground,
    required Color cardColor,
  }) {
    final borderColor = colorScheme.outlineVariant.withValues(alpha: 0.45);
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBackground,
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBackground,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: borderColor),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        side: BorderSide(color: borderColor),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: InputBorder.none,
        hintStyle: TextStyle(color: colorScheme.onSurfaceVariant),
      ),
      dividerTheme: DividerThemeData(color: borderColor, thickness: 1),
    );
  }
}
