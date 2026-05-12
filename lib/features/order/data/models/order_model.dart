// order_model.dart — Officer App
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
    super.orderNumber,
    super.buyerActorId,
    super.sellerActorId,
    super.orgId,
    super.customerId,
    required super.items,
    super.subtotal,
    super.shippingAmount,
    required super.total,
    super.currency,
    required super.status,
    super.notes,
    super.paymentRef,
    required super.createdAt,
    super.confirmedAt,
    super.cancelledAt,
    super.createdByName,
    super.createdById,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? [];
    final items = rawItems
        .map((e) => OrderItemModel.fromJson(e as Map<String, dynamic>))
        .toList();

    final customerId = (json['buyer_org_id'] ??
            json['customer_id'] ??
            json['metadata']?['customer_id'] ??
            '')
        .toString();

    // ── Parse metadata for created_by fields ────────────────
    final meta = _parseMeta(json['metadata']);

    return OrderModel(
      id: json['id']?.toString() ?? '',
      orderNumber: json['order_number'] as String? ?? '',
      buyerActorId: json['buyer_actor_id']?.toString() ?? '',
      sellerActorId: json['seller_actor_id']?.toString() ?? '',
      orgId: json['org_id']?.toString() ?? '',
      customerId: customerId,
      items: items,
      subtotal: double.tryParse(json['subtotal']?.toString() ?? '0') ?? 0,
      shippingAmount:
          double.tryParse(json['shipping_amount']?.toString() ?? '0') ?? 0,
      total: double.tryParse(json['total']?.toString() ?? '0') ?? 0,
      currency: json['currency'] as String? ?? 'TZS',
      status: json['status'] as String? ?? 'draft',
      notes: json['notes'] as String?,
      paymentRef: json['payment_ref'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
      confirmedAt: json['confirmed_at'] != null
          ? DateTime.tryParse(json['confirmed_at'].toString())
          : null,
      cancelledAt: json['cancelled_at'] != null
          ? DateTime.tryParse(json['cancelled_at'].toString())
          : null,
      // ── Officer identity ─────────────────────────────────
      createdByName: meta['created_by_name']?.toString() ??
          json['created_by_name']?.toString(),
      createdById: meta['created_by_id']?.toString() ??
          json['created_by_id']?.toString(),
    );
  }

  static Map<String, dynamic> _parseMeta(dynamic raw) {
    if (raw == null) return {};
    if (raw is Map<String, dynamic>) return raw;
    if (raw is String) {
      try {
        // ignore: avoid_dynamic_calls
        final decoded = (raw as dynamic) is Map ? raw : null;
        if (decoded != null) return decoded as Map<String, dynamic>;
      } catch (_) {}
    }
    return {};
  }
}
