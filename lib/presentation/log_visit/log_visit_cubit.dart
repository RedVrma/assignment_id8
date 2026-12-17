import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/visits.dart';
import 'log_visit_state.dart';

class LogVisitCubit extends Cubit<LogVisitState> {
  LogVisitCubit(this._repository, this.camera) : super(const LogVisitState());
  final VisitRepository _repository;
  final CapturePhoto camera;

  void select(Outcome value) =>
      emit(LogVisitState(outcome: value, photo: state.photo));
  void removePhoto() => emit(LogVisitState(outcome: state.outcome));

  Future<void> capture() async {
    final old = state;
    emit(LogVisitState(outcome: old.outcome, photo: old.photo, busy: true));
    try {
      final bytes = await camera();
      if (!isClosed) {
        emit(LogVisitState(outcome: old.outcome, photo: bytes ?? old.photo));
      }
    } on Exception {
      if (!isClosed) {
        emit(
          LogVisitState(
            outcome: old.outcome,
            photo: old.photo,
            error: FormError.cameraError,
          ),
        );
      }
    }
  }

  Future<void> save(String shop, String note) async {
    if (state.busy || state.saved) return;
    final outcome = state.outcome;
    if (shop.trim().isEmpty || outcome == null) {
      emit(
        LogVisitState(
          outcome: outcome,
          photo: state.photo,
          error: shop.trim().isEmpty
              ? FormError.shopError
              : FormError.outcomeError,
        ),
      );
      return;
    }
    emit(LogVisitState(outcome: outcome, photo: state.photo, busy: true));
    try {
      await _repository.log(shop.trim(), outcome, note.trim(), state.photo);
      if (!isClosed) emit(const LogVisitState(saved: true));
    } on Exception {
      if (!isClosed) {
        emit(
          LogVisitState(
            outcome: outcome,
            photo: state.photo,
            error: FormError.saveError,
          ),
        );
      }
    }
  }
}
