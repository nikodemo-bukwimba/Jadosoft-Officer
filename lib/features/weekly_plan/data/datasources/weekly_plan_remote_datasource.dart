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
  }) : _dio = dio,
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
          if (actorId != null && actorId.isNotEmpty)
            'officer_actor_id': actorId,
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
    // The API has no PATCH for the plan itself.
    // For editing a draft, add only new items via POST /pharma/plans/{id}/items.
    try {
      final items = data['items'] as List<dynamic>? ?? [];
      for (final item in items) {
        final itemMap = item as Map<String, dynamic>;
        // Only POST items that have no id (new items)
        if (itemMap['id'] == null) {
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
