import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:habitchi/app/theme/theme_mode_cubit.dart';
import 'package:habitchi/core/errors/failure.dart';
import 'package:habitchi/features/home/presentation/home_page.dart';
import 'package:habitchi/features/settings/data/app_settings.dart';
import 'package:habitchi/features/settings/data/settings_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/pump_app.dart';

class MockSettingsRepository extends Mock implements SettingsRepository {}

void main() {
  testWidgets('shows branded content and the theme selector', (tester) async {
    final settings = MockSettingsRepository();
    when(
      () => settings.read(),
    ).thenAnswer((_) async => Right<Failure, AppSettings>(AppSettings.initial));
    final cubit = ThemeModeCubit(settings);
    await cubit.initialize();

    await pumpTestApp(
      tester,
      BlocProvider<ThemeModeCubit>.value(value: cubit, child: const HomePage()),
    );

    expect(find.text('Welcome to Habitchi'), findsOneWidget);
    expect(find.text('Build habits. Evolve yourself.'), findsOneWidget);
    expect(find.text('Your habit journey starts here'), findsOneWidget);
    expect(find.byType(Card), findsOneWidget);
    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('System'), findsOneWidget);
    expect(find.text('Light'), findsOneWidget);
    expect(find.text('Dark'), findsOneWidget);
  });
}
