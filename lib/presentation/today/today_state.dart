import '../../domain/visits.dart';

class TodayState {
  const TodayState({
    this.day = const VisitDay([], 0),
    this.online = false,
    this.busy = false,
    this.error = false,
    this.loading = false,
  });
  final VisitDay day;
  final bool online, busy, error, loading;
}
