// order_entity.dart — Officer App
// Adds createdByName / createdById to surface the officer identity on
// order detail and list pages.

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

  // Nexora actor IDs
  final String buyerActorId;
  final String sellerActorId;
  final String orgId;

  // For admin-style creation: customerId = the pharmacy customer's entity id
  final String customerId;

  final List<OrderItemEntity> items;
  final double subtotal;
  final double shippingAmount;
  final double total;
  final String currency;
  final String status;
  final String? notes;
  final String? paymentRef;
  final DateTime createdAt;
  final DateTime? confirmedAt;
  final DateTime? cancelledAt;

  // ── Order source ─────────────────────────────────────────
  /// Display name of the officer who placed this order.
  final String? createdByName;

  /// Actor ID of the officer who placed this order.
  final String? createdById;

  const OrderEntity({
    required this.id,
    this.orderNumber = '',
    this.buyerActorId = '',
    this.sellerActorId = '',
    this.orgId = '',
    this.customerId = '',
    required this.items,
    this.subtotal = 0,
    this.shippingAmount = 0,
    required this.total,
    this.currency = 'TZS',
    required this.status,
    this.notes,
    this.paymentRef,
    required this.createdAt,
    this.confirmedAt,
    this.cancelledAt,
    this.createdByName,
    this.createdById,
  });

  OrderEntity copyWith({
    String? id,
    String? orderNumber,
    String? buyerActorId,
    String? sellerActorId,
    String? orgId,
    String? customerId,
    List<OrderItemEntity>? items,
    double? subtotal,
    double? shippingAmount,
    double? total,
    String? currency,
    String? status,
    String? notes,
    String? paymentRef,
    DateTime? createdAt,
    DateTime? confirmedAt,
    DateTime? cancelledAt,
    String? createdByName,
    String? createdById,
  }) {
    return OrderEntity(
      id: id ?? this.id,
      orderNumber: orderNumber ?? this.orderNumber,
      buyerActorId: buyerActorId ?? this.buyerActorId,
      sellerActorId: sellerActorId ?? this.sellerActorId,
      orgId: orgId ?? this.orgId,
      customerId: customerId ?? this.customerId,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      shippingAmount: shippingAmount ?? this.shippingAmount,
      total: total ?? this.total,
      currency: currency ?? this.currency,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      paymentRef: paymentRef ?? this.paymentRef,
      createdAt: createdAt ?? this.createdAt,
      confirmedAt: confirmedAt ?? this.confirmedAt,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      createdByName: createdByName ?? this.createdByName,
      createdById: createdById ?? this.createdById,
    );
  }

  @override
  List<Object?> get props => [
        id,
        orderNumber,
        status,
        customerId,
        createdByName,
        createdById,
      ];
}
