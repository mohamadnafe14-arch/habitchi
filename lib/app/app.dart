import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:habitchi/app/di/injector.dart';
import 'package:habitchi/app/router/app_router_factory.dart';
import 'package:habitchi/app/theme/app_theme.dart';
import 'package:habitchi/app/theme/theme_mode_cubit.dart';
import 'package:habitchi/app/theme/theme_mode_x.dart';
import 'package:habitchi/features/tracking/presentation/daily_tracking_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// Root widget: composes DI, theming and the single GoRouter instance.
class HabitchiApp extends StatelessWidget {
  const HabitchiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ThemeModeCubit>(),
      child: BlocProvider(
        create: (_) => getIt<DailyTrackingCubit>(),
        child: const HabitchiAppView(),
      ),
    );
  }
}

class HabitchiAppView extends StatefulWidget {
  const HabitchiAppView({super.key});

  @override
  State<HabitchiAppView> createState() => _HabitchiAppViewState();
}

class _HabitchiAppViewState extends State<HabitchiAppView> {
  late final GoRouter _router = createAppRouter();

  @override
  void initState() {
    super.initState();
    unawaited(context.read<ThemeModeCubit>().initialize());
  }

  @override
  Widget build(BuildContext context) {
    final mode = context.select(
      (ThemeModeCubit cubit) => cubit.state.mode.flutterMode,
    );
    return MaterialApp.router(
      title: 'Habitchi',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: mode,
      routerConfig: _router,
    );
  }
}
