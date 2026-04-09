// order_repository.dart
import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/order_entity.dart';

abstract class OrderRepository {
  Future<Either<Failure, List<OrderEntity>>> getAll(
      {String? actorId, String? status});

  Future<Either<Failure, OrderEntity>> getById(String id);

  /// Add a single item to the basket (used for multi-item checkout).
  Future<void> addItemToBasket({
    required String variantId,
    required int quantity,
  });

  /// Checkout the basket — creates order(s).
  Future<Either<Failure, List<OrderEntity>>> checkout({String? notes});

  /// Add item to basket + checkout in one call (single item shortcut).
  Future<Either<Failure, List<OrderEntity>>> placeOrder({
    required String variantId,
    required int quantity,
    String? notes,
  });

  Future<Either<Failure, OrderEntity>> cancel(String id);
}