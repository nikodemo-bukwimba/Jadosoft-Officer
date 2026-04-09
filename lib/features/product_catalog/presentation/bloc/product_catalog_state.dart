import '../../domain/entities/product_entity.dart';

abstract class ProductCatalogState {}

class ProductCatalogInitial          extends ProductCatalogState {}
class ProductCatalogLoading           extends ProductCatalogState {}

class ProductCatalogListLoaded extends ProductCatalogState {
  final List<ProductEntity> items;
  ProductCatalogListLoaded(this.items);
}

class ProductCatalogDetailLoaded extends ProductCatalogState {
  final ProductEntity item;
  ProductCatalogDetailLoaded(this.item);
}

class ProductCatalogOperationSuccess extends ProductCatalogState {
  final String message;
  ProductCatalogOperationSuccess(this.message);
}

class ProductCatalogEmpty extends ProductCatalogState {}

class ProductCatalogFailure extends ProductCatalogState {
  final String message;
  ProductCatalogFailure(this.message);
}
