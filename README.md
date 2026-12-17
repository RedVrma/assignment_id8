# Fieldlog

A two-screen Flutter app for logging shop visits on Android and iOS. [Watch the offline demo](docs/fieldlog.gif) captured from a phone-sized Flutter widget test with simulated connectivity.

## Run

Use Flutter with Dart 3.12.2 or a compatible Dart 3 release and a configured Android or iOS device.

```sh
flutter pub get
flutter run
```

## Try it offline

1. Disable Wi-Fi and mobile data. Tap **Log visit**, enter a shop name and choose an outcome. Add a note or storefront photo if useful.
2. Tap **Save visit**. Confirm the visit appears as **Pending**. Close and reopen the app while offline.
3. Restore connectivity. The badge changes to **Synced** when the local stub acknowledges the visit. Pull down or tap the status button to retry manually.

Today’s list uses the phone’s local date, newest first. The pending count includes earlier days because those visits still need to sync.

## Architecture

[main.dart](lib/main.dart) wires the concrete implementations into [Fieldlog](lib/app.dart). The two screens depend only on domain contracts, Flutter and shared presentation resources.

| Layer | Responsibility |
| --- | --- |
| [Presentation](lib/presentation) | Each screen has one view, one Cubit and one state. The form emits validation codes for the view to translate. |
| [Domain](lib/domain) | Pure Dart visit entities, repository and connectivity contracts, photo capture callback and refresh use case. |
| [Repositories](lib/data/repositories) | Save visits locally, upload pending records and persist acknowledgements. |
| [Database](lib/data/database) | SQLite schema, transactions, date queries, photo storage and import from the earlier JSON format. |
| [Network](lib/data/network) | Device connectivity and a simulated upload endpoint. |

Edit [app_en.arb](lib/l10n/app_en.arb) for screen text and run `flutter gen-l10n` to regenerate translations. English is currently the only locale. The palette and Material theme live in [app_theme.dart](lib/theme/app_theme.dart).

## Offline storage and retry

The app stores `visits.db` in its private application support directory. A single SQLite transaction saves a visit and its optional photo. The form closes after commit. The list queries an indexed local-day range and loads photo bytes separately for visible thumbnails.

The first launch imports existing JSON visits and photos, preserving IDs and sync flags. Original files remain on disk. If an old record is unreadable, the app retries the import next launch and skips IDs already imported.

Pending rows are the retry queue. The repository reads 50 at a time, reuses each UUID on retry and marks a row synced only after acknowledgement. Failures remain pending. Sync runs on startup, resume, save, connectivity changes, manual refresh and every 20 seconds while the app is active and idle.

The stub simulates acknowledgement when a network interface is available. It provides no remote backup or internet reachability check. Clearing app data removes the local history. A real implementation of `VisitApi` should deduplicate requests by visit ID.

## Verify

```sh
flutter analyze
flutter test
```

The database tests use real SQLite through FFI in a temporary directory. They cover migration, damaged files, large photos, date filtering, restart, failure and batched retry. The widget test injects domain fakes to exercise offline entry and reconnection.
