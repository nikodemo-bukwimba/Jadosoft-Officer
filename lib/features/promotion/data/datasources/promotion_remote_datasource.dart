// lib/features/promotion/data/datasources/promotion_remote_datasource.dart
// jadosoft_officer

import 'package:dio/dio.dart';
import '../../../../core/context/org_context.dart';
import '../../../../core/error/exceptions.dart';
import '../models/promotion_model.dart';

abstract class PromotionRemoteDataSource {
  Future<List<PromotionModel>> getAll();
  Future<PromotionModel> getById(String id);
  Future<PromotionModel> create(Map<String, dynamic> data);
  Future<PromotionModel> update(String id, Map<String, dynamic> data);
  Future<void> delete(String id);
}

class PromotionRemoteDataSourceImpl implements PromotionRemoteDataSource {
  final Dio _dio;
  final OrgContext _orgContext;

  PromotionRemoteDataSourceImpl({
    required Dio dio,
    required OrgContext orgContext,
  })  : _dio = dio,
        _orgContext = orgContext;

  // Always use rootOrgId so officers see promotions created at any level
  // of the org tree — root org (general manager) and branches alike.
  String get _base =>
      '/pharma/orgs/${_orgContext.rootOrgId ?? _orgContext.effectiveOrgId}/product-updates';

  // ── Nexora response → PromotionModel ──────────────────────

  PromotionModel _fromNexora(Map<String, dynamic> j) {
    final channels = <String>[
      if (j['send_sms'] == true) 'sms',
      if (j['send_whatsapp'] == true) 'whatsapp',
      if (j['send_in_app'] == true) 'in_app',
    ];

    final localStatus = _mapStatus(j['status'] as String? ?? 'draft');

    final sentAt = j['sent_at'] != null
        ? DateTime.tryParse(j['sent_at'].toString())
        : null;

    // Read persisted top-level date columns; fall back to sentAt for old records
    final startDate = j['start_date'] != null
        ? DateTime.tryParse(j['start_date'].toString()) ??
            sentAt ??
            DateTime.now()
        : sentAt ?? DateTime.now();

    final endDate = j['end_date'] != null
        ? DateTime.tryParse(j['end_date'].toString()) ??
            startDate.add(const Duration(days: 7))
        : startDate.add(const Duration(days: 7));

    return PromotionModel(
      id: j['id']?.toString() ?? '',
      title: j['title'] as String? ?? '',
      description: j['body'] as String?,
      productIds: List<String>.from((j['product_ids'] as List?) ?? []),
      startDate: startDate,
      endDate: endDate,
      channels: channels,
      status: localStatus,
      createdAt: j['created_at'] != null
          ? DateTime.tryParse(j['created_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
      targetCount: j['total_recipients'] as int? ?? 0,
      broadcastSentAt: sentAt,
    );
  }

  String _mapStatus(String s) => switch (s) {
        'sending' || 'sent' => 'active',
        'failed' => 'cancelled',
        _ => s,
      };

  Map<String, dynamic> _unwrap(dynamic raw, String key) {
    if (raw is Map<String, dynamic>) {
      if (raw.containsKey(key)) return raw[key] as Map<String, dynamic>;
      if (raw.containsKey('data') && raw['data'] is Map) {
        return raw['data'] as Map<String, dynamic>;
      }
      return raw;
    }
    return {};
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
  Future<List<PromotionModel>> getAll() async {
    try {
      // Query root org so promotions from ALL levels of the org tree are visible.
      // Officers see only broadcast (sent) promotions.
      final res = await _dio.get(
        _base,
        queryParameters: {'per_page': 100, 'status': 'sent'},
      );
      final raw = res.data;
      final List<dynamic> items = raw is Map
          ? (raw['data'] ?? raw['updates'] ?? []) as List
          : raw as List;
      return items.cast<Map<String, dynamic>>().map(_fromNexora).toList();
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<PromotionModel> getById(String id) async {
    try {
      final res = await _dio.get('/pharma/product-updates/$id');
      return _fromNexora(_unwrap(res.data, 'update'));
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  // Officers cannot create / update / delete promotions
  @override
  Future<PromotionModel> create(Map<String, dynamic> data) async =>
      throw ServerException('Not permitted', statusCode: 403);

  @override
  Future<PromotionModel> update(String id, Map<String, dynamic> data) async =>
      throw ServerException('Not permitted', statusCode: 403);

  @override
  Future<void> delete(String id) async =>
      throw ServerException('Not permitted', statusCode: 403);
}
