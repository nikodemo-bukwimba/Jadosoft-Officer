import '../../domain/entities/product_entity.dart';
import '../../domain/usecases/create_product_catalog_usecase.dart';

abstract class ProductCatalogEvent {}

class ProductCatalogLoadAllRequested extends ProductCatalogEvent {}

class ProductCatalogLoadOneRequested extends ProductCatalogEvent {
  final String id;
  ProductCatalogLoadOneRequested(this.id);
}

class ProductCatalogCreateRequested extends ProductCatalogEvent {
  final CreateProductCatalogParams params;
  ProductCatalogCreateRequested(this.params);
}

class ProductCatalogUpdateRequested extends ProductCatalogEvent {
  final ProductEntity entity;
  ProductCatalogUpdateRequested(this.entity);
}

class ProductCatalogDeleteRequested extends ProductCatalogEvent {
  final String id;
  ProductCatalogDeleteRequested(this.id);
}

class ProductCatalogFormReset extends ProductCatalogEvent {}
