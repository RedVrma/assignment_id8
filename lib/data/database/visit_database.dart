import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:sqflite/sqflite.dart';
import '../../domain/visits.dart';

class VisitDatabase {
  VisitDatabase(this._db);
  final Database _db;

  static Future<VisitDatabase> open(
    DatabaseFactory factory,
    Directory directory,
  ) async {
    await directory.create(recursive: true);
    final db = await factory.openDatabase(
      '${directory.path}/visits.db',
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) async {
          await db.execute(
            '''CREATE TABLE visits (
          sequence INTEGER PRIMARY KEY, id TEXT UNIQUE NOT NULL,
          visited INTEGER NOT NULL, shop TEXT NOT NULL, outcome TEXT NOT NULL,
          note TEXT NOT NULL, hasPhoto INTEGER NOT NULL, synced INTEGER NOT NULL)''',
          );
          await db.execute('CREATE INDEX visits_time ON visits(visited DESC)');
          await db.execute(
            'CREATE INDEX visits_pending ON visits(synced, sequence)',
          );
          await db.execute(
            'CREATE TABLE photos (id TEXT PRIMARY KEY, bytes BLOB NOT NULL)',
          );
          await db.execute(
            'CREATE TABLE metadata (legacyImported INTEGER PRIMARY KEY)',
          );
        },
      ),
    );
    return VisitDatabase(db);
  }

  // Run once. Keep legacy files intact and never overwrite a newer acknowledgement.
  Future<void> migrate(Directory legacy) async {
    if ((await _db.query('metadata', limit: 1)).isNotEmpty) return;
    var complete = true;
    if (await legacy.exists()) {
      await for (final file in legacy.list()) {
        if (file is! File || !file.path.endsWith('.json')) continue;
        final data = await _readLegacy(file, legacy);
        if (data == null) {
          // Retain unreadable source files and try them again at next launch.
          complete = false;
          continue;
        }
        await insert(data.visit, data.bytes, ignoreDuplicate: true);
      }
    }
    if (!complete) return;
    await _db.insert('metadata', {'legacyImported': 1});
  }

  Future<({Visit visit, Uint8List? bytes})?> _readLegacy(
    File file,
    Directory legacy,
  ) async {
    try {
      final row = jsonDecode(await file.readAsString());
      if (row case {
        'id': String id,
        'time': String time,
        'shop': String shop,
        'outcome': String outcome,
        'note': String note,
        'synced': bool synced,
      }) {
        final name = row['photo'];
        if (name != null && name != '$id.jpg') return null;
        if (id.contains('/') || id.contains('\\')) return null;
        final bytes = name == null
            ? null
            : await File('${legacy.path}/$name').readAsBytes();
        final date = DateTime.tryParse(time);
        final result = Outcome.values.asNameMap()[outcome];
        if (date == null || result == null) return null;
        return (
          visit: Visit(id, date, shop, result, note, synced: synced),
          bytes: bytes,
        );
      }
    } on FormatException {
      return null;
    } on FileSystemException {
      return null;
    }
    return null;
  }

  Future<void> insert(
    Visit visit,
    Uint8List? bytes, {
    bool ignoreDuplicate = false,
  }) => _db.transaction((tx) async {
    if (ignoreDuplicate &&
        (await tx.query(
          'visits',
          columns: ['id'],
          where: 'id = ?',
          whereArgs: [visit.id],
        )).isNotEmpty) {
      return;
    }
    await tx.insert('visits', {
      'id': visit.id,
      'visited': visit.time.microsecondsSinceEpoch,
      'shop': visit.shop,
      'outcome': visit.outcome.name,
      'note': visit.note,
      'synced': visit.synced ? 1 : 0,
      'hasPhoto': bytes == null ? 0 : 1,
    });
    if (bytes != null) {
      await tx.insert('photos', {'id': visit.id, 'bytes': bytes});
    }
  });

  Visit _decode(Map<String, Object?> row) => Visit(
    row['id'] as String,
    DateTime.fromMicrosecondsSinceEpoch(row['visited'] as int),
    row['shop'] as String,
    Outcome.values.byName(row['outcome'] as String),
    row['note'] as String,
    hasPhoto: row['hasPhoto'] == 1,
    synced: row['synced'] == 1,
  );

  Future<VisitDay> day(DateTime date) => _db.transaction((tx) async {
    final start = DateTime(date.year, date.month, date.day);
    final end = DateTime(date.year, date.month, date.day + 1);
    final rows = await tx.query(
      'visits',
      where: 'visited >= ? AND visited < ?',
      whereArgs: [start.microsecondsSinceEpoch, end.microsecondsSinceEpoch],
      orderBy: 'visited DESC',
    );
    final count = Sqflite.firstIntValue(
      await tx.rawQuery('SELECT count(*) FROM visits WHERE synced = 0'),
    )!;
    return VisitDay(rows.map(_decode).toList(), count);
  });

  Stream<Visit> pending() async* {
    var cursor = 0;
    while (true) {
      final rows = await _db.query(
        'visits',
        where: 'synced = 0 AND sequence > ?',
        whereArgs: [cursor],
        orderBy: 'sequence',
        limit: 50,
      );
      if (rows.isEmpty) return;
      for (final row in rows) {
        yield _decode(row);
      }
      cursor = rows.last['sequence'] as int;
    }
  }

  Future<Uint8List?> photo(String id) async {
    // Avoid Android cursor row limits when importing large storefront photos.
    const chunkSize = 512 * 1024;
    final bytes = BytesBuilder(copy: false);
    while (true) {
      final rows = await _db.rawQuery(
        'SELECT substr(bytes, ?, ?) AS part FROM photos WHERE id = ?',
        [bytes.length + 1, chunkSize, id],
      );
      if (rows.isEmpty) return null;
      final part = rows.single['part'] as Uint8List;
      bytes.add(part);
      if (part.length < chunkSize) return bytes.takeBytes();
    }
  }

  Future<void> acknowledge(String id) async {
    await _db.update('visits', {'synced': 1}, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> close() => _db.close();
}
