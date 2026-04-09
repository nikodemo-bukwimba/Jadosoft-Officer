import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/product_entity.dart';
import '../repositories/product_catalog_repository.dart';

class GetAllProductCatalogUseCase implements UseCase<List<ProductEntity>, NoParams> {
  final ProductCatalogRepository repository;
  GetAllProductCatalogUseCase(this.repository);

  @override
  Future<Either<Failure, List<ProductEntity>>> call(NoParams _) =>
      repository.getAll();
}
