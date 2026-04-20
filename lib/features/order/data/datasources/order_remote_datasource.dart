// order_remote_datasource.dart — Officer App
// ─────────────────────────────────────────────────────────────
// Officers place orders on behalf of customers (pharmacies) and
// view all orders under their org (Barick / branch).
//
// Endpoints:
//   GET  /commerce/orgs/{orgId}/orders          → seller list
//   GET  /commerce/orders/{id}                  → single order
//   POST /commerce/orgs/{orgId}/orders/admin    → create on behalf of customer
//   POST /commerce/orders/{id}/confirm          → confirm order
//   POST /commerce/orders/{id}/cancel           → cancel order
// ─────────────────────────────────────────────────────────────

import 'package:dio/dio.dart';
import '../../../../core/context/org_context.dart';
import '../../../../core/error/exceptions.dart';
import '../models/order_model.dart';
import '../../domain/entities/order_entity.dart';

abstract class OrderRemoteDataSource {
  Future<List<OrderModel>> getAll();
  Future<OrderModel> getById(String id);
  Future<OrderModel> create(Map<String, dynamic> data);
  Future<OrderModel> update(String id, Map<String, dynamic> data);
  Future<void> delete(String id);
  Future<OrderModel> confirm(String id);
  Future<OrderModel> cancel(String id);
}

class OrderRemoteDataSourceImpl implements OrderRemoteDataSource {
  final Dio _dio;
  final OrgContext _orgContext;

  OrderRemoteDataSourceImpl({required Dio dio, required OrgContext orgContext})
      : _dio = dio,
        _orgContext = orgContext;

  // Seller-scoped list — org is the seller (Barick / branch)
  String get _sellerBase =>
      '/commerce/orgs/${_orgContext.effectiveOrgId}/orders';

  // ── List ────────────────────────────────────────────────────

  @override
  Future<List<OrderModel>> getAll() async {
    try {
      final response = await _dio.get(
        _sellerBase,
        queryParameters: {'per_page': 100},
      );
      final raw = response.data;
      final List<dynamic> list = raw is Map
          ? (raw['data'] ?? raw['orders'] ?? []) as List
          : raw as List;
      return list
          .map((e) => OrderModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  // ── Single ──────────────────────────────────────────────────

  @override
  Future<OrderModel> getById(String id) async {
    try {
      final response = await _dio.get('/commerce/orders/$id');
      final body = response.data;
      final json = body is Map<String, dynamic> && body.containsKey('order')
          ? body['order'] as Map<String, dynamic>
          : body is Map<String, dynamic> && body.containsKey('data')
              ? body['data'] as Map<String, dynamic>
              : body as Map<String, dynamic>;
      return OrderModel.fromJson(json);
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

// ── Create (admin endpoint — on behalf of customer) ─────────
  @override
  Future<OrderModel> create(Map<String, dynamic> data) async {
    try {
      final orgId = _orgContext.effectiveOrgId;

      // Items arrive as List<OrderItemEntity> — use property access, not []
      final items = (data['items'] as List<dynamic>).map((item) {
        if (item is OrderItemEntity) {
          return {
            'variant_id': item.variantId,
            'quantity': item.quantity,
          };
        }
        // Fallback: legacy Map path (shouldn't happen after the usecase fix)
        final m = item as Map<String, dynamic>;
        return {
          'variant_id': m['variantId']?.toString(),
          'quantity': m['qty'],
        };
      }).toList();

      final response = await _dio.post(
        '/commerce/orgs/$orgId/orders/admin',
        data: {
          'buyer_id': data['customer_id'] ?? data['customerId'],
          'items': items,
          if (data['payment_ref'] != null) 'payment_ref': data['payment_ref'],
          'currency': 'TZS',
        },
      );
      final body = response.data;
      final json = body is Map<String, dynamic>
          ? (body['order'] ?? body['data'] ?? body)
          : body;
      return OrderModel.fromJson(json as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  // ── Update (no-op — transitions go through confirm/cancel) ──

  @override
  Future<OrderModel> update(String id, Map<String, dynamic> data) async {
    // Orders in Nexora are updated via status transitions only.
    return getById(id);
  }

  // ── Delete (soft cancel) ────────────────────────────────────

  @override
  Future<void> delete(String id) async {
    try {
      await _dio.post('/commerce/orders/$id/cancel');
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return;
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  // ── Confirm ─────────────────────────────────────────────────

  @override
  Future<OrderModel> confirm(String id) async {
    try {
      final response = await _dio.post('/commerce/orders/$id/confirm');
      final body = response.data;
      final json = body is Map<String, dynamic>
          ? (body['order'] ?? body['data'] ?? body)
          : body;
      return OrderModel.fromJson(json as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  // ── Cancel ──────────────────────────────────────────────────

  @override
  Future<OrderModel> cancel(String id) async {
    try {
      final response = await _dio.post('/commerce/orders/$id/cancel');
      final body = response.data;
      final json = body is Map<String, dynamic>
          ? (body['order'] ?? body['data'] ?? body)
          : body;
      return OrderModel.fromJson(json as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  String _msg(DioException e) {
    final data = e.response?.data;
    if (data is Map<String, dynamic>) {
      if (data['message'] is String) return data['message'] as String;
      if (data['errors'] is Map) {
        final errors = data['errors'] as Map<String, dynamic>;
        final first = errors.values.first;
        if (first is List && first.isNotEmpty) return first.first.toString();
      }
    }
    return 'An error occurred. Please try again.';
  }
}
