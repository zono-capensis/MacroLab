import 'package:material_ui/material_ui.dart';

/// Tabular numeral font feature applied to all calorie, macro, and date
/// counters so numbers never jitter horizontally as values update.
const List<FontFeature> kTabularFigures = <FontFeature>[
  FontFeature.tabularFigures(),
];

/// Semantic colors for energy, macronutrients, and calorie excess inspired by
/// Fitia's high-contrast palette across dark and light modes.
@immutable
class MacroColors extends ThemeExtension<MacroColors> {
  const MacroColors({
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
    required this.excess,
  });

  final Color calories;
  final Color protein;
  final Color carbs;
  final Color fats;
  final Color excess;

  /// High-contrast semantic palette for light surfaces (`#FFFFFF`).
  static const MacroColors light = MacroColors(
    calories: Color(0xFF059669),
    protein: Color(0xFF2563EB),
    carbs: Color(0xFFD97706),
    fats: Color(0xFF9333EA),
    excess: Color(0xFFDC2626),
  );

  /// Vibrant, high-contrast semantic palette for dark surfaces (`#181B20`).
  static const MacroColors dark = MacroColors(
    calories: Color(0xFF10B981),
    protein: Color(0xFF3B82F6),
    carbs: Color(0xFFF59E0B),
    fats: Color(0xFFA855F7),
    excess: Color(0xFFEF4444),
  );

  /// Retrieves [MacroColors] from the closest [Theme], falling back to the
  /// matching brightness preset if the extension is not registered.
  static MacroColors of(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return theme.extension<MacroColors>() ??
        (theme.brightness == Brightness.dark ? dark : light);
  }

  @override
  MacroColors copyWith({
    Color? calories,
    Color? protein,
    Color? carbs,
    Color? fats,
    Color? excess,
  }) {
    return MacroColors(
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fats: fats ?? this.fats,
      excess: excess ?? this.excess,
    );
  }

  @override
  MacroColors lerp(covariant ThemeExtension<MacroColors>? other, double t) {
    if (other is! MacroColors) {
      return this;
    }
    return MacroColors(
      calories: Color.lerp(calories, other.calories, t) ?? calories,
      protein: Color.lerp(protein, other.protein, t) ?? protein,
      carbs: Color.lerp(carbs, other.carbs, t) ?? carbs,
      fats: Color.lerp(fats, other.fats, t) ?? fats,
      excess: Color.lerp(excess, other.excess, t) ?? excess,
    );
  }
}

/// Centralized Material 3 light and dark theme configuration with a minimalist,
/// high-contrast Fitia-inspired aesthetic.
abstract final class AppTheme {
  static const Color _brandGreen = Color(0xFF10B981);

  static const Color _lightBackground = Color(0xFFF6F7F9);
  static const Color _lightCard = Color(0xFFFFFFFF);
  static const Color _lightBorder = Color(0xFFE6E8EE);
  static const Color _lightSurfaceElevated = Color(0xFFECEFF4);

  static const Color _darkBackground = Color(0xFF0F1115);
  static const Color _darkCard = Color(0xFF181B20);
  static const Color _darkBorder = Color(0xFF262A33);
  static const Color _darkSurfaceElevated = Color(0xFF22262E);

  static ThemeData get lightTheme {
    final ColorScheme base = ColorScheme.fromSeed(
      seedColor: _brandGreen,
      brightness: Brightness.light,
    );
    final ColorScheme colorScheme = base.copyWith(
      primary: const Color(0xFF059669),
      onPrimary: Colors.white,
      secondary: const Color(0xFF2563EB),
      error: MacroColors.light.excess,
      surface: _lightBackground,
      surfaceContainerLow: _lightCard,
      surfaceContainer: _lightCard,
      surfaceContainerHigh: _lightSurfaceElevated,
      surfaceContainerHighest: _lightSurfaceElevated,
      outlineVariant: _lightBorder,
    );

    return _buildTheme(
      colorScheme: colorScheme,
      macroColors: MacroColors.light,
      scaffoldBackground: _lightBackground,
      cardColor: _lightCard,
      cardBorderColor: _lightBorder,
      navBarColor: _lightCard,
    );
  }

  static ThemeData get darkTheme {
    final ColorScheme base = ColorScheme.fromSeed(
      seedColor: _brandGreen,
      brightness: Brightness.dark,
    );
    final ColorScheme colorScheme = base.copyWith(
      primary: _brandGreen,
      onPrimary: const Color(0xFF042F22),
      secondary: MacroColors.dark.protein,
      error: MacroColors.dark.excess,
      surface: _darkBackground,
      surfaceContainerLow: _darkCard,
      surfaceContainer: _darkCard,
      surfaceContainerHigh: _darkSurfaceElevated,
      surfaceContainerHighest: _darkSurfaceElevated,
      outlineVariant: _darkBorder,
    );

    return _buildTheme(
      colorScheme: colorScheme,
      macroColors: MacroColors.dark,
      scaffoldBackground: _darkBackground,
      cardColor: _darkCard,
      cardBorderColor: _darkBorder,
      navBarColor: const Color(0xFF14171C),
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required MacroColors macroColors,
    required Color scaffoldBackground,
    required Color cardColor,
    required Color cardBorderColor,
    required Color navBarColor,
  }) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBackground,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: scaffoldBackground,
        foregroundColor: colorScheme.onSurface,
        titleTextStyle: TextStyle(
          color: colorScheme.onSurface,
          fontSize: 22,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: cardBorderColor, width: 1),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: navBarColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        indicatorColor: colorScheme.primary.withValues(alpha: 0.16),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: cardBorderColor,
        thickness: 1,
        space: 1,
      ),
      extensions: <ThemeExtension<dynamic>>[macroColors],
    );
  }
}
