import 'package:habitchi/core/hive/hive_initializer.dart';
import 'package:injectable/injectable.dart';

/// Runs asynchronous startup work before the router is created.
@injectable
class AppInitializer {
  AppInitializer(this._hive);

  final HiveInitializer _hive;

  Future<void> init() => _hive.init();
}
