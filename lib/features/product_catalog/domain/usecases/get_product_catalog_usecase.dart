import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/product_entity.dart';
import '../repositories/product_catalog_repository.dart';

class GetProductCatalogParams {
  final String id;
  const GetProductCatalogParams({required this.id});
}

class GetProductCatalogUseCase implements UseCase<ProductEntity, GetProductCatalogParams> {
  final ProductCatalogRepository repository;
  GetProductCatalogUseCase(this.repository);

  @override
  Future<Either<Failure, ProductEntity>> call(GetProductCatalogParams p) =>
      repository.getById(p.id);
}
