// === FILE: lib/features/visit/data/repositories/visit_repository_impl.dart ===

import 'dart:io';
import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/visit_entity.dart';
import '../../domain/repositories/visit_repository.dart';
import '../datasources/visit_remote_datasource.dart';

class VisitRepositoryImpl implements VisitRepository {
  final VisitRemoteDataSource _remote;
  VisitRepositoryImpl({required VisitRemoteDataSource remoteDataSource})
      : _remote = remoteDataSource;

  @override
  Future<Either<Failure, List<VisitEntity>>> getAll({
    String? officerActorId,
  }) async {
    try {
      final result = await _remote.getAll(officerActorId: officerActorId);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(GenericFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, VisitEntity>> getById(String id) async {
    try {
      return Right(await _remote.getById(id));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(GenericFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<VisitEntity>>> getByCustomer(
      String customerId) async {
    try {
      final result = await _remote.getByCustomer(customerId);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(GenericFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, VisitEntity>> checkIn(VisitEntity entity) async {
    try {
      final body = <String, dynamic>{
        'customer_id': entity.customerId,
        if (entity.visitType.isNotEmpty) 'visit_type': entity.visitType,
        if (entity.checkInLatitude != null) 'latitude': entity.checkInLatitude,
        if (entity.checkInLongitude != null)
          'longitude': entity.checkInLongitude,
        if (entity.checkInGpsAccuracyMeters != null)
          'gps_accuracy': entity.checkInGpsAccuracyMeters,
        if (entity.objective != null && entity.objective!.isNotEmpty)
          'objective': entity.objective,
        if (entity.weeklyPlanItemId != null)
          'weekly_plan_item_id': entity.weeklyPlanItemId,
      };
      return Right(await _remote.checkIn(body));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(GenericFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, VisitEntity>> checkOut(
    String id,
    VisitEntity entity,
  ) async {
    try {
      final body = <String, dynamic>{
        if (entity.checkOutLatitude != null)
          'latitude': entity.checkOutLatitude,
        if (entity.checkOutLongitude != null)
          'longitude': entity.checkOutLongitude,
        if (entity.discussionSummary != null &&
            entity.discussionSummary!.isNotEmpty)
          'discussion_summary': entity.discussionSummary,
        if (entity.outcome != null && entity.outcome!.isNotEmpty)
          'outcome': entity.outcome,
        if (entity.outcomeStatus != null)
          'outcome_status': entity.outcomeStatus,
        if (entity.followUpNotes != null && entity.followUpNotes!.isNotEmpty)
          'follow_up_notes': entity.followUpNotes,
        if (entity.followUpDate != null)
          'follow_up_date': '${entity.followUpDate!.year}-'
              '${entity.followUpDate!.month.toString().padLeft(2, '0')}-'
              '${entity.followUpDate!.day.toString().padLeft(2, '0')}',
        if (entity.notes != null && entity.notes!.isNotEmpty)
          'notes': entity.notes,
        if (entity.products.isNotEmpty)
          'products': entity.products
              .map(
                (p) => {
                  'product_id': p.productId,
                  'product_name': p.productName,
                  'action': p.action,
                  if (p.samplesGiven != null) 'samples_given': p.samplesGiven,
                  if (p.customerFeedback != null)
                    'customer_feedback': p.customerFeedback,
                },
              )
              .toList(),
      };
      return Right(await _remote.checkOut(id, body));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(GenericFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> uploadAttachment({
    required String visitId,
    required File file,
    String? caption,
    double? latitude,
    double? longitude,
  }) async {
    try {
      final result = await _remote.uploadAttachment(
        visitId: visitId,
        file: file,
        caption: caption,
        latitude: latitude,
        longitude: longitude,
      );
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(GenericFailure(e.toString()));
    }
  }
}
