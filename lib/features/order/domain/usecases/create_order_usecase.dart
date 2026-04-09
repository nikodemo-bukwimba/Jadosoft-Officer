// create_order_usecase.dart
// ─────────────────────────────────────────────────────────────
// In the Nexora Commerce API, orders are created via basket:
//   1. POST /commerce/basket/items  (add items)
//   2. POST /commerce/basket/checkout  (creates orders)
//
// This use case wraps the checkout step.
// ─────────────────────────────────────────────────────────────

import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/order_entity.dart';
import '../repositories/order_repository.dart';

class CreateOrderParams {
  final String variantId;
  final int quantity;
  final String? notes;

  const CreateOrderParams({
    required this.variantId,
    required this.quantity,
    this.notes,
  });
}

class CreateOrderUseCase implements UseCase<List<OrderEntity>, CreateOrderParams> {
  final OrderRepository repository;
  CreateOrderUseCase(this.repository);

  @override
  Future<Either<Failure, List<OrderEntity>>> call(CreateOrderParams p) async {
    if (p.variantId.trim().isEmpty) {
      return const Left(ValidationFailure('Product variant is required'));
    }
    if (p.quantity < 1) {
      return const Left(ValidationFailure('Quantity must be at least 1'));
    }
    return repository.placeOrder(
      variantId: p.variantId,
      quantity: p.quantity,
      notes: p.notes,
    );
  }
}