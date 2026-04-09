import 'package:equatable/equatable.dart';

class ProductEntity extends Equatable {
  final String id;
  final String name;
  final String? description;
  final String? sku;
  final double price;
  final String? currency;
  final String? categoryId;
  final String? categoryName;
  final String? imageUrl;
  final bool isAvailable;
  final bool isFeatured;
  final DateTime createdAt;

  const ProductEntity({
    required this.id,
    required this.name,
    this.description,
    this.sku,
    required this.price,
    this.currency,
    this.categoryId,
    this.categoryName,
    this.imageUrl,
    required this.isAvailable,
    required this.isFeatured,
    required this.createdAt,
  });

  ProductEntity copyWith({
    String? id,
    String? name,
    String? description,
    String? sku,
    double? price,
    String? currency,
    String? categoryId,
    String? categoryName,
    String? imageUrl,
    bool? isAvailable,
    bool? isFeatured,
    DateTime? createdAt,
  }) {
    return ProductEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      sku: sku ?? this.sku,
      price: price ?? this.price,
      currency: currency ?? this.currency,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      imageUrl: imageUrl ?? this.imageUrl,
      isAvailable: isAvailable ?? this.isAvailable,
      isFeatured: isFeatured ?? this.isFeatured,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [id, name, description, sku, price, currency, categoryId, categoryName, imageUrl, isAvailable, isFeatured, createdAt];
}
