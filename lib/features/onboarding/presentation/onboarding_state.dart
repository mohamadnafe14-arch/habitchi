/// Lifecycle of the onboarding completion operation.
enum OnboardingStatus { editing, saving, failure }

class OnboardingState {
  const OnboardingState({
    this.pageIndex = 0,
    this.completed = false,
    this.status = OnboardingStatus.editing,
    this.errorMessage,
  });

  final int pageIndex;
  final bool completed;
  final OnboardingStatus status;
  final String? errorMessage;

  OnboardingState copyWith({
    int? pageIndex,
    bool? completed,
    OnboardingStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) {
    return OnboardingState(
      pageIndex: pageIndex ?? this.pageIndex,
      completed: completed ?? this.completed,
      status: status ?? this.status,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is OnboardingState &&
        other.pageIndex == pageIndex &&
        other.completed == completed &&
        other.status == status &&
        other.errorMessage == errorMessage;
  }

  @override
  int get hashCode => Object.hash(pageIndex, completed, status, errorMessage);
}
