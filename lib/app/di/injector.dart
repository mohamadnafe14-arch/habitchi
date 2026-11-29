import 'package:get_it/get_it.dart';
import 'package:habitchi/app/di/injector.config.dart';
import 'package:injectable/injectable.dart';

/// Global service locator, configured only at the composition root.
final GetIt getIt = GetIt.instance;

@InjectableInit()
void configureDependencies() => getIt.init();
