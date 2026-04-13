// Officer_app remote datasource.

import 'package:dio/dio.dart';
import '../../../../core/context/org_context.dart';
import '../../../../core/error/exceptions.dart';
import '../models/product_model.dart';

abstract class ProductRemoteDataSource {
  Future<List<ProductModel>> getAll();
  Future<ProductModel> getById(String id);
  Future<ProductModel> create(Map<String, dynamic> data);
  Future<ProductModel> update(String id, Map<String, dynamic> data);
  Future<void> delete(String id);
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  final Dio _dio;
  final OrgContext _orgContext;

  ProductRemoteDataSourceImpl({
    required Dio dio,
    required OrgContext orgContext,
  })  : _dio = dio,
        _orgContext = orgContext;

  // ── Nexora response → ProductModel ────────────────────────

  ProductModel _fromNexora(Map<String, dynamic> j) {
    final variants =
        (j['variants'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    final defaultVariant = variants.isEmpty
        ? null
        : variants.firstWhere(
            (v) => v['is_default'] == true,
            orElse: () => variants.first,
          );
    final variantId = defaultVariant?['id']?.toString();
    final rawPrice = defaultVariant?['base_price'];
    final price =
        rawPrice == null ? 0.0 : double.tryParse(rawPrice.toString()) ?? 0.0;

    final meta = (j['metadata'] as Map<String, dynamic>?) ?? {};
    final attrs = (j['attributes'] as Map<String, dynamic>?) ?? {};
    final categoryId =
        (attrs['category_id'] ?? meta['category_id'])?.toString() ?? '';

    bool parseBool(dynamic v, bool fallback) {
      if (v == null) return fallback;
      if (v is bool) return v;
      if (v is int) return v == 1;
      final s = v.toString().toLowerCase();
      return s == 'true' || s == '1';
    }

    return ProductModel(
      id: j['id']?.toString() ?? '',
      defaultVariantId: variantId,
      name: j['name']?.toString() ?? '',
      description: j['description']?.toString(),
      price: price,
      categoryId: categoryId,
      isAvailable: parseBool(meta['is_available'], j['status'] == 'active'),
      isFeatured: parseBool(meta['is_featured'], false),
      isNew: parseBool(meta['is_new'], false),
      status: _mapStatus(j['status']?.toString() ?? 'draft'),
      imageUrl: _resolveImage(j, meta),
      createdAt: j['created_at'] != null
          ? DateTime.tryParse(j['created_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
      batchNumber: meta['batch_number']?.toString(),
      expiryDate: meta['expiry_date'] != null
          ? DateTime.tryParse(meta['expiry_date'].toString())
          : null,
      packSize: meta['pack_size']?.toString(),
      quantityAvailable: meta['quantity_available'] != null
          ? int.tryParse(meta['quantity_available'].toString())
          : null,
    );
  }

  String _mapStatus(String s) => switch (s) {
        'active' => 'active',
        'archived' || 'suspended' => 'archived',
        _ => 'draft',
      };

  String? _resolveImage(
      Map<String, dynamic> j, Map<String, dynamic> meta) {
    final media = (j['media'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    if (media.isNotEmpty) return media.first['url'] as String?;
    return meta['image_url'] as String? ?? j['image_url'] as String?;
  }

  String _msg(DioException e) {
    final data = e.response?.data;
    if (data is Map<String, dynamic> && data['message'] is String) {
      return data['message'] as String;
    }
    return 'An error occurred. Please try again.';
  }

  // ── Interface ──────────────────────────────────────────────

  @override
  Future<List<ProductModel>> getAll() async {
    try {
      // Products are org-level — always root org, not branch
      final orgId = _orgContext.requireRootOrgId();
      final res = await _dio.get(
        '/commerce/orgs/$orgId/products',
        queryParameters: {'status': 'active', 'per_page': 100},
      );
      final raw = res.data;
      final List<dynamic> items = raw is Map
          ? (raw['data'] ?? raw['products'] ?? []) as List
          : raw as List;
      return items.cast<Map<String, dynamic>>().map(_fromNexora).toList();
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<ProductModel> getById(String id) async {
    try {
      final res = await _dio.get('/commerce/products/$id');
      final raw = res.data;
      final Map<String, dynamic> data = raw is Map<String, dynamic>
          ? (raw['product'] as Map<String, dynamic>? ?? raw)
          : raw as Map<String, dynamic>;
      return _fromNexora(data);
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  // Officers cannot create/update/delete products
  @override
  Future<ProductModel> create(Map<String, dynamic> data) async =>
      throw UnsupportedError('Officers cannot create products.');

  @override
  Future<ProductModel> update(String id, Map<String, dynamic> data) async =>
      throw UnsupportedError('Officers cannot update products.');

  @override
  Future<void> delete(String id) async =>
      throw UnsupportedError('Officers cannot delete products.');
}