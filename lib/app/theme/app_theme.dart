import 'package:habitchi/app/theme/app_palette.dart';
import 'package:habitchi/app/theme/app_typography.dart';
import 'package:material_ui/material_ui.dart';

/// Application themes built from the provisional HABITCHI tokens.
abstract final class AppTheme {
  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(seedColor: AppPalette.primary).copyWith(
      secondary: AppPalette.neonGreen,
      surface: AppPalette.surface,
      error: AppPalette.error,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppPalette.background,
      textTheme: AppTypography.textTheme.apply(bodyColor: scheme.onSurface),
      appBarTheme: const AppBarTheme(centerTitle: true),
    );
  }

  static ThemeData get dark {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppPalette.primary,
          brightness: Brightness.dark,
        ).copyWith(
          secondary: AppPalette.neonGreen,
          surface: AppPalette.darkSurface,
          error: AppPalette.error,
        );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppPalette.darkBackground,
      textTheme: AppTypography.textTheme.apply(bodyColor: scheme.onSurface),
      appBarTheme: const AppBarTheme(centerTitle: true),
    );
  }
}
