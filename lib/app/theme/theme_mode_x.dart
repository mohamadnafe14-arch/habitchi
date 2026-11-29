import 'package:habitchi/app/theme/theme_mode_state.dart';
import 'package:material_ui/material_ui.dart';

/// Conversion helpers between the persisted index and enum values.
extension AppThemeModeX on AppThemeMode {
  int get indexValue {
    return switch (this) {
      AppThemeMode.system => 0,
      AppThemeMode.light => 1,
      AppThemeMode.dark => 2,
    };
  }

  ThemeMode get flutterMode {
    return switch (this) {
      AppThemeMode.system => ThemeMode.system,
      AppThemeMode.light => ThemeMode.light,
      AppThemeMode.dark => ThemeMode.dark,
    };
  }
}

AppThemeMode themeModeFromIndex(int index) {
  return switch (index) {
    1 => AppThemeMode.light,
    2 => AppThemeMode.dark,
    _ => AppThemeMode.system,
  };
}
