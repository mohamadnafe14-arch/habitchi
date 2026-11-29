import 'package:flutter/widgets.dart';
import 'package:habitchi/app/bootstrap/app_initializer.dart';
import 'package:habitchi/app/bootstrap/app_startup.dart';
import 'package:habitchi/app/di/injector.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  configureDependencies();
  await startApplication(getIt<AppInitializer>(), runApp);
}
