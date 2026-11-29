import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:habitchi/core/errors/failure.dart';
import 'package:habitchi/core/errors/storage_failure.dart';
import 'package:habitchi/core/result/result.dart';
import 'package:habitchi/features/settings/data/app_settings.dart';

import '../../helpers/app_test_harness.dart';
import '../../helpers/splash_test_harness.dart';

void main() {
  const startupMessage = 'Startup storage failed.';
  const settingsMessage = 'Settings could not be loaded.';

  testWidgets('splash startup failure shows error and retry reaches home', (
    tester,
  ) async {
    final initializer = SequenceAppInitializer(<Result<void>>[
      Left<Failure, void>(const StorageFailure(startupMessage)),
      const Right<Failure, void>(null),
    ]);
    final settings = SequenceSettingsRepository(
      AppSettings.initial.copyWith(onboardingComplete: true),
    );

    await tester.pumpWidget(
      buildSplashFlowApp(initializer: initializer, settings: settings),
    );
    await tester.pumpAndSettle();

    expect(find.text('Unable to start Habitchi'), findsOneWidget);
    expect(find.text(startupMessage), findsOneWidget);
    expect(initializer.callCount, 1);

    await tester.tap(find.text('Retry'));
    await settleSplash(tester);

    expect(initializer.callCount, 2);
    expect(find.text('Unable to start Habitchi'), findsNothing);
    expect(find.text('Welcome to Habitchi'), findsOneWidget);
  });

  testWidgets(
    'splash settings failure shows error and retry reaches onboarding',
    (tester) async {
      final initializer = PassingAppInitializer();
      final settings = SequenceSettingsRepository(
        AppSettings.initial,
        <Result<AppSettings>>[
          Left<Failure, AppSettings>(const StorageFailure(settingsMessage)),
        ],
      );

      await tester.pumpWidget(
        buildSplashFlowApp(initializer: initializer, settings: settings),
      );
      await settleSplash(tester);

      expect(find.text('Unable to start Habitchi'), findsOneWidget);
      expect(find.text(settingsMessage), findsOneWidget);
      expect(settings.readCount, 1);

      await tester.tap(find.text('Retry'));
      await settleSplash(tester);

      expect(settings.readCount, greaterThanOrEqualTo(2));
      expect(find.text('Unable to start Habitchi'), findsNothing);
      expect(find.text('Build habits'), findsOneWidget);
    },
  );
}
