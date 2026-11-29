import 'package:flutter/widgets.dart';
import 'package:habitchi/app/app.dart';
import 'package:habitchi/app/bootstrap/app_initializer.dart';
import 'package:habitchi/app/di/injector.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  configureDependencies();
  await getIt<AppInitializer>().init();
  runApp(const HabitchiApp());
}
