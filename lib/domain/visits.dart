import 'dart:typed_data';

enum Outcome { order, followUp, declined, closed }

class Visit {
  const Visit(
    this.id,
    this.time,
    this.shop,
    this.outcome,
    this.note, {
    this.hasPhoto = false,
    this.synced = false,
  });
  final String id, shop, note;
  final DateTime time;
  final Outcome outcome;
  final bool hasPhoto, synced;
}

class VisitDay {
  const VisitDay(this.visits, this.pending);
  final List<Visit> visits;
  final int pending;
}

abstract interface class VisitRepository {
  Future<VisitDay> day(DateTime date);
  Future<void> log(String shop, Outcome outcome, String note, Uint8List? photo);
  Future<Uint8List?> photo(String id);
  Future<void> syncPending(bool Function() canContinue);
}

abstract interface class Connection {
  Future<bool> get online;
  Stream<bool> get changes;
}

typedef CapturePhoto = Future<Uint8List?> Function();
