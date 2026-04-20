import 'package:dio/dio.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/context/org_context.dart';
import '../models/daily_report_model.dart';

abstract class DailyReportRemoteDataSource {
  Future<List<DailyReportModel>> getAll();
  Future<DailyReportModel> getById(String id);
  Future<DailyReportModel> create(Map<String, dynamic> data);
  Future<DailyReportModel> update(String id, Map<String, dynamic> data);
  Future<void> delete(String id);
  Future<DailyReportModel> submit(String id);
}

class DailyReportRemoteDataSourceImpl implements DailyReportRemoteDataSource {
  final Dio _dio;
  final OrgContext _orgContext;

  DailyReportRemoteDataSourceImpl({
    required Dio dio,
    required OrgContext orgContext,
  })  : _dio = dio,
        _orgContext = orgContext;

  String get _base => '/pharma/orgs/${_orgContext.effectiveOrgId}/reports';

  @override
  Future<List<DailyReportModel>> getAll() async {
    try {
      final response = await _dio.get(
        _base,
        queryParameters: {'officer_id': _orgContext.actorId},
      );
      final data = (response.data['data'] ?? response.data) as List;
      return data
          .map((e) => DailyReportModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<DailyReportModel> getById(String id) async {
    try {
      // Correct route: /pharma/reports/{id} not /pharma/orgs/{orgId}/reports/{id}
      final response = await _dio.get('/pharma/reports/$id');
      final data = response.data['data'] ?? response.data;
      return DailyReportModel.fromJson(data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<DailyReportModel> create(Map<String, dynamic> data) async {
    try {
      // Backend uses get-or-create pattern: GET today auto-creates the draft.
      // We first get/create via today endpoint, then PATCH the content.
      final todayResponse = await _dio.get(
        '/pharma/reports/today',
        queryParameters: {'org_id': _orgContext.effectiveOrgId},
      );
      final body = todayResponse.data['data'] ?? todayResponse.data;
      final report = DailyReportModel.fromJson(body as Map<String, dynamic>);

      // Now patch the content fields onto the created draft
      final patchData = <String, dynamic>{};
      if (data['key_outcomes'] != null)
        patchData['summary'] = data['key_outcomes'];
      if (data['challenges_faced'] != null)
        patchData['challenges'] = data['challenges_faced'];
      if (data['next_day_plan'] != null)
        patchData['next_day_plan'] = data['next_day_plan'];
      if (data['custom_body'] != null)
        patchData['achievements'] = data['custom_body'];

      if (patchData.isNotEmpty) {
        final patchResponse = await _dio.patch(
          '/pharma/reports/${report.id}',
          data: patchData,
        );
        final patched = patchResponse.data['data'] ?? patchResponse.data;
        return DailyReportModel.fromJson(patched as Map<String, dynamic>);
      }

      return report;
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<DailyReportModel> update(String id, Map<String, dynamic> data) async {
    try {
      final response = await _dio.put('$_base/$id', data: data);
      final body = response.data['data'] ?? response.data;
      return DailyReportModel.fromJson(body as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<void> delete(String id) async {
    try {
      await _dio.delete('$_base/$id');
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<DailyReportModel> submit(String id) async {
    try {
      // BEFORE (wrong): final response = await _dio.post('$_base/$id/submit');
      // AFTER (correct):
      final response = await _dio.post('/pharma/reports/$id/submit');
      final body = response.data['data'] ?? response.data;
      return DailyReportModel.fromJson(body as Map<String, dynamic>);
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
