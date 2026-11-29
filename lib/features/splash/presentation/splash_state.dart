/// Lifecycle of application startup.
enum SplashStatus { loading, ready, failure }

class SplashState {
  const SplashState({
    this.status = SplashStatus.loading,
    this.onboardingComplete = false,
    this.errorMessage,
  });

  final SplashStatus status;
  final bool onboardingComplete;
  final String? errorMessage;

  SplashState copyWith({
    SplashStatus? status,
    bool? onboardingComplete,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SplashState(
      status: status ?? this.status,
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SplashState &&
        other.status == status &&
        other.onboardingComplete == onboardingComplete &&
        other.errorMessage == errorMessage;
  }

  @override
  int get hashCode => Object.hash(status, onboardingComplete, errorMessage);
}
