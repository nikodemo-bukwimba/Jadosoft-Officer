import 'package:dio/dio.dart';
import '../../../../core/constants/app_constants.dart';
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

  WeeklyPlanRemoteDataSourceImpl({required Dio dio}) : _dio = dio;

  String get _orgBase => '/pharma/orgs/${AppConstants.orgId}/plans';

  String _planBase(String id) => '/pharma/plans/$id';

  @override
  Future<List<WeeklyPlanModel>> getAll() async {
    try {
      final response = await _dio.get(_orgBase);
      final data = (response.data['data'] ?? response.data) as List;
      return data
          .map((e) => WeeklyPlanModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<WeeklyPlanModel> getById(String id) async {
    try {
      final response = await _dio.get(_planBase(id));
      final data = response.data['data'] ?? response.data;
      return WeeklyPlanModel.fromJson(data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<WeeklyPlanModel> create(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post(_orgBase, data: data);
      final body = response.data['data'] ?? response.data;
      return WeeklyPlanModel.fromJson(body as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<WeeklyPlanModel> update(String id, Map<String, dynamic> data) async {
    // No PATCH /pharma/plans/{id} in API yet.
    throw UnimplementedError('General plan update not available in API yet');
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
      final body = response.data['data'] ?? response.data;
      return WeeklyPlanModel.fromJson(body as Map<String, dynamic>);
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
