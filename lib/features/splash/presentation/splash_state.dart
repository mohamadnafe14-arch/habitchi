class SplashState {
  const SplashState({this.ready = false, this.onboardingComplete = false});

  final bool ready;
  final bool onboardingComplete;

  @override
  bool operator ==(Object other) {
    return other is SplashState &&
        other.ready == ready &&
        other.onboardingComplete == onboardingComplete;
  }

  @override
  int get hashCode => Object.hash(ready, onboardingComplete);
}
