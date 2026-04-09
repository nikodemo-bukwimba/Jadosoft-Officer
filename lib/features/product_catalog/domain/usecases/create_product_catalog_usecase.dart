import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/product_entity.dart';
import '../repositories/product_catalog_repository.dart';

class CreateProductCatalogParams {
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

  const CreateProductCatalogParams({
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
  });
}

class CreateProductCatalogUseCase
    implements UseCase<ProductEntity, CreateProductCatalogParams> {
  final ProductCatalogRepository repository;
  CreateProductCatalogUseCase(this.repository);

  @override
  Future<Either<Failure, ProductEntity>> call(
    CreateProductCatalogParams p,
  ) async {
    // -- Validation gate --
    // No validation rules configured

    return repository.create(
      ProductEntity(
        id: '',
        name: p.name.trim(),
        price: p.price,
        description: p.description?.trim(),
        sku: p.sku?.trim(),
        currency: p.currency?.trim(),
        categoryId: p.categoryId?.trim(),
        categoryName: p.categoryName?.trim(),
        imageUrl: p.imageUrl?.trim(),
        isAvailable: p.isAvailable,
        isFeatured: p.isFeatured,
        createdAt: DateTime.now(),
      ),
    );
  }
}
