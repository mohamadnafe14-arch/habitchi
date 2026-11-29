import 'package:habitchi/hive_registrar.g.dart';
import 'package:hive_ce/hive_ce.dart';

/// Registers the generated Hive adapter set at most once per process.
abstract final class HiveAdapterRegistrar {
  static bool _registered = false;

  static void registerAdapters() {
    if (_registered) return;
    Hive.registerAdapters();
    _registered = true;
  }
}
