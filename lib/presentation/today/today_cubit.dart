import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/refresh_visits.dart';
import 'today_state.dart';

class TodayCubit extends Cubit<TodayState> {
  TodayCubit(this._refresh) : super(const TodayState(loading: true)) {
    _changes = _refresh.changes.listen(
      (_) => refresh(),
      onError: (_) => refresh(),
    );
    _timer = Timer.periodic(const Duration(seconds: 20), (_) {
      if (!_running) refresh();
    });
    refresh();
  }
  final RefreshVisits _refresh;
  late final Timer _timer;
  late final StreamSubscription<bool> _changes;
  bool _running = false, _again = false;

  Future<void> refresh() async {
    if (isClosed) return;
    if (_running) {
      _again = true;
      return;
    }
    _running = true;
    try {
      await for (final update in _refresh(() => !isClosed && !_again)) {
        if (isClosed) return;
        emit(
          TodayState(
            day: update.day,
            online: update.online,
            busy: update.syncing,
          ),
        );
      }
    } on Exception {
      if (!isClosed) {
        emit(TodayState(day: state.day, online: state.online, error: true));
      }
    } finally {
      _running = false;
      if (_again) {
        _again = false;
        unawaited(refresh());
      }
    }
  }

  @override
  Future<void> close() {
    _timer.cancel();
    _changes.cancel();
    return super.close();
  }
}
