// product_model.dart
import '../../domain/entities/product_entity.dart';

class ProductModel extends ProductEntity {
  const ProductModel({
    required super.id,
    required super.name,
    super.description,
    required super.price,
    required super.categoryId,
    required super.isAvailable,
    required super.isFeatured,
    required super.isNew,
    required super.status,
    super.imageUrl,
    required super.createdAt,
    super.defaultVariantId,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    // ── Price + defaultVariantId: from first/default variant ──
    double price = 0.0;
    String? defaultVariantId;
    final variants = json['variants'] as List<dynamic>?;
    if (variants != null && variants.isNotEmpty) {
      // Prefer the variant marked is_default = true
      Map<String, dynamic>? defaultVariant;
      for (final v in variants) {
        final vm = v as Map<String, dynamic>;
        if (vm['is_default'] == true) {
          defaultVariant = vm;
          break;
        }
      }
      defaultVariant ??= variants[0] as Map<String, dynamic>;

      defaultVariantId = defaultVariant['id']?.toString();
      final rawPrice = defaultVariant['base_price'];
      if (rawPrice != null) {
        price = double.tryParse(rawPrice.toString()) ?? 0.0;
      }
    }
    // Fallback flat price field
    if (price == 0.0 && json['price'] != null) {
      price = (json['price'] as num).toDouble();
    }

    final categoryId = json['category_id']?.toString()
        ?? json['type']?.toString()
        ?? '';

    final status = json['status'] as String? ?? 'draft';
    final isAvailable =
        json['is_available'] as bool? ?? (status == 'active');
    final isFeatured = json['is_featured'] as bool? ?? false;

    bool isNew = json['is_new'] as bool? ?? false;
    if (!isNew && json['created_at'] != null) {
      final created = DateTime.tryParse(json['created_at'].toString());
      if (created != null) {
        isNew = DateTime.now().difference(created).inDays < 30;
      }
    }

    String? imageUrl = json['image_url'] as String?;
    if (imageUrl == null) {
      final media = json['media'] as List<dynamic>?;
      if (media != null && media.isNotEmpty) {
        final firstMedia = media[0];
        if (firstMedia is Map<String, dynamic>) {
          imageUrl = firstMedia['url'] as String?
              ?? firstMedia['file_url'] as String?;
        }
      }
    }

    return ProductModel(
      id: json['id']?.toString() ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String?,
      price: price,
      categoryId: categoryId,
      isAvailable: isAvailable,
      isFeatured: isFeatured,
      isNew: isNew,
      status: status,
      imageUrl: imageUrl,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'].toString())
          : DateTime.now(),
      defaultVariantId: defaultVariantId,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'price': price,
    'category_id': categoryId,
    'is_available': isAvailable,
    'is_featured': isFeatured,
    'is_new': isNew,
    'status': status,
    'image_url': imageUrl,
    'created_at': createdAt.toIso8601String(),
    'default_variant_id': defaultVariantId,
  };

  factory ProductModel.fromEntity(ProductEntity entity) {
    return ProductModel(
      id: entity.id,
      name: entity.name,
      description: entity.description,
      price: entity.price,
      categoryId: entity.categoryId,
      isAvailable: entity.isAvailable,
      isFeatured: entity.isFeatured,
      isNew: entity.isNew,
      status: entity.status,
      imageUrl: entity.imageUrl,
      createdAt: entity.createdAt,
      defaultVariantId: entity.defaultVariantId,
    );
  }
}