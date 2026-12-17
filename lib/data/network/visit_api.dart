import 'dart:typed_data';
import '../../domain/visits.dart';

abstract interface class VisitApi {
  Future<void> put(Visit visit, Uint8List? photo);
}

class StubVisitApi implements VisitApi {
  @override
  Future<void> put(Visit visit, Uint8List? photo) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (visit.hasPhoto && photo == null) throw const MissingPhotoException();
  }
}

class MissingPhotoException implements Exception {
  const MissingPhotoException();
}
