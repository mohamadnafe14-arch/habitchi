import 'package:habitchi/app/app.dart';
import 'package:habitchi/app/bootstrap/app_initializer.dart';
import 'package:habitchi/core/errors/unexpected_failure.dart';
import 'package:habitchi/shared/widgets/error_retry_view.dart';
import 'package:material_ui/material_ui.dart';

/// Starts the app, showing a recoverable error view if Hive cannot initialize.
Future<void> startApplication(
  AppInitializer initializer,
  void Function(Widget app) launch,
) async {
  Future<void> start() async {
    try {
      final result = await initializer.init();
      result.fold(
        (failure) =>
            launch(StartupFailureApp(message: failure.message, onRetry: start)),
        (_) => launch(const HabitchiApp()),
      );
    } catch (error) {
      launch(
        StartupFailureApp(
          message: UnexpectedFailure(
            'The app could not start.',
            cause: error,
          ).message,
          onRetry: start,
        ),
      );
    }
  }

  await start();
}

/// Minimal root shown before dependency-backed UI is safe to use.
class StartupFailureApp extends StatelessWidget {
  const StartupFailureApp({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: ErrorRetryView(
        title: 'Unable to start Habitchi',
        message: message,
        onRetry: onRetry,
      ),
    );
  }
}
