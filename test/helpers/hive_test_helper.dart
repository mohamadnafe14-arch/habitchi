import 'dart:io';

import 'package:habitchi/core/hive/hive_adapter_registrar.dart';
import 'package:hive_ce/hive_ce.dart';

/// Creates an isolated Hive CE directory with generated adapters by default.
Future<Directory> initTestHive({bool registerAdapters = true}) async {
  final dir = await Directory.systemTemp.createTemp('habitchi_test_');
  Hive.init(dir.path);
  if (registerAdapters) HiveAdapterRegistrar.registerAdapters();
  return dir;
}

/// Closes Hive and removes the temporary test directory.
Future<void> closeTestHive(Directory dir) async {
  await Hive.close();
  if (dir.existsSync()) dir.deleteSync(recursive: true);
}
