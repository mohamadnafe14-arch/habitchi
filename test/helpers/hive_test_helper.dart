import 'dart:io';

import 'package:habitchi/core/constants/type_ids.dart';
import 'package:habitchi/features/habits/data/habit.dart';
import 'package:habitchi/features/settings/data/app_settings.dart';
import 'package:habitchi/features/tracking/data/habit_completion.dart';
import 'package:hive_ce/hive_ce.dart';

/// Creates an isolated Hive CE directory for tests with idempotent adapters.
Future<Directory> initTestHive() async {
  final dir = await Directory.systemTemp.createTemp('habitchi_test_');
  Hive.init(dir.path);
  if (!Hive.isAdapterRegistered(TypeIds.appSettings)) {
    Hive.registerAdapter(AppSettingsAdapter());
  }
  if (!Hive.isAdapterRegistered(TypeIds.habit)) {
    Hive.registerAdapter(HabitAdapter());
  }
  if (!Hive.isAdapterRegistered(TypeIds.habitCompletion)) {
    Hive.registerAdapter(HabitCompletionAdapter());
  }
  return dir;
}

/// Closes Hive and removes the temporary test directory.
Future<void> closeTestHive(Directory dir) async {
  await Hive.close();
  if (dir.existsSync()) dir.deleteSync(recursive: true);
}
