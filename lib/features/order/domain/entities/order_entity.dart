// order_entity.dart
// ─────────────────────────────────────────────────────────────
// Matches Nexora Commerce API order structure.
// Orders are created via basket checkout, not direct POST.
// ─────────────────────────────────────────────────────────────

import 'package:equatable/equatable.dart';

class OrderItemEntity extends Equatable {
  final String id;
  final String productId;
  final String productName;
  final String variantId;
  final String variantName;
  final int quantity;
  final double unitPrice;
  final double subtotal;

  const OrderItemEntity({
    required this.id,
    required this.productId,
    required this.productName,
    required this.variantId,
    required this.variantName,
    required this.quantity,
    required this.unitPrice,
    required this.subtotal,
  });

  @override
  List<Object?> get props => [id, productId, variantId, quantity];
}

class OrderEntity extends Equatable {
  final String id;
  final String orderNumber;
  final String buyerActorId;
  final String sellerActorId;
  final String orgId;
  final List<OrderItemEntity> items;
  final double subtotal;
  final double shippingAmount;
  final double total;
  final String currency;
  final String status;
  final String? notes;
  final DateTime createdAt;
  final DateTime? confirmedAt;
  final DateTime? cancelledAt;

  const OrderEntity({
    required this.id,
    required this.orderNumber,
    required this.buyerActorId,
    required this.sellerActorId,
    required this.orgId,
    required this.items,
    required this.subtotal,
    required this.shippingAmount,
    required this.total,
    required this.currency,
    required this.status,
    this.notes,
    required this.createdAt,
    this.confirmedAt,
    this.cancelledAt,
  });

  @override
  List<Object?> get props => [id, orderNumber, status];
}