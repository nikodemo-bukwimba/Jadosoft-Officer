// === FILE: lib/features/visit/domain/usecases/get_all_visit_usecase.dart ===

import 'dart:io';
import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/visit_entity.dart';
import '../repositories/visit_repository.dart';

class GetAllVisitParams {
  final String? officerActorId;
  const GetAllVisitParams({this.officerActorId});
}

class GetAllVisitUseCase
    implements UseCase<List<VisitEntity>, GetAllVisitParams> {
  final VisitRepository repository;
  GetAllVisitUseCase(this.repository);

  @override
  Future<Either<Failure, List<VisitEntity>>> call(GetAllVisitParams p) =>
      repository.getAll(officerActorId: p.officerActorId);
}

// === FILE: lib/features/visit/domain/usecases/get_visit_usecase.dart ===

class GetVisitParams {
  final String id;
  const GetVisitParams({required this.id});
}

class GetVisitUseCase implements UseCase<VisitEntity, GetVisitParams> {
  final VisitRepository repository;
  GetVisitUseCase(this.repository);

  @override
  Future<Either<Failure, VisitEntity>> call(GetVisitParams p) =>
      repository.getById(p.id);
}

// === FILE: lib/features/visit/domain/usecases/check_in_visit_usecase.dart ===

class CheckInParams {
  final String customerId;
  final String visitType;
  final String? objective;
  final double? latitude;
  final double? longitude;
  final int? gpsAccuracyMeters;
  final String? weeklyPlanItemId;
  // Local photos to upload after successful check-in
  final List<File> pendingPhotos;

  const CheckInParams({
    required this.customerId,
    this.visitType = 'routine',
    this.objective,
    this.latitude,
    this.longitude,
    this.gpsAccuracyMeters,
    this.weeklyPlanItemId,
    this.pendingPhotos = const [],
  });
}

class CheckInVisitUseCase implements UseCase<VisitEntity, CheckInParams> {
  final VisitRepository repository;
  CheckInVisitUseCase(this.repository);

  @override
  Future<Either<Failure, VisitEntity>> call(CheckInParams p) {
    if (p.customerId.trim().isEmpty) {
      return Future.value(
          const Left(ValidationFailure('Customer is required')));
    }
    // Build entity — toCheckInJson() on VisitModel does the field mapping
    final entity = _buildEntity(p);
    return repository.checkIn(entity);
  }

  VisitEntity _buildEntity(CheckInParams p) {
    // We use VisitModel so toCheckInJson() is available in the repository
    return _CheckInEntity(
      customerId: p.customerId.trim(),
      visitType: p.visitType,
      objective: p.objective?.trim(),
      checkInLatitude: p.latitude,
      checkInLongitude: p.longitude,
      checkInGpsAccuracyMeters: p.gpsAccuracyMeters,
      weeklyPlanItemId: p.weeklyPlanItemId,
    );
  }
}

class _CheckInEntity extends VisitEntity {
  _CheckInEntity({
    required String customerId,
    required String visitType,
    String? objective,
    double? checkInLatitude,
    double? checkInLongitude,
    int? checkInGpsAccuracyMeters,
    String? weeklyPlanItemId,
  }) : super(
          id: '',
          customerId: customerId,
          officerActorId: '',
          checkInAt: DateTime.now(),
          status: 'in_progress',
          visitType: visitType,
          objective: objective,
          checkInLatitude: checkInLatitude,
          checkInLongitude: checkInLongitude,
          checkInGpsAccuracyMeters: checkInGpsAccuracyMeters,
          weeklyPlanItemId: weeklyPlanItemId,
          createdAt: DateTime.now(),
        );
}

// === FILE: lib/features/visit/domain/usecases/check_out_visit_usecase.dart ===

class CheckOutParams {
  final String visitId;
  final String? discussionSummary;
  final String? outcome;
  final String? outcomeStatus;
  final String? followUpNotes;
  final DateTime? followUpDate;
  final String? notes;
  final double? latitude;
  final double? longitude;

  const CheckOutParams({
    required this.visitId,
    this.discussionSummary,
    this.outcome,
    this.outcomeStatus,
    this.followUpNotes,
    this.followUpDate,
    this.notes,
    this.latitude,
    this.longitude,
  });
}

class CheckOutVisitUseCase implements UseCase<VisitEntity, CheckOutParams> {
  final VisitRepository repository;
  CheckOutVisitUseCase(this.repository);

  @override
  Future<Either<Failure, VisitEntity>> call(CheckOutParams p) {
    if (p.visitId.trim().isEmpty) {
      return Future.value(
          const Left(ValidationFailure('Visit ID is required')));
    }
    final entity = _CheckOutEntity(p);
    return repository.checkOut(p.visitId, entity);
  }
}

class _CheckOutEntity extends VisitEntity {
  _CheckOutEntity(CheckOutParams p)
      : super(
          id: p.visitId,
          customerId: '',
          officerActorId: '',
          checkInAt: DateTime.now(),
          status: 'completed',
          checkOutLatitude: p.latitude,
          checkOutLongitude: p.longitude,
          discussionSummary: p.discussionSummary,
          outcome: p.outcome,
          outcomeStatus: p.outcomeStatus,
          followUpNotes: p.followUpNotes,
          followUpDate: p.followUpDate,
          notes: p.notes,
          createdAt: DateTime.now(),
        );
}

// === FILE: lib/features/visit/domain/usecases/upload_visit_attachment_usecase.dart ===

class UploadAttachmentParams {
  final String visitId;
  final File file;
  final String? caption;
  final double? latitude;
  final double? longitude;

  const UploadAttachmentParams({
    required this.visitId,
    required this.file,
    this.caption,
    this.latitude,
    this.longitude,
  });
}

class UploadVisitAttachmentUseCase
    implements UseCase<Map<String, dynamic>, UploadAttachmentParams> {
  final VisitRepository repository;
  UploadVisitAttachmentUseCase(this.repository);

  @override
  Future<Either<Failure, Map<String, dynamic>>> call(
          UploadAttachmentParams p) =>
      repository.uploadAttachment(
        visitId: p.visitId,
        file: p.file,
        caption: p.caption,
        latitude: p.latitude,
        longitude: p.longitude,
      );
}

class GetCustomerVisitsParams {
  final String customerId;
  const GetCustomerVisitsParams({required this.customerId});
}

class GetCustomerVisitsUseCase
    implements UseCase<List<VisitEntity>, GetCustomerVisitsParams> {
  final VisitRepository repository;
  GetCustomerVisitsUseCase(this.repository);

  @override
  Future<Either<Failure, List<VisitEntity>>> call(GetCustomerVisitsParams p) =>
      repository.getByCustomer(p.customerId);
}
