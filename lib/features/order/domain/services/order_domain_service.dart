// order_domain_service.dart — Officer App
// ─────────────────────────────────────────────────────────────
// Officers can confirm draft orders and cancel draft orders.
// Shipping and delivery are admin actions.
// ─────────────────────────────────────────────────────────────

import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/order_entity.dart';
import '../repositories/order_repository.dart';
import '../value_objects/order_status.dart';

class OrderDomainService {
  final OrderRepository repository;

  OrderDomainService({required this.repository, guard});

  Future<Either<Failure, OrderEntity>> confirmOrder(String id) async {
    final loadResult = await repository.getById(id);
    if (loadResult.isLeft()) return loadResult;

    final entity = loadResult.getOrElse(() => throw StateError('unreachable'));
    final status = OrderStatusX.fromString(entity.status);

    if (status != OrderStatus.draft) {
      return const Left(
        ValidationFailure('Only draft orders can be confirmed'),
      );
    }

    return repository.confirm(id);
  }

  Future<Either<Failure, OrderEntity>> cancelOrder(String id) async {
    final loadResult = await repository.getById(id);
    if (loadResult.isLeft()) return loadResult;

    final entity = loadResult.getOrElse(() => throw StateError('unreachable'));
    final status = OrderStatusX.fromString(entity.status);

    if (status != OrderStatus.draft && status != OrderStatus.confirmed) {
      return const Left(
        ValidationFailure('Only draft or confirmed orders can be cancelled'),
      );
    }

    return repository.cancel(id);
  }
}
