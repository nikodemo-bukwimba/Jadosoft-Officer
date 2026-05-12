// create_order_usecase.dart — Officer App
// CreateOrderParams now carries createdByName / createdById.
// The officer's identity is resolved from OrgContext at the call site
// (order_form_page.dart _submit method).

import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/order_entity.dart';
import '../repositories/order_repository.dart';

class CreateOrderParams {
  final String customerId;
  final List<Map<String, dynamic>> items;
  final double total;
  final String? paymentRef;

  /// Display name of the officer placing the order.
  final String? createdByName;

  /// Actor ID of the officer placing the order.
  final String? createdById;

  const CreateOrderParams({
    required this.customerId,
    required this.items,
    required this.total,
    this.paymentRef,
    this.createdByName,
    this.createdById,
  });
}

class CreateOrderUseCase implements UseCase<OrderEntity, CreateOrderParams> {
  final OrderRepository repository;

  CreateOrderUseCase({required this.repository});

  @override
  Future<Either<Failure, OrderEntity>> call(CreateOrderParams p) async {
    if (p.customerId.trim().isEmpty) {
      return const Left(ValidationFailure('Customer is required'));
    }
    if (p.items.isEmpty) {
      return const Left(ValidationFailure('Add at least one product'));
    }
    if (p.total < 0.01) {
      return const Left(ValidationFailure('Total must be positive'));
    }

    final orderItems = p.items
        .map((m) => OrderItemEntity(
              id: '',
              productId: m['productId']?.toString() ?? '',
              productName: m['name']?.toString() ?? '',
              variantId: m['variantId']?.toString() ?? '',
              variantName: m['name']?.toString() ?? '',
              quantity: (m['qty'] as num).toInt(),
              unitPrice: (m['unitPrice'] as num).toDouble(),
              subtotal: (m['subtotal'] as num).toDouble(),
            ))
        .toList();

    return repository.create(
      OrderEntity(
        id: '',
        customerId: p.customerId.trim(),
        items: orderItems,
        total: p.total,
        paymentRef: p.paymentRef?.trim(),
        status: '',
        createdAt: DateTime.now(),
        createdByName: p.createdByName,
        createdById: p.createdById,
      ),
    );
  }
}
