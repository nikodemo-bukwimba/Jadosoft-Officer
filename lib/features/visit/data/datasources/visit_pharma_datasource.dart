// === FILE: lib/features/visit/data/datasources/visit_pharma_datasource.dart ===
// Officer App — Real datasource wired to Nexora PharmaMarketing vertical API.
//
// FIX: orgId is no longer injected at construction time.
// flutter_secure_storage is async-only — reading it synchronously at DI
// registration caused "VisitRemoteDataSource is not ready yet".
// Instead, orgId is read from SecureStorageService on the first API call
// and cached for the lifetime of this singleton.

import 'package:dio/dio.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../models/visit_model.dart';
import 'visit_remote_datasource.dart';

class VisitPharmaDataSource implements VisitRemoteDataSource {
  final Dio _dio;
  final SecureStorageService _storage;

  // Cached after first successful read — avoids repeated async storage calls.
  String? _cachedOrgId;

  VisitPharmaDataSource({
    required Dio dio,
    required SecureStorageService storage,
  })  : _dio = dio,
        _storage = storage;

  // ── OrgId resolution ──────────────────────────────────────────────────────
  // Reads from secure storage on first call, caches thereafter.
  // Key must match what AuthLocalDataSourceImpl writes on login.
  // Common keys: 'org_id', 'orgId', 'active_org_id' — check your auth code.
  Future<String> _orgId() async {
    if (_cachedOrgId != null && _cachedOrgId!.isNotEmpty) {
      return _cachedOrgId!;
    }
    final stored = await _storage.read('org_id');
    if (stored == null || stored.isEmpty) {
      throw const ServerException(
        'No org_id found in secure storage. '
        'Ensure login stores org_id via SecureStorageService.',
      );
    }
    _cachedOrgId = stored;
    return _cachedOrgId!;
  }

  // ── GET /pharma/orgs/{orgId}/visits ───────────────────────────────────────
  @override
  Future<List<VisitModel>> getAll() async {
    try {
      final orgId = await _orgId();
      final response = await _dio.get('/pharma/orgs/$orgId/visits');
      final raw = response.data;
      final list = (raw is Map ? raw['data'] : raw) as List? ?? [];
      return list
          .map((e) => VisitModel.fromJson(_normalise(e as Map<String, dynamic>)))
          .toList();
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException(e.toString());
    }
  }

  // ── GET /pharma/visits/{id} ───────────────────────────────────────────────
  @override
  Future<VisitModel> getById(String id) async {
    try {
      final response = await _dio.get('/pharma/visits/$id');
      final data = response.data as Map<String, dynamic>;
      return VisitModel.fromJson(_normalise(data));
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  // ── POST /pharma/orgs/{orgId}/visits/check-in ─────────────────────────────
  @override
  Future<VisitModel> create(Map<String, dynamic> data) async {
    try {
      final orgId = await _orgId();
      final body = <String, dynamic>{
        'customer_id': data['customer_id'],
        if (data['visit_type'] != null) 'visit_type': data['visit_type'],
        if (data['gps_lat'] != null) 'latitude': data['gps_lat'],
        if (data['gps_lng'] != null) 'longitude': data['gps_lng'],
        if (data['objective'] != null) 'objective': data['objective'],
      };
      final response = await _dio.post(
        '/pharma/orgs/$orgId/visits/check-in',
        data: body,
      );
      final visit =
          (response.data['visit'] ?? response.data) as Map<String, dynamic>;
      return VisitModel.fromJson(_normalise(visit));
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException(e.toString());
    }
  }

  // ── PATCH /pharma/visits/{id}/check-out ──────────────────────────────────
  @override
  Future<VisitModel> update(String id, Map<String, dynamic> data) async {
    try {
      final body = <String, dynamic>{
        if (data['gps_lat'] != null) 'latitude': data['gps_lat'],
        if (data['gps_lng'] != null) 'longitude': data['gps_lng'],
        if (data['discussion_summary'] != null)
          'discussion_summary': data['discussion_summary'],
        if (data['notes'] != null) 'notes': data['notes'],
        if (data['outcome'] != null) 'outcome': data['outcome'],
        if (data['outcome_status'] != null)
          'outcome_status': data['outcome_status'],
      };
      final response = await _dio.patch(
        '/pharma/visits/$id/check-out',
        data: body,
      );
      final visit =
          (response.data['visit'] ?? response.data) as Map<String, dynamic>;
      return VisitModel.fromJson(_normalise(visit));
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  // ── DELETE — blocked for officers ─────────────────────────────────────────
  @override
  Future<void> delete(String id) async {
    throw const ServerException(
      'Visit deletion is not permitted for officers.',
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  Map<String, dynamic> _normalise(Map<String, dynamic> v) {
    return {
      'id': v['id'] ?? '',
      'customer_id': v['customer_id'] ?? '',
      'officer_id': v['officer_actor_id'] ?? '',
      'visit_date':
          v['check_in_at'] ?? v['visit_date'] ?? DateTime.now().toIso8601String(),
      'business_name': v['customer']?['name'] ?? v['business_name'],
      'customer_name': v['customer']?['name'] ?? v['customer_name'],
      'owner_phone': v['owner_phone'],
      'contact_person_phone': v['contact_person_phone'],
      'business_phone': v['business_phone'],
      'notes': v['notes'],
      'gps_lat': v['check_in_latitude'] ?? v['gps_lat'],
      'gps_lng': v['check_in_longitude'] ?? v['gps_lng'],
      'image_urls': v['image_urls'] ?? <String>[],
      'document_urls': v['document_urls'] ?? <String>[],
      'promoted_product_ids': _extractProductIds(v),
      'discussion_summary': v['discussion_summary'],
      'status': _mapStatus(v['status'] as String? ?? 'in_progress'),
      'created_at':
          v['check_in_at'] ?? v['created_at'] ?? DateTime.now().toIso8601String(),
      'visit_type': v['visit_type'],
      'objective': v['objective'],
      'outcome': v['outcome'],
      'outcome_status': v['outcome_status'],
      'duration_minutes': v['duration_minutes'],
      'officer_name': v['officer_name'],
      'flag_reason': null,
      'admin_comments': <Map<String, dynamic>>[],
    };
  }

  List<String> _extractProductIds(Map<String, dynamic> v) {
    final products = v['products'];
    if (products is List) {
      return products
          .whereType<Map>()
          .map((p) => p['product_id']?.toString() ?? '')
          .where((id) => id.isNotEmpty)
          .toList();
    }
    return <String>[];
  }

  String _mapStatus(String s) => switch (s) {
        'in_progress' => 'pending',
        'completed' => 'reviewed',
        'cancelled' => 'flagged',
        _ => 'pending',
      };

  String _msg(DioException e) {
    final data = e.response?.data;
    if (data is Map<String, dynamic> && data['message'] is String) {
      return data['message'] as String;
    }
    return 'An error occurred. Please try again.';
  }
}