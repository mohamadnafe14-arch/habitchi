import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:habitchi/features/onboarding/presentation/onboarding_state.dart';
import 'package:habitchi/features/settings/data/settings_repository.dart';
import 'package:injectable/injectable.dart';

/// ViewModel for the first-run onboarding flow.
@injectable
class OnboardingCubit extends Cubit<OnboardingState> {
  OnboardingCubit(this._settings) : super(const OnboardingState());

  final SettingsRepository _settings;

  void setPage(int index) {
    if (index != state.pageIndex) {
      emit(OnboardingState(pageIndex: index));
    }
  }

  Future<void> complete() async {
    final current = _settings.read();
    await _settings.write(current.copyWith(onboardingComplete: true));
    emit(OnboardingState(pageIndex: state.pageIndex, completed: true));
  }
}
