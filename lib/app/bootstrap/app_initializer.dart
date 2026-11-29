import 'package:habitchi/core/hive/hive_initializer.dart';
import 'package:injectable/injectable.dart';

/// Runs asynchronous startup work exactly once before the router is used.
@lazySingleton
class AppInitializer {
  AppInitializer(this._hive);

  final HiveInitializer _hive;
  Future<void>? _initialization;

  Future<void> init() {
    return _initialization ??= _hive.init();
  }
}
