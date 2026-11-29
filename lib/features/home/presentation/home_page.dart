import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:habitchi/app/router/app_route_observer.dart';
import 'package:habitchi/app/theme/widgets/theme_selector.dart';
import 'package:habitchi/features/home/presentation/widgets/daily_home_view.dart';
import 'package:habitchi/features/home/presentation/widgets/home_header.dart';
import 'package:habitchi/features/tracking/presentation/daily_tracking_cubit.dart';
import 'package:habitchi/features/tracking/presentation/daily_tracking_state.dart';
import 'package:material_ui/material_ui.dart';

/// Daily tracking home screen; all mutation state comes from the Cubit.
class HomePage extends StatefulWidget {
  const HomePage({super.key, this.routeObserver});

  final RouteObserver<PageRoute<void>>? routeObserver;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with WidgetsBindingObserver, RouteAware {
  PageRoute<void>? _route;
  bool _active = true;

  RouteObserver<PageRoute<void>> get _observer =>
      widget.routeObserver ?? appRouteObserver;

  DailyTrackingCubit get _cubit => context.read<DailyTrackingCubit>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_cubit.start());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute<void> && route != _route) {
      _observer.unsubscribe(this);
      _route = route;
      _observer.subscribe(this, route);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _active && mounted) {
      unawaited(_cubit.resume());
    }
  }

  @override
  void didPush() => _active = true;

  @override
  void didPushNext() => _active = false;

  @override
  void didPop() => _active = false;

  @override
  void didPopNext() {
    _active = true;
    if (mounted) unawaited(_cubit.resume());
  }

  @override
  void dispose() {
    _observer.unsubscribe(this);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const HomeHeader(),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: BlocBuilder<DailyTrackingCubit, DailyTrackingState>(
                  builder: (context, state) => DailyHomeView(
                    state: state,
                    onRetry: () => context.read<DailyTrackingCubit>().refresh(),
                    onComplete: (id) =>
                        context.read<DailyTrackingCubit>().complete(id),
                    onUndo: (id) => context.read<DailyTrackingCubit>().undo(id),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: ThemeSelector(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
