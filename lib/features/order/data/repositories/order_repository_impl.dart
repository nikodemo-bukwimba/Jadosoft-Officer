// order_repository_impl.dart — Officer App
import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/order_entity.dart';
import '../../domain/repositories/order_repository.dart';
import '../datasources/order_remote_datasource.dart';

class OrderRepositoryImpl implements OrderRepository {
  final OrderRemoteDataSource _remote;

  OrderRepositoryImpl({required OrderRemoteDataSource remoteDataSource})
      : _remote = remoteDataSource;

  @override
  Future<Either<Failure, List<OrderEntity>>> getAll() async {
    try {
      final result = await _remote.getAll();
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
  Future<Either<Failure, OrderEntity>> getById(String id) async {
    try {
      final result = await _remote.getById(id);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(GenericFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, OrderEntity>> create(OrderEntity entity) async {
    try {
      final data = <String, dynamic>{
        'customer_id': entity.customerId,
        'items': entity.items,
        if (entity.paymentRef != null) 'payment_ref': entity.paymentRef,
        // Officer identity forwarded to datasource
        if (entity.createdByName != null)
          'created_by_name': entity.createdByName,
        if (entity.createdById != null) 'created_by_id': entity.createdById,
      };
      final result = await _remote.create(data);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(GenericFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, OrderEntity>> update(OrderEntity entity) async {
    try {
      final result = await _remote.update(entity.id, {});
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(GenericFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> delete(String id) async {
    try {
      await _remote.delete(id);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(GenericFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, OrderEntity>> confirm(String id) async {
    try {
      final result = await _remote.confirm(id);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(GenericFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, OrderEntity>> cancel(String id) async {
    try {
      final result = await _remote.cancel(id);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(GenericFailure(e.toString()));
    }
  }
}
