// order_model.dart
// ─────────────────────────────────────────────────────────────
// Maps Nexora Commerce API order JSON to OrderEntity.
//
// API response shape (GET /commerce/orders/{id}):
// {
//   "id": "01KM...",
//   "order_number": "ORD-2026-000001",
//   "buyer_actor_id": "...",
//   "seller_actor_id": "...",
//   "org_id": "...",
//   "status": "confirmed",
//   "subtotal": "37.5000",
//   "shipping_amount": "0.0000",
//   "total": "37.5000",
//   "currency": "TZS",
//   "notes": null,
//   "confirmed_at": "...",
//   "cancelled_at": null,
//   "created_at": "...",
//   "items": [
//     {
//       "id": "...",
//       "product_id": "...",
//       "product_name": "Amoxicillin 500mg",
//       "variant_id": "...",
//       "variant_name": "Default",
//       "quantity": 3,
//       "unit_price": "12.5000",
//       "subtotal": "37.5000"
//     }
//   ]
// }
// ─────────────────────────────────────────────────────────────

import '../../domain/entities/order_entity.dart';

class OrderItemModel extends OrderItemEntity {
  const OrderItemModel({
    required super.id,
    required super.productId,
    required super.productName,
    required super.variantId,
    required super.variantName,
    required super.quantity,
    required super.unitPrice,
    required super.subtotal,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      id: json['id']?.toString() ?? '',
      productId: json['product_id']?.toString() ?? '',
      productName: json['product_name'] as String? ?? '',
      variantId: json['variant_id']?.toString() ?? '',
      variantName: json['variant_name'] as String? ?? 'Default',
      quantity: (json['quantity'] as num? ?? 0).toInt(),
      unitPrice: double.tryParse(json['unit_price']?.toString() ?? '0') ?? 0,
      subtotal: double.tryParse(json['subtotal']?.toString() ?? '0') ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'product_id': productId,
    'product_name': productName,
    'variant_id': variantId,
    'variant_name': variantName,
    'quantity': quantity,
    'unit_price': unitPrice.toString(),
    'subtotal': subtotal.toString(),
  };
}

class OrderModel extends OrderEntity {
  const OrderModel({
    required super.id,
    required super.orderNumber,
    required super.buyerActorId,
    required super.sellerActorId,
    required super.orgId,
    required super.items,
    required super.subtotal,
    required super.shippingAmount,
    required super.total,
    required super.currency,
    required super.status,
    super.notes,
    required super.createdAt,
    super.confirmedAt,
    super.cancelledAt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? [];
    final items = rawItems
        .map((e) => OrderItemModel.fromJson(e as Map<String, dynamic>))
        .toList();

    return OrderModel(
      id: json['id']?.toString() ?? '',
      orderNumber: json['order_number'] as String? ?? '',
      buyerActorId: json['buyer_actor_id']?.toString() ?? '',
      sellerActorId: json['seller_actor_id']?.toString() ?? '',
      orgId: json['org_id']?.toString() ?? '',
      items: items,
      subtotal: double.tryParse(json['subtotal']?.toString() ?? '0') ?? 0,
      shippingAmount:
          double.tryParse(json['shipping_amount']?.toString() ?? '0') ?? 0,
      total: double.tryParse(json['total']?.toString() ?? '0') ?? 0,
      currency: json['currency'] as String? ?? 'TZS',
      status: json['status'] as String? ?? 'pending',
      notes: json['notes'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
      confirmedAt: json['confirmed_at'] != null
          ? DateTime.tryParse(json['confirmed_at'].toString())
          : null,
      cancelledAt: json['cancelled_at'] != null
          ? DateTime.tryParse(json['cancelled_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'order_number': orderNumber,
    'buyer_actor_id': buyerActorId,
    'seller_actor_id': sellerActorId,
    'org_id': orgId,
    'items': items
        .map((e) => OrderItemModel(
              id: e.id,
              productId: e.productId,
              productName: e.productName,
              variantId: e.variantId,
              variantName: e.variantName,
              quantity: e.quantity,
              unitPrice: e.unitPrice,
              subtotal: e.subtotal,
            ).toJson())
        .toList(),
    'subtotal': subtotal.toString(),
    'shipping_amount': shippingAmount.toString(),
    'total': total.toString(),
    'currency': currency,
    'status': status,
    'notes': notes,
    'created_at': createdAt.toIso8601String(),
    'confirmed_at': confirmedAt?.toIso8601String(),
    'cancelled_at': cancelledAt?.toIso8601String(),
  };
}