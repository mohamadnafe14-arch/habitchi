import 'package:habitchi/core/constants/hive_box_names.dart';
import 'package:habitchi/features/settings/data/app_settings.dart';
import 'package:habitchi/hive_registrar.g.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:injectable/injectable.dart';

/// Cross-cutting Hive CE bootstrap shared by all features.
@lazySingleton
class HiveInitializer {
  Box<AppSettings>? _box;

  /// Test seam: inject an already-open box without running platform init.
  void useBoxForTesting(Box<AppSettings> box) => _box = box;

  Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapters();
    _box = await Hive.openBox<AppSettings>(HiveBoxNames.settings);
  }

  Box<AppSettings> get settingsBox {
    final box = _box;
    if (box == null) {
      throw StateError('HiveInitializer.init() must complete first.');
    }
    return box;
  }

  Future<void> close() => Hive.close();
}
