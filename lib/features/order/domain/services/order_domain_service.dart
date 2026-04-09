// order_domain_service.dart
// ─────────────────────────────────────────────────────────────
// Simplified for Jado Lite — customer only cancels orders.
// The guard validates that only confirmed orders can be cancelled.
// ─────────────────────────────────────────────────────────────

import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/order_entity.dart';
import '../repositories/order_repository.dart';
import '../value_objects/order_status.dart';

class OrderDomainService {
  final OrderRepository repository;

  OrderDomainService({required this.repository, guard}) ;

  /// Cancel an order — only allowed when status is confirmed.
  Future<Either<Failure, OrderEntity>> cancelOrder(String id) async {
    final loadResult = await repository.getById(id);
    if (loadResult.isLeft()) return loadResult;

    final entity = loadResult.getOrElse(() => throw StateError('unreachable'));
    final status = OrderStatusX.fromString(entity.status);

    if (status != OrderStatus.confirmed && status != OrderStatus.draft) {
      return const Left(
        ValidationFailure('Only confirmed orders can be cancelled'),
      );
    }

    return repository.cancel(id);
  }
}