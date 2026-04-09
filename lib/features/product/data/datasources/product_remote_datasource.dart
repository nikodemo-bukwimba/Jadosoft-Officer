import 'package:dio/dio.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../models/product_model.dart';

abstract class ProductRemoteDataSource {
  Future<List<ProductModel>> getAll();
  Future<ProductModel>       getById(String id);
  Future<ProductModel>       create(Map<String, dynamic> data);
  Future<ProductModel>       update(String id, Map<String, dynamic> data);
  Future<void>               delete(String id);
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  final Dio _dio;
  ProductRemoteDataSourceImpl({required Dio dio}) : _dio = dio;

  // ── Commerce API paths ──────────────────────────────────────
  // Products live under /commerce/orgs/{orgId}/products (list)
  // and /commerce/products/{id} (detail).
  // The orgId comes from AppConstants — this is a single-pharmacy
  // customer app so the org is fixed at build time.
  // ─────────────────────────────────────────────────────────────

  String get _orgProductsPath =>
      '/commerce/orgs/${AppConstants.orgId}/products';

  @override
  Future<List<ProductModel>> getAll() async {
    try {
      final response = await _dio.get(
        _orgProductsPath,
        queryParameters: {'status': 'active', 'per_page': 100},
      );
      final data = (response.data['data'] ?? response.data) as List;
      return data
          .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<ProductModel> getById(String id) async {
    try {
      final response = await _dio.get('/commerce/products/$id');
      // API may wrap in { "product": {...} } or return flat
      final raw = response.data is Map<String, dynamic>
          ? (response.data['product'] as Map<String, dynamic>?
              ?? response.data as Map<String, dynamic>)
          : response.data as Map<String, dynamic>;
      return ProductModel.fromJson(raw);
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<ProductModel> create(Map<String, dynamic> data) async {
    // Customer app does not create products — kept for interface compliance
    throw UnsupportedError('Customers cannot create products.');
  }

  @override
  Future<ProductModel> update(String id, Map<String, dynamic> data) async {
    // Customer app does not update products
    throw UnsupportedError('Customers cannot update products.');
  }

  @override
  Future<void> delete(String id) async {
    // Customer app does not delete products
    throw UnsupportedError('Customers cannot delete products.');
  }

  String _msg(DioException e) {
    final data = e.response?.data;
    if (data is Map<String, dynamic> && data['message'] is String) {
      return data['message'] as String;
    }
    return 'An error occurred. Please try again.';
  }
}