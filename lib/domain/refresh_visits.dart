import 'visits.dart';

typedef VisitUpdate = ({VisitDay day, bool online, bool syncing});

class RefreshVisits {
  RefreshVisits(this._repository, this._connection);
  final VisitRepository _repository;
  final Connection _connection;
  bool _online = false;

  Stream<bool> get changes =>
      _connection.changes.map((value) => _online = value);

  Stream<VisitUpdate> call(bool Function() active) async* {
    final day = await _repository.day(DateTime.now());
    yield (day: day, online: _online, syncing: false);
    try {
      _online = await _connection.online.timeout(const Duration(seconds: 3));
    } on Exception {
      _online = false;
    }
    if (!active()) return;
    final syncing = _online && day.pending > 0;
    yield (day: day, online: _online, syncing: syncing);
    if (syncing) {
      await _repository.syncPending(() => active() && _online);
      if (active()) {
        yield (
          day: await _repository.day(DateTime.now()),
          online: _online,
          syncing: false,
        );
      }
    }
  }
}
