import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:habitchi/core/errors/unexpected_failure.dart';
import 'package:habitchi/features/onboarding/presentation/onboarding_state.dart';
import 'package:habitchi/features/onboarding/presentation/onboarding_steps.dart';
import 'package:habitchi/features/settings/data/app_settings.dart';
import 'package:habitchi/features/settings/data/settings_repository.dart';
import 'package:injectable/injectable.dart';

/// ViewModel for the first-run onboarding flow.
@injectable
class OnboardingCubit extends Cubit<OnboardingState> {
  OnboardingCubit(this._settings) : super(const OnboardingState());

  final SettingsRepository _settings;

  void setPage(int index) {
    if (index < 0 || index >= onboardingSteps.length) return;
    if (index != state.pageIndex) {
      emit(state.copyWith(pageIndex: index));
    }
  }

  Future<void> complete() async {
    if (state.status == OnboardingStatus.saving) return;
    emit(state.copyWith(status: OnboardingStatus.saving, clearError: true));
    try {
      final result = await _settings.read();
      final current = result.fold<AppSettings?>((failure) {
        emit(
          state.copyWith(
            status: OnboardingStatus.failure,
            errorMessage: failure.message,
          ),
        );
        return null;
      }, (settings) => settings);
      if (current == null) return;

      final write = await _settings.write(
        current.copyWith(onboardingComplete: true),
      );
      write.fold(
        (failure) => emit(
          state.copyWith(
            status: OnboardingStatus.failure,
            errorMessage: failure.message,
          ),
        ),
        (_) => emit(state.copyWith(completed: true)),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: OnboardingStatus.failure,
          errorMessage: UnexpectedFailure(
            'Onboarding could not be completed.',
            cause: error,
          ).message,
        ),
      );
    }
  }
}
