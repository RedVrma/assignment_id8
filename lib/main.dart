import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'data/camera.dart';
import 'data/database/visit_database.dart';
import 'data/network/device_connection.dart';
import 'data/network/visit_api.dart';
import 'data/repositories/visit_repository_impl.dart';
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final directory = await getApplicationSupportDirectory();
  final db = await VisitDatabase.open(databaseFactory, directory);
  await db.migrate(Directory('${directory.path}/visits'));
  runApp(
    Fieldlog(
      repository: VisitRepositoryImpl(db, StubVisitApi()),
      connection: DeviceConnection(),
      camera: capturePhoto,
    ),
  );
}
