import 'dart:typed_data';
import 'package:uuid/uuid.dart';
import '../../domain/visits.dart';
import '../database/visit_database.dart';
import '../network/visit_api.dart';

class VisitRepositoryImpl implements VisitRepository {
  VisitRepositoryImpl(this._database, this._api);
  final VisitDatabase _database;
  final VisitApi _api;
  bool _syncing = false;
  @override
  Future<VisitDay> day(DateTime date) => _database.day(date);
  @override
  Future<Uint8List?> photo(String id) => _database.photo(id);
  @override
  Future<void> log(
    String shop,
    Outcome outcome,
    String note,
    Uint8List? photo,
  ) => _database.insert(
    Visit(const Uuid().v4(), DateTime.now(), shop, outcome, note),
    photo,
  );

  @override
  Future<void> syncPending(bool Function() canContinue) async {
    if (_syncing) return;
    _syncing = true;
    try {
      await for (final visit in _database.pending()) {
        if (!canContinue()) break;
        final bytes = visit.hasPhoto ? await photo(visit.id) : null;
        try {
          await _api.put(visit, bytes).timeout(const Duration(seconds: 10));
        } on Exception {
          // Keep this row pending and continue with the rest of the batch.
          continue;
        }
        await _database.acknowledge(visit.id);
      }
    } finally {
      _syncing = false;
    }
  }
}
