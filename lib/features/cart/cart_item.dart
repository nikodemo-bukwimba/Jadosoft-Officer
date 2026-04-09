// cart_entity.dart
// ─────────────────────────────────────────────────────────────
// Local cart item — stored in shared_preferences.
// No API call until checkout.
// ─────────────────────────────────────────────────────────────

class CartItem {
  final String variantId;
  final String productId;
  final String productName;
  final String? imageUrl;
  final double unitPrice;
  final String currency;
  int quantity;

  CartItem({
    required this.variantId,
    required this.productId,
    required this.productName,
    this.imageUrl,
    required this.unitPrice,
    required this.currency,
    required this.quantity,
  });

  double get subtotal => unitPrice * quantity;

  CartItem copyWith({int? quantity}) => CartItem(
        variantId: variantId,
        productId: productId,
        productName: productName,
        imageUrl: imageUrl,
        unitPrice: unitPrice,
        currency: currency,
        quantity: quantity ?? this.quantity,
      );

  Map<String, dynamic> toJson() => {
        'variant_id': variantId,
        'product_id': productId,
        'product_name': productName,
        'image_url': imageUrl,
        'unit_price': unitPrice,
        'currency': currency,
        'quantity': quantity,
      };

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
        variantId: json['variant_id'] as String,
        productId: json['product_id'] as String,
        productName: json['product_name'] as String,
        imageUrl: json['image_url'] as String?,
        unitPrice: (json['unit_price'] as num).toDouble(),
        currency: json['currency'] as String? ?? 'TZS',
        quantity: (json['quantity'] as num).toInt(),
      );
}