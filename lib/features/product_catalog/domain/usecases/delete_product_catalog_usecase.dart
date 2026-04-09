import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/product_catalog_repository.dart';

class DeleteProductCatalogParams {
  final String id;
  const DeleteProductCatalogParams({required this.id});
}

class DeleteProductCatalogUseCase implements UseCase<void, DeleteProductCatalogParams> {
  final ProductCatalogRepository repository;
  DeleteProductCatalogUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(DeleteProductCatalogParams p) =>
      repository.delete(p.id);
}
