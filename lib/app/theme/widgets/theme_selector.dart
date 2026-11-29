import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:habitchi/app/theme/theme_mode_cubit.dart';
import 'package:habitchi/app/theme/theme_mode_state.dart';
import 'package:habitchi/shared/widgets/inline_error_retry.dart';
import 'package:material_ui/material_ui.dart';

/// Minimal M0 theme control embedded in the home placeholder.
class ThemeSelector extends StatelessWidget {
  const ThemeSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeModeCubit, ThemeModeState>(
      builder: (context, state) {
        final cubit = context.read<ThemeModeCubit>();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text(
              'Appearance',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            SegmentedButton<AppThemeMode>(
              segments: const <ButtonSegment<AppThemeMode>>[
                ButtonSegment(
                  value: AppThemeMode.system,
                  label: Text('System'),
                  icon: Icon(Icons.brightness_auto),
                ),
                ButtonSegment(
                  value: AppThemeMode.light,
                  label: Text('Light'),
                  icon: Icon(Icons.light_mode_outlined),
                ),
                ButtonSegment(
                  value: AppThemeMode.dark,
                  label: Text('Dark'),
                  icon: Icon(Icons.dark_mode_outlined),
                ),
              ],
              selected: <AppThemeMode>{state.mode},
              onSelectionChanged:
                  state.status == ThemeStatus.loading ||
                      state.status == ThemeStatus.saving
                  ? null
                  : (selection) {
                      if (selection.isEmpty) return;
                      unawaited(cubit.setMode(selection.first));
                    },
            ),
            if (state.status == ThemeStatus.failure)
              InlineErrorRetry(
                message: state.errorMessage ?? 'Could not save the theme.',
                onRetry: () => cubit.setMode(state.mode),
              ),
          ],
        );
      },
    );
  }
}
