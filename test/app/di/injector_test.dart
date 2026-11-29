import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/app/di/injector.dart';
import 'package:habitchi/core/hive/hive_initializer.dart';
import 'package:habitchi/features/settings/data/settings_repository.dart';
import 'package:habitchi/features/settings/data/settings_repository_impl.dart';

void main() {
  setUp(() async {
    await getIt.reset();
    configureDependencies();
  });

  tearDown(() async => getIt.reset());

  test('registers the Hive bootstrap as a singleton', () {
    expect(getIt<HiveInitializer>(), same(getIt<HiveInitializer>()));
  });

  test('binds the settings repository implementation to its contract', () {
    expect(getIt<SettingsRepository>(), isA<SettingsRepositoryImpl>());
  });
}
