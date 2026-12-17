import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:assignment_id8/data/database/visit_database.dart';
import 'package:assignment_id8/data/network/visit_api.dart';
import 'package:assignment_id8/data/repositories/visit_repository_impl.dart';
import 'package:assignment_id8/domain/visits.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class FlakyApi implements VisitApi {
  final calls = <String>[];
  @override
  Future<void> put(Visit visit, Uint8List? photo) async {
    calls.add(visit.id);
    if (calls.length == 1) throw const SocketException('offline');
  }
}

void main() {
  sqfliteFfiInit();
  late Directory folder;
  late VisitDatabase db;
  late FlakyApi api;
  late VisitRepository repository;
  Future<void> open() async {
    db = await VisitDatabase.open(databaseFactoryFfi, folder);
    repository = VisitRepositoryImpl(db, api);
  }

  setUp(() async {
    folder = await Directory.systemTemp.createTemp();
    api = FlakyApi();
    await open();
  });
  tearDown(() async {
    await db.close();
    await folder.delete(recursive: true);
  });

  test('large photo bytes survive multiple cursor reads', () async {
    final bytes = Uint8List(3 * 1024 * 1024)..last = 99;
    await repository.log('Shop', Outcome.order, '', bytes);
    final day = await repository.day(DateTime.now());
    final photo = await repository.photo(day.visits.single.id);
    expect(photo!.length, bytes.length);
    expect(photo.last, 99);
  });

  test('damaged legacy file does not block valid visits', () async {
    final legacy = await Directory('${folder.path}/visits').create();
    await File('${legacy.path}/broken.json').writeAsString('{');
    await File('${legacy.path}/ok.json').writeAsString(
      jsonEncode({
        'id': 'ok',
        'shop': 'Shop',
        'note': '',
        'outcome': 'closed',
        'synced': true,
        'time': DateTime.now().toIso8601String(),
      }),
    );
    await db.migrate(legacy);
    await db.migrate(legacy);
    expect((await repository.day(DateTime.now())).visits.single.id, 'ok');
  });
  test('legacy import preserves photos and never resets sync status', () async {
    final legacy = await Directory('${folder.path}/visits').create();
    await File('${legacy.path}/one.json').writeAsString(
      jsonEncode({
        'id': 'one',
        'shop': 'Shop',
        'note': 'note',
        'outcome': 'order',
        'photo': 'one.jpg',
        'synced': false,
        'time': DateTime.now().toUtc().toIso8601String(),
      }),
    );
    await File('${legacy.path}/one.jpg').writeAsBytes([1, 2, 3]);
    await db.migrate(legacy);
    await db.acknowledge('one');
    await db.close();
    await open();
    await db.migrate(legacy);
    final day = await repository.day(DateTime.now());
    expect(day.visits.single.synced, isTrue);
    expect(day.visits.single.hasPhoto, isTrue);
    expect(await repository.photo('one'), [1, 2, 3]);
  });

  test(
    'offline writes persist and only failed visits retry after restart',
    () async {
      await db.insert(
        Visit('older', DateTime(2024, 1, 1), 'Shop', Outcome.closed, 'note'),
        null,
      );
      await db.insert(
        Visit('newer', DateTime(2024, 1, 2), 'Shop', Outcome.closed, 'note'),
        null,
      );
      final day = await repository.day(DateTime(2024, 1, 2));
      expect(day.visits.single.id, 'newer');
      expect(day.pending, 2);
      await repository.syncPending(() => false);
      expect(api.calls, isEmpty);
      await repository.syncPending(() => true);
      await db.close();
      await open();
      expect((await repository.day(DateTime(2024, 1, 2))).pending, 1);
      await repository.syncPending(() => true);
      await repository.syncPending(() => true);
      expect(api.calls, ['older', 'newer', 'older']);
      expect((await repository.day(DateTime.now())).pending, 0);
    },
  );

  test(
    'pending batches advance past failures and load images on demand',
    () async {
      for (var i = 0; i < 51; i++) {
        await repository.log(
          'Shop $i',
          Outcome.order,
          '',
          i == 0 ? Uint8List.fromList([4, 5]) : null,
        );
      }
      await repository.syncPending(() => true);
      expect(api.calls.toSet(), hasLength(51));
      expect(await repository.photo(api.calls.first), [4, 5]);
      expect((await repository.day(DateTime.now())).pending, 1);
    },
  );
}
