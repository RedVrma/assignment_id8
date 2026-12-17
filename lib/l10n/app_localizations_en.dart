// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Fieldlog';

  @override
  String get logVisit => 'Log visit';

  @override
  String get checking => 'Checking…';

  @override
  String get offline => 'Offline';

  @override
  String get syncing => 'Syncing…';

  @override
  String get retrySync => 'Retry sync';

  @override
  String get syncedAll => 'All synced';

  @override
  String todayTitle(int count) {
    return 'Today\'s visits ($count)';
  }

  @override
  String get readError => 'Could not read visits. Tap to retry.';

  @override
  String pendingCount(int count) {
    return '$count pending · Saved on this phone';
  }

  @override
  String get emptyTitle => 'No visits yet';

  @override
  String get emptyHint =>
      'Log your first shop visit today.\nYou can save visits offline.';

  @override
  String get synced => 'Synced';

  @override
  String get pending => 'Pending';

  @override
  String get shopName => 'Shop name';

  @override
  String get shopHint => 'Enter shop name';

  @override
  String get outcome => 'Outcome';

  @override
  String get order => 'Order placed';

  @override
  String get followUp => 'Follow up';

  @override
  String get declined => 'No order';

  @override
  String get closed => 'Shop closed';

  @override
  String get note => 'Note (optional)';

  @override
  String get noteHint => 'What happened during the visit?';

  @override
  String get addPhoto => 'Add storefront photo';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get saveVisit => 'Save visit';

  @override
  String get localSave => 'Saved on this phone, even offline';

  @override
  String get cameraError => 'Camera unavailable. Check camera permission.';

  @override
  String get shopError => 'Enter a shop name.';

  @override
  String get outcomeError => 'Choose an outcome.';

  @override
  String get saveError => 'Could not save. Check free space and try again.';
}
