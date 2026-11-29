import 'dart:async';

import 'package:habitchi/features/tracking/data/local_date_keys.dart';
import 'package:habitchi/features/tracking/data/today_provider.dart';
import 'package:habitchi/features/tracking/presentation/local_midnight.dart';

/// Owns ordinary refresh coalescing, generations, and local midnight timing.
class DailyTrackingRefreshCoordinator {
  DailyTrackingRefreshCoordinator(this._today, this._refresh);

  final TodayProvider _today;
  final Future<void> Function(
    int generation,
    String dateKey,
    bool authoritative,
  )
  _refresh;

  Timer? _timer;
  int _generation = 0;
  Future<void>? _ordinary;
  String? _ordinaryDateKey;
  int? _ordinaryGeneration;
  bool _closed = false;

  Future<void> start() async {
    _schedule();
    await refresh();
  }

  Future<void> resume() async {
    _schedule();
    await refresh();
  }

  Future<void> refresh() {
    if (_closed) return Future<void>.value();
    final dateKey = LocalDateKeys.from(_today.now());
    final existing = _ordinary;
    if (existing != null &&
        _ordinaryDateKey == dateKey &&
        _ordinaryGeneration == _generation) {
      return existing;
    }
    final generation = ++_generation;
    final future = _refresh(generation, dateKey, false);
    _ordinary = future;
    _ordinaryDateKey = dateKey;
    _ordinaryGeneration = generation;
    return future.whenComplete(() {
      if (identical(_ordinary, future)) {
        _ordinary = null;
        _ordinaryDateKey = null;
        _ordinaryGeneration = null;
      }
    });
  }

  Future<void> authoritative() {
    if (_closed) return Future<void>.value();
    final generation = ++_generation;
    return _refresh(generation, LocalDateKeys.from(_today.now()), true);
  }

  bool isStale(int generation) => generation != _generation;

  void close() {
    _closed = true;
    _timer?.cancel();
  }

  void _schedule() {
    if (_closed) return;
    _timer?.cancel();
    _timer = Timer(LocalMidnight.durationFrom(_today.now()), _onMidnight);
  }

  Future<void> _onMidnight() async {
    if (_closed) return;
    await refresh();
    _schedule();
  }
}
