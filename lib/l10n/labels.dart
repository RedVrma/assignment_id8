import '../domain/visits.dart';
import 'app_localizations.dart';

extension OutcomeLabel on AppLocalizations {
  String outcomeLabel(Outcome value) => switch (value) {
    Outcome.order => order,
    Outcome.followUp => followUp,
    Outcome.declined => declined,
    Outcome.closed => closed,
  };
}
