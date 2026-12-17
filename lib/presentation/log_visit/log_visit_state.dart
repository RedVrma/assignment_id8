import 'dart:typed_data';
import '../../domain/visits.dart';

enum FormError { cameraError, shopError, outcomeError, saveError }

class LogVisitState {
  const LogVisitState({
    this.outcome,
    this.photo,
    this.busy = false,
    this.error,
    this.saved = false,
  });
  final Outcome? outcome;
  final Uint8List? photo;
  final FormError? error;
  final bool busy, saved;
}
