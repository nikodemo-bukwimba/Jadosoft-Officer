import '../../domain/entities/product_entity.dart';

class ProductModel extends ProductEntity {
  const ProductModel({
    required super.id,
    required super.name,
    required super.description,
    required super.sku,
    required super.price,
    required super.currency,
    required super.categoryId,
    required super.categoryName,
    required super.imageUrl,
    required super.isAvailable,
    required super.isFeatured,
    required super.createdAt,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      sku: json['sku'] as String?,
      price: (json['price'] as num).toDouble(),
      currency: json['currency'] as String?,
      categoryId: json['category_id'] as String?,
      categoryName: json['category_name'] as String?,
      imageUrl: json['image_url'] as String?,
      isAvailable: json['is_available'] as bool? ?? false,
      isFeatured: json['is_featured'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
      'id': id,
      'name': name,
      'description': description,
      'sku': sku,
      'price': price,
      'currency': currency,
      'category_id': categoryId,
      'category_name': categoryName,
      'image_url': imageUrl,
      'is_available': isAvailable,
      'is_featured': isFeatured,
      'created_at': createdAt.toIso8601String(),
  };

  factory ProductModel.fromEntity(ProductEntity entity) {
    return ProductModel(
      id: entity.id,
      name: entity.name,
      description: entity.description,
      sku: entity.sku,
      price: entity.price,
      currency: entity.currency,
      categoryId: entity.categoryId,
      categoryName: entity.categoryName,
      imageUrl: entity.imageUrl,
      isAvailable: entity.isAvailable,
      isFeatured: entity.isFeatured,
      createdAt: entity.createdAt,
    );
  }
}
