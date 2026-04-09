// order_remote_datasource.dart
// ─────────────────────────────────────────────────────────────
// Nexora Commerce API endpoints:
//
//   GET  /commerce/actors/{actorId}/orders  → buyer's order list
//   GET  /commerce/orders/{id}              → single order
//   POST /commerce/basket/items             → add item to basket
//   POST /commerce/basket/checkout          → place order
//   POST /commerce/orders/{id}/cancel       → cancel order
//
// Orders are placed via basket checkout, not direct POST.
// actorId comes from the authenticated user's actor_id field.
// ─────────────────────────────────────────────────────────────

import 'package:dio/dio.dart';
import '../../../../core/error/exceptions.dart';
import '../models/order_model.dart';

abstract class OrderRemoteDataSource {
  /// List all orders for the authenticated buyer actor.
  Future<List<OrderModel>> getAll({String? actorId, String? status});

  /// Get a single order by ID.
  Future<OrderModel> getById(String id);

  /// Add a product variant to the basket.
  Future<void> addToBasket({
    required String variantId,
    required int quantity,
  });

  /// Checkout the basket — creates one or more orders.
  /// Returns the list of created orders.
  Future<List<OrderModel>> checkout({
    String? notes,
    String? buyerOrgId,
  });

  /// Cancel an order (customer action — pending/confirmed only).
  Future<OrderModel> cancel(String id);
}

class OrderRemoteDataSourceImpl implements OrderRemoteDataSource {
  final Dio _dio;
  OrderRemoteDataSourceImpl({required Dio dio}) : _dio = dio;

  @override
  Future<List<OrderModel>> getAll({
    String? actorId,
    String? status,
  }) async {
    try {
      if (actorId == null || actorId.isEmpty) {
        return [];
      }
      final params = <String, dynamic>{};
      if (status != null) params['status'] = status;

      final response = await _dio.get(
        '/commerce/actors/$actorId/orders',
        queryParameters: params.isNotEmpty ? params : null,
      );

      final body = response.data;
      List<dynamic> rawList;

      if (body is Map<String, dynamic>) {
        // Paginated response — extract data array
        rawList = body['data'] as List<dynamic>? ?? [];
      } else if (body is List) {
        rawList = body;
      } else {
        rawList = [];
      }

      return rawList
          .map((e) => OrderModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<OrderModel> getById(String id) async {
    try {
      final response = await _dio.get('/commerce/orders/$id');
      final body = response.data;
      final json = body is Map<String, dynamic> && body.containsKey('order')
          ? body['order'] as Map<String, dynamic>
          : body as Map<String, dynamic>;
      return OrderModel.fromJson(json);
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<void> addToBasket({
    required String variantId,
    required int quantity,
  }) async {
    try {
      await _dio.post(
        '/commerce/basket/items',
        data: {'variant_id': variantId, 'quantity': quantity},
      );
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<List<OrderModel>> checkout({
    String? notes,
    String? buyerOrgId,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (notes != null && notes.isNotEmpty) data['notes'] = notes;
      if (buyerOrgId != null && buyerOrgId.isNotEmpty) {
        data['buyer_org_id'] = buyerOrgId;
      }

      final response = await _dio.post(
        '/commerce/basket/checkout',
        data: data,
      );

      final body = response.data as Map<String, dynamic>;
      final rawOrders = body['orders'] as List<dynamic>? ?? [];
      return rawOrders
          .map((e) => OrderModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<OrderModel> cancel(String id) async {
    try {
      final response = await _dio.post('/commerce/orders/$id/cancel');
      final body = response.data as Map<String, dynamic>;
      final json = body.containsKey('order')
          ? body['order'] as Map<String, dynamic>
          : body;
      return OrderModel.fromJson(json);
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