import 'package:material_ui/material_ui.dart';

/// Semantic colors for energy and macronutrients that adapt cleanly
/// to both light and dark Material 3 themes.
@immutable
class MacroColors extends ThemeExtension<MacroColors> {
  const MacroColors({
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
  });

  final Color calories;
  final Color protein;
  final Color carbs;
  final Color fats;

  /// High-contrast semantic palette for light surfaces.
  static const MacroColors light = MacroColors(
    calories: Color(0xFF047857),
    protein: Color(0xFFBE123C),
    carbs: Color(0xFF1D4ED8),
    fats: Color(0xFFB45309),
  );

  /// Luminous, legible semantic palette for dark surfaces.
  static const MacroColors dark = MacroColors(
    calories: Color(0xFF34D399),
    protein: Color(0xFFFB7185),
    carbs: Color(0xFF60A5FA),
    fats: Color(0xFFFBBF24),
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
  }) {
    return MacroColors(
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fats: fats ?? this.fats,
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
    );
  }
}

/// Centralized Material 3 light and dark theme configuration for MacroLab.
abstract final class AppTheme {
  static const Color _seedColor = Color(0xFF0D9488);

  static ThemeData get lightTheme {
    final ColorScheme colorScheme = ColorScheme.fromSeed(
      seedColor: _seedColor,
      brightness: Brightness.light,
    );
    return _buildTheme(
      colorScheme: colorScheme,
      macroColors: MacroColors.light,
    );
  }

  static ThemeData get darkTheme {
    final ColorScheme colorScheme = ColorScheme.fromSeed(
      seedColor: _seedColor,
      brightness: Brightness.dark,
    );
    return _buildTheme(
      colorScheme: colorScheme,
      macroColors: MacroColors.dark,
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required MacroColors macroColors,
  }) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: colorScheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        indicatorColor: colorScheme.secondaryContainer,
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
      extensions: <ThemeExtension<dynamic>>[macroColors],
    );
  }
}
