// order_repository_impl.dart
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
  Future<Either<Failure, List<OrderEntity>>> getAll({
    String? actorId,
    String? status,
  }) async {
    try {
      final result = await _remote.getAll(actorId: actorId, status: status);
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
  Future<void> addItemToBasket({
    required String variantId,
    required int quantity,
  }) async {
    await _remote.addToBasket(variantId: variantId, quantity: quantity);
  }

  @override
  Future<Either<Failure, List<OrderEntity>>> checkout({
    String? notes,
  }) async {
    try {
      final orders = await _remote.checkout(notes: notes);
      return Right(orders);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(GenericFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<OrderEntity>>> placeOrder({
    required String variantId,
    required int quantity,
    String? notes,
  }) async {
    try {
      await _remote.addToBasket(variantId: variantId, quantity: quantity);
      final orders = await _remote.checkout(notes: notes);
      return Right(orders);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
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