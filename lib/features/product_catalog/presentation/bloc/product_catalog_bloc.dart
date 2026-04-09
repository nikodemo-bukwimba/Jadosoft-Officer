import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/usecases/create_product_catalog_usecase.dart';
import '../../domain/usecases/delete_product_catalog_usecase.dart';
import '../../domain/usecases/get_product_catalog_usecase.dart';
import '../../domain/usecases/get_all_product_catalog_usecase.dart';
import '../../domain/usecases/update_product_catalog_usecase.dart';
import 'product_catalog_event.dart';
import 'product_catalog_state.dart';

class ProductCatalogBloc extends Bloc<ProductCatalogEvent, ProductCatalogState> {
  final GetAllProductCatalogUseCase  getAllUseCase;
  final GetProductCatalogUseCase     getUseCase;
  final CreateProductCatalogUseCase  createUseCase;
  final UpdateProductCatalogUseCase  updateUseCase;
  final DeleteProductCatalogUseCase  deleteUseCase;

  ProductCatalogBloc({
    required this.getAllUseCase,
    required this.getUseCase,
    required this.createUseCase,
    required this.updateUseCase,
    required this.deleteUseCase,
  }) : super(ProductCatalogInitial()) {
    on<ProductCatalogLoadAllRequested>(_onLoadAll);
    on<ProductCatalogLoadOneRequested>(_onLoadOne);
    on<ProductCatalogCreateRequested>(_onCreate);
    on<ProductCatalogUpdateRequested>(_onUpdate);
    on<ProductCatalogDeleteRequested>(_onDelete);
    on<ProductCatalogFormReset>((_, emit) => emit(ProductCatalogInitial()));
  }

  Future<void> _onLoadAll(
      ProductCatalogLoadAllRequested event, Emitter<ProductCatalogState> emit) async {
    emit(ProductCatalogLoading());
    final result = await getAllUseCase(NoParams());
    result.fold(
      (f) => emit(ProductCatalogFailure(f.message)),
      (items) => items.isEmpty
          ? emit(ProductCatalogEmpty())
          : emit(ProductCatalogListLoaded(items)),
    );
  }

  Future<void> _onLoadOne(
      ProductCatalogLoadOneRequested event, Emitter<ProductCatalogState> emit) async {
    emit(ProductCatalogLoading());
    final result = await getUseCase(GetProductCatalogParams(id: event.id));
    result.fold(
      (f) => emit(ProductCatalogFailure(f.message)),
      (item) => emit(ProductCatalogDetailLoaded(item)),
    );
  }

  Future<void> _onCreate(
      ProductCatalogCreateRequested event, Emitter<ProductCatalogState> emit) async {
    emit(ProductCatalogLoading());
    final result = await createUseCase(event.params);
    result.fold(
      (f) => emit(ProductCatalogFailure(f.message)),
      (_) => emit(ProductCatalogOperationSuccess('ProductCatalog created successfully')),
    );
  }

  Future<void> _onUpdate(
      ProductCatalogUpdateRequested event, Emitter<ProductCatalogState> emit) async {
    emit(ProductCatalogLoading());
    final result = await updateUseCase(UpdateProductCatalogParams(entity: event.entity));
    result.fold(
      (f) => emit(ProductCatalogFailure(f.message)),
      (_) => emit(ProductCatalogOperationSuccess('ProductCatalog updated successfully')),
    );
  }

  Future<void> _onDelete(
      ProductCatalogDeleteRequested event, Emitter<ProductCatalogState> emit) async {
    emit(ProductCatalogLoading());
    final result = await deleteUseCase(DeleteProductCatalogParams(id: event.id));
    result.fold(
      (f) => emit(ProductCatalogFailure(f.message)),
      (_) => emit(ProductCatalogOperationSuccess('ProductCatalog deleted successfully')),
    );
  }
}
