/// User-selectable theme preference.
enum AppThemeMode { system, light, dark }

class ThemeModeState {
  const ThemeModeState(this.mode);

  final AppThemeMode mode;

  @override
  bool operator ==(Object other) =>
      other is ThemeModeState && other.mode == mode;

  @override
  int get hashCode => mode.hashCode;
}
