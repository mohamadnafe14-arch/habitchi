import 'dart:io';

import 'package:habitchi/core/constants/type_ids.dart';
import 'package:habitchi/hive_registrar.g.dart';
import 'package:hive_ce/hive_ce.dart';

/// Creates an isolated Hive CE directory for tests.
Future<Directory> initTestHive() async {
  final dir = await Directory.systemTemp.createTemp('habitchi_test_');
  Hive.init(dir.path);
  if (!Hive.isAdapterRegistered(TypeIds.appSettings)) {
    Hive.registerAdapters();
  }
  return dir;
}

/// Closes Hive and removes the temporary test directory.
Future<void> closeTestHive(Directory dir) async {
  await Hive.close();
  if (dir.existsSync()) dir.deleteSync(recursive: true);
}
