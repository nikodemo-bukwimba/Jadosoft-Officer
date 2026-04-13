// === FILE: lib/features/visit/presentation/bloc/visit_bloc.dart ===
// Production BLoC — no mock, no invented transitions.
// Uses only the 5 real API endpoints.

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/datasources/visit_pharma_datasource.dart';
import '../../data/datasources/visit_remote_datasource.dart';
import '../../domain/usecases/visit_usecases.dart';
import 'visit_event.dart';
import 'visit_state.dart';

class VisitBloc extends Bloc<VisitEvent, VisitState> {
  final GetAllVisitUseCase    getAllUseCase;
  final GetVisitUseCase       getUseCase;
  final CheckInVisitUseCase   checkInUseCase;
  final CheckOutVisitUseCase  checkOutUseCase;
  final UploadVisitAttachmentUseCase uploadAttachmentUseCase;
  final VisitRemoteDataSource _dataSource;

  VisitBloc({
    required this.getAllUseCase,
    required this.getUseCase,
    required this.checkInUseCase,
    required this.checkOutUseCase,
    required this.uploadAttachmentUseCase,
    required VisitRemoteDataSource dataSource,
  })  : _dataSource = dataSource,
        super(VisitInitial()) {
    on<VisitLoadAllRequested>(_onLoadAll);
    on<VisitLoadOneRequested>(_onLoadOne);
    on<VisitCheckInRequested>(_onCheckIn);
    on<VisitCheckOutRequested>(_onCheckOut);
    on<VisitUploadPhotoRequested>(_onUploadPhoto);
    on<VisitFormReset>((_, emit) => emit(VisitInitial()));
  }

  Future<void> _onLoadAll(
      VisitLoadAllRequested event, Emitter<VisitState> emit) async {
    emit(VisitLoading());
    final result = await getAllUseCase(
        GetAllVisitParams(officerActorId: event.officerActorId));
    result.fold(
      (f) => emit(VisitFailure(f.message)),
      (items) =>
          items.isEmpty ? emit(VisitEmpty()) : emit(VisitListLoaded(items)),
    );
  }

  Future<void> _onLoadOne(
      VisitLoadOneRequested event, Emitter<VisitState> emit) async {
    emit(VisitLoading());
    final result = await getUseCase(GetVisitParams(id: event.id));
    result.fold(
      (f) => emit(VisitFailure(f.message)),
      (item) => emit(VisitDetailLoaded(item)),
    );
  }

  /// Check-in → then upload pending photos sequentially.
  Future<void> _onCheckIn(
      VisitCheckInRequested event, Emitter<VisitState> emit) async {
    emit(VisitLoading());
    final result = await checkInUseCase(event.params);
    await result.fold(
      (f) async => emit(VisitFailure(f.message)),
      (newVisit) async {
        int uploaded = 0;
        final photos = event.pendingPhotos;
        if (photos.isNotEmpty && _dataSource is VisitPharmaDataSource) {
          final pharma = _dataSource as VisitPharmaDataSource;
          for (final photo in photos) {
            try {
              await pharma.uploadAttachment(visitId: newVisit.id, file: photo);
              uploaded++;
            } catch (_) {
              // Non-fatal — visit was created successfully.
            }
          }
        }
        final msg = photos.isEmpty
            ? 'Checked in successfully.'
            : uploaded == photos.length
                ? 'Checked in. $uploaded photo(s) uploaded.'
                : 'Checked in. $uploaded/${photos.length} photos uploaded.';
        emit(VisitOperationSuccess(msg, updatedItem: newVisit));
      },
    );
  }

  Future<void> _onCheckOut(
      VisitCheckOutRequested event, Emitter<VisitState> emit) async {
    emit(VisitLoading());
    final result = await checkOutUseCase(event.params);
    result.fold(
      (f) => emit(VisitFailure(f.message)),
      (item) => emit(
          VisitOperationSuccess('Visit completed.', updatedItem: item)),
    );
  }

  /// Upload a single photo from detail page.
  Future<void> _onUploadPhoto(
      VisitUploadPhotoRequested event, Emitter<VisitState> emit) async {
    emit(VisitPhotoUploading());
    final result = await uploadAttachmentUseCase(UploadAttachmentParams(
      visitId: event.visitId,
      file: event.file,
      caption: event.caption,
    ));
    result.fold(
      (f) => emit(VisitFailure(f.message)),
      (_) {
        emit(VisitPhotoUploadSuccess());
        add(VisitLoadOneRequested(event.visitId));
      },
    );
  }
}