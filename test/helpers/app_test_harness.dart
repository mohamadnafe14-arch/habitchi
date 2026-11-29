import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:habitchi/app/bootstrap/app_initializer.dart';
import 'package:habitchi/app/di/injector.dart';
import 'package:habitchi/core/errors/failure.dart';
import 'package:habitchi/core/errors/storage_failure.dart';
import 'package:habitchi/core/result/result.dart';
import 'package:habitchi/features/settings/data/app_settings.dart';
import 'package:habitchi/features/settings/data/settings_repository.dart';
import 'package:habitchi/features/settings/data/settings_repository_impl.dart';
import 'package:habitchi/features/splash/presentation/splash_cubit.dart';
import 'package:hive_ce/hive_ce.dart';

class PassingAppInitializer implements AppInitializer {
  @override
  Future<Result<void>> init() async => const Right<Failure, void>(null);
}

class SequenceAppInitializer implements AppInitializer {
  SequenceAppInitializer(this.results);

  final List<Result<void>> results;
  int callCount = 0;

  @override
  Future<Result<void>> init() async => results[callCount++];
}

class FailingOnceSettingsRepository implements SettingsRepository {
  FailingOnceSettingsRepository() : _stored = AppSettings.initial;

  AppSettings _stored;
  bool _failed = false;

  @override
  Future<Result<AppSettings>> read() async =>
      Right<Failure, AppSettings>(_stored);

  @override
  Future<Result<void>> write(AppSettings settings) async {
    if (!_failed) {
      _failed = true;
      return Left<Failure, void>(
        const StorageFailure(
          'Settings could not be saved.',
          operation: 'write',
        ),
      );
    }
    _stored = settings;
    return const Right<Failure, void>(null);
  }
}

Future<void> configureTestApp(
  Box<AppSettings> box, {
  AppInitializer? initializer,
  SettingsRepository? repository,
}) async {
  await getIt.reset();
  configureDependencies();
  (getIt<SettingsRepository>() as SettingsRepositoryImpl).useBoxForTesting(box);
  if (repository != null) {
    await getIt.unregister<SettingsRepository>();
    getIt.registerSingleton<SettingsRepository>(repository);
  }
  await getIt.unregister<AppInitializer>();
  getIt.registerSingleton<AppInitializer>(
    initializer ?? PassingAppInitializer(),
  );
}

Future<void> settleSplash(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(minimumSplashDuration + const Duration(milliseconds: 100));
  await tester.pumpAndSettle();
}
