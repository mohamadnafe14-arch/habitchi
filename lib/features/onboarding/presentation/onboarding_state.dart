class OnboardingState {
  const OnboardingState({this.pageIndex = 0, this.completed = false});

  final int pageIndex;
  final bool completed;

  @override
  bool operator ==(Object other) {
    return other is OnboardingState &&
        other.pageIndex == pageIndex &&
        other.completed == completed;
  }

  @override
  int get hashCode => Object.hash(pageIndex, completed);
}
