// === FILE: lib/features/visit/domain/repositories/visit_repository.dart ===

import 'dart:io';
import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/visit_entity.dart';

abstract class VisitRepository {
  Future<Either<Failure, List<VisitEntity>>> getAll({String? officerActorId});
  Future<Either<Failure, List<VisitEntity>>> getByCustomer(String customerId);
  Future<Either<Failure, VisitEntity>> getById(String id);
  Future<Either<Failure, VisitEntity>> checkIn(VisitEntity entity);
  Future<Either<Failure, VisitEntity>> checkOut(String id, VisitEntity entity);
  Future<Either<Failure, Map<String, dynamic>>> uploadAttachment({
    required String visitId,
    required File file,
    String? caption,
    double? latitude,
    double? longitude,
  });
}
