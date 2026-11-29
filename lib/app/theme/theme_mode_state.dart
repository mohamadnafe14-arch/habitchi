/// User-selectable theme preference.
enum AppThemeMode { system, light, dark }

/// Lifecycle of a theme preference operation.
enum ThemeStatus { loading, ready, saving, failure }

class ThemeModeState {
  const ThemeModeState(
    this.mode, {
    this.status = ThemeStatus.ready,
    this.errorMessage,
  });

  final AppThemeMode mode;
  final ThemeStatus status;
  final String? errorMessage;

  ThemeModeState copyWith({
    AppThemeMode? mode,
    ThemeStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ThemeModeState(
      mode ?? this.mode,
      status: status ?? this.status,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ThemeModeState &&
        other.mode == mode &&
        other.status == status &&
        other.errorMessage == errorMessage;
  }

  @override
  int get hashCode => Object.hash(mode, status, errorMessage);
}
