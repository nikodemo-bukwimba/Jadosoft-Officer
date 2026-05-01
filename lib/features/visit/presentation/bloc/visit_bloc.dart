// Production BLoC — no mock, no invented transitions.
// Uses only the 5 real API endpoints.

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/visit_usecases.dart';
import 'visit_event.dart';
import 'visit_state.dart';

class VisitBloc extends Bloc<VisitEvent, VisitState> {
  final GetAllVisitUseCase getAllUseCase;
  final GetVisitUseCase getUseCase;
  final CheckInVisitUseCase checkInUseCase;
  final CheckOutVisitUseCase checkOutUseCase;
  final UploadVisitAttachmentUseCase uploadAttachmentUseCase;
  final GetCustomerVisitsUseCase getCustomerVisitsUseCase; // ← NEW

  VisitBloc({
    required this.getAllUseCase,
    required this.getUseCase,
    required this.checkInUseCase,
    required this.checkOutUseCase,
    required this.uploadAttachmentUseCase,
    required this.getCustomerVisitsUseCase, // ← NEW
  }) : super(VisitInitial()) {
    on<VisitLoadAllRequested>(_onLoadAll);
    on<VisitLoadOneRequested>(_onLoadOne);
    on<VisitCheckInRequested>(_onCheckIn);
    on<VisitCheckOutRequested>(_onCheckOut);
    on<VisitUploadPhotoRequested>(_onUploadPhoto);
    on<VisitFormReset>((_, emit) => emit(VisitInitial()));
    on<VisitLoadByCustomerRequested>(_onLoadByCustomer); // ← NEW
  }

  Future<void> _onLoadAll(
    VisitLoadAllRequested event,
    Emitter<VisitState> emit,
  ) async {
    emit(VisitLoading());
    final result = await getAllUseCase(
      GetAllVisitParams(officerActorId: event.officerActorId),
    );
    result.fold(
      (f) => emit(VisitFailure(f.message)),
      (items) =>
          items.isEmpty ? emit(VisitEmpty()) : emit(VisitListLoaded(items)),
    );
  }

  Future<void> _onLoadOne(
    VisitLoadOneRequested event,
    Emitter<VisitState> emit,
  ) async {
    emit(VisitLoading());
    final result = await getUseCase(GetVisitParams(id: event.id));
    result.fold(
      (f) => emit(VisitFailure(f.message)),
      (item) => emit(VisitDetailLoaded(item)),
    );
  }

  /// Check-in → then upload pending photos sequentially using the use case.
  Future<void> _onCheckIn(
    VisitCheckInRequested event,
    Emitter<VisitState> emit,
  ) async {
    emit(VisitLoading());
    final result = await checkInUseCase(event.params);
    await result.fold((f) async => emit(VisitFailure(f.message)), (
      newVisit,
    ) async {
      int uploaded = 0;
      final photos = event.pendingPhotos;
      for (final photo in photos) {
        final uploadResult = await uploadAttachmentUseCase(
          UploadAttachmentParams(
            visitId: newVisit.id,
            file: photo,
            // GPS coordinates not available at upload time here;
            // they were already recorded in the check-in body.
          ),
        );
        if (uploadResult.isRight()) uploaded++;
      }
      final msg = photos.isEmpty
          ? 'Checked in successfully.'
          : uploaded == photos.length
              ? 'Checked in. $uploaded photo(s) uploaded.'
              : 'Checked in. $uploaded/${photos.length} photos uploaded.';
      emit(VisitOperationSuccess(msg, updatedItem: newVisit));
    });
  }

  Future<void> _onCheckOut(
    VisitCheckOutRequested event,
    Emitter<VisitState> emit,
  ) async {
    emit(VisitLoading());
    final result = await checkOutUseCase(event.params);
    result.fold(
      (f) => emit(VisitFailure(f.message)),
      (item) =>
          emit(VisitOperationSuccess('Visit completed.', updatedItem: item)),
    );
  }

  /// Upload a single photo from the detail page.
  Future<void> _onUploadPhoto(
    VisitUploadPhotoRequested event,
    Emitter<VisitState> emit,
  ) async {
    emit(VisitPhotoUploading());
    final result = await uploadAttachmentUseCase(
      UploadAttachmentParams(
        visitId: event.visitId,
        file: event.file,
        caption: event.caption,
      ),
    );
    result.fold((f) => emit(VisitFailure(f.message)), (_) {
      emit(VisitPhotoUploadSuccess());
      add(VisitLoadOneRequested(event.visitId));
    });
  }

  Future<void> _onLoadByCustomer(
    VisitLoadByCustomerRequested event,
    Emitter<VisitState> emit,
  ) async {
    emit(VisitLoading());
    final result = await getCustomerVisitsUseCase(
      GetCustomerVisitsParams(customerId: event.customerId),
    );
    result.fold(
      (f) => emit(VisitFailure(f.message)),
      (items) => emit(
        CustomerVisitHistoryLoaded(items, customerId: event.customerId),
      ),
    );
  }
}
