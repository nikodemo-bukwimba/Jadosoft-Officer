import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/product_entity.dart';
import '../repositories/product_catalog_repository.dart';

class UpdateProductCatalogParams {
  final ProductEntity entity;
  const UpdateProductCatalogParams({required this.entity});
}

class UpdateProductCatalogUseCase implements UseCase<ProductEntity, UpdateProductCatalogParams> {
  final ProductCatalogRepository repository;
  UpdateProductCatalogUseCase(this.repository);

  @override
  Future<Either<Failure, ProductEntity>> call(UpdateProductCatalogParams p) async {
    return repository.update(p.entity);
  }
}
