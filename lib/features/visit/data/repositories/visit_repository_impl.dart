// === FILE: lib/features/visit/data/repositories/visit_repository_impl.dart ===

import 'dart:io';
import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/visit_entity.dart';
import '../../domain/repositories/visit_repository.dart';
import '../datasources/visit_remote_datasource.dart';
import '../models/visit_model.dart';

class VisitRepositoryImpl implements VisitRepository {
  final VisitRemoteDataSource _remote;
  VisitRepositoryImpl({required VisitRemoteDataSource remoteDataSource})
      : _remote = remoteDataSource;

  @override
  Future<Either<Failure, List<VisitEntity>>> getAll(
      {String? officerActorId}) async {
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
  Future<Either<Failure, VisitEntity>> checkIn(VisitEntity entity) async {
    try {
      final model = entity as VisitModel;
      return Right(await _remote.checkIn(model.toCheckInJson()));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(GenericFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, VisitEntity>> checkOut(
      String id, VisitEntity entity) async {
    try {
      final model = entity as VisitModel;
      return Right(await _remote.checkOut(id, model.toCheckOutJson()));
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