import 'package:dio/dio.dart';
import '../../../../core/context/org_context.dart';
// import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../models/weekly_plan_model.dart';

abstract class WeeklyPlanRemoteDataSource {
  Future<List<WeeklyPlanModel>> getAll();
  Future<WeeklyPlanModel> getById(String id);
  Future<WeeklyPlanModel> create(Map<String, dynamic> data);
  Future<WeeklyPlanModel> update(String id, Map<String, dynamic> data);
  Future<void> delete(String id);
  Future<WeeklyPlanModel> submit(String id);
}

class WeeklyPlanRemoteDataSourceImpl implements WeeklyPlanRemoteDataSource {
  final Dio _dio;
  final OrgContext _orgContext;

  WeeklyPlanRemoteDataSourceImpl({
    required Dio dio,
    required OrgContext orgContext,
  })  : _dio = dio,
        _orgContext = orgContext;

  String get _orgBase => '/pharma/orgs/${_orgContext.effectiveOrgId}/plans';

  String _planBase(String id) => '/pharma/plans/$id';

  @override
  Future<List<WeeklyPlanModel>> getAll() async {
    try {
      final actorId = _orgContext.actorId;
      final response = await _dio.get(
        _orgBase,
        queryParameters: {
          if (actorId != null && actorId.isNotEmpty) 'officer_id': actorId,
        },
      );
      final raw = response.data;
      final data = (raw is Map ? (raw['data'] ?? raw) : raw) as List? ?? [];
      return data
          .whereType<Map<String, dynamic>>()
          .map(WeeklyPlanModel.fromJson)
          .toList();
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<WeeklyPlanModel> getById(String id) async {
    try {
      final response = await _dio.get(_planBase(id));
      final raw = response.data;
      final data = raw is Map
          ? (raw['data'] ?? raw['plan'] ?? raw) as Map<String, dynamic>
          : raw as Map<String, dynamic>;
      return WeeklyPlanModel.fromJson(data);
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<WeeklyPlanModel> create(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post(_orgBase, data: data);
      final raw = response.data;
      final body = raw is Map
          ? (raw['data'] ?? raw['plan'] ?? raw) as Map<String, dynamic>
          : raw as Map<String, dynamic>;
      return WeeklyPlanModel.fromJson(body);
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<WeeklyPlanModel> update(String id, Map<String, dynamic> data) async {
    try {
      // 1. Build header patch — merge customer-less items into objectives
      final items = data['items'] as List<dynamic>? ?? [];

      final noCustomerItems = items
          .whereType<Map<String, dynamic>>()
          .where((i) => i['id'] == null && i['customer_id'] == null)
          .toList();

      String objectives = (data['objectives'] as String? ?? '').trim();
      if (noCustomerItems.isNotEmpty) {
        final extra = noCustomerItems
            .map((i) {
              final parts = <String>[];
              if ((i['title'] as String?)?.isNotEmpty == true)
                parts.add(i['title'] as String);
              if ((i['objective'] as String?)?.isNotEmpty == true)
                parts.add(i['objective'] as String);
              if ((i['notes'] as String?)?.isNotEmpty == true)
                parts.add('Note: ${i['notes']}');
              return parts.join(' — ');
            })
            .where((s) => s.isNotEmpty)
            .join('\n');
        if (extra.isNotEmpty) {
          objectives = objectives.isEmpty ? extra : '$objectives\n$extra';
        }
      }

      final headerData = <String, dynamic>{
        if (objectives.isNotEmpty) 'objectives': objectives,
        if ((data['notes'] as String?)?.isNotEmpty == true)
          'notes': data['notes'],
        if (data['week_start_date'] != null)
          'week_start_date': data['week_start_date'],
      };
      if (headerData.isNotEmpty) {
        await _dio.patch('/pharma/plans/$id', data: headerData);
      }

      // 2. POST only new items that HAVE a customer_id
      for (final item in items) {
        final itemMap = item as Map<String, dynamic>;
        if (itemMap['id'] == null && itemMap['customer_id'] != null) {
          await _dio.post('/pharma/plans/$id/items', data: itemMap);
        }
      }

      return await getById(id);
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<void> delete(String id) async {
    // No DELETE endpoint in API — not supported server-side.
    throw UnimplementedError('Plan deletion not supported by API');
  }

  @override
  Future<WeeklyPlanModel> submit(String id) async {
    try {
      final response = await _dio.post('${_planBase(id)}/submit');
      final raw = response.data;
      final body = raw is Map
          ? (raw['data'] ?? raw['plan'] ?? raw) as Map<String, dynamic>
          : raw as Map<String, dynamic>;
      return WeeklyPlanModel.fromJson(body);
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  String _msg(DioException e) {
    final data = e.response?.data;
    if (data is Map<String, dynamic> && data['message'] is String) {
      return data['message'] as String;
    }
    return 'An error occurred. Please try again.';
  }
}
