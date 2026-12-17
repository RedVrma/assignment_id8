import 'dart:async';
import 'dart:typed_data';
import 'package:assignment_id8/domain/visits.dart';
import 'package:assignment_id8/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeConnection implements Connection {
  final controller = StreamController<bool>.broadcast();
  bool available = false;
  @override
  Stream<bool> get changes => controller.stream;
  @override
  Future<bool> get online async => available;
}

class FakeRepository implements VisitRepository {
  VisitDay records = const VisitDay([], 0);
  @override
  Future<VisitDay> day(DateTime date) async => records;
  @override
  Future<void> log(
    String shop,
    Outcome outcome,
    String note,
    Uint8List? photo,
  ) async {
    records = VisitDay([Visit('id', DateTime.now(), shop, outcome, note)], 1);
  }

  @override
  Future<Uint8List?> photo(String id) async => null;
  @override
  Future<void> syncPending(bool Function() active) async {
    final v = records.visits.single;
    records = VisitDay([
      Visit(v.id, v.time, v.shop, v.outcome, v.note, synced: true),
    ], 0);
  }
}

void main() {
  testWidgets('save offline and sync on reconnection', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final connection = FakeConnection();
    await tester.pumpWidget(
      Fieldlog(
        repository: FakeRepository(),
        connection: connection,
        camera: () async => null,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Offline'), findsOneWidget);
    await tester.tap(find.text('Log visit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save visit'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a shop name.'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Oak Street Market');
    await tester.tap(find.text('Follow up'));
    await tester.enterText(
      find.byType(TextField).last,
      'Return Friday with samples.',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save visit'));
    await tester.pumpAndSettle();
    expect(find.text('Oak Street Market'), findsOneWidget);
    expect(find.text('Pending'), findsOneWidget);
    connection.available = true;
    connection.controller.add(true);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Synced'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await connection.controller.close();
  });
}
