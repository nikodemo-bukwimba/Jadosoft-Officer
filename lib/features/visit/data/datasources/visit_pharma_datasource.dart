// === FILE: lib/features/visit/data/datasources/visit_pharma_datasource.dart ===
// Production implementation — no mocks, no invented endpoints.
// Implements only the 5 endpoints that actually exist:
//   GET    /pharma/orgs/{orgId}/visits
//   GET    /pharma/visits/{id}
//   POST   /pharma/orgs/{orgId}/visits/check-in
//   POST   /pharma/visits/{id}/check-out          (NOTE: POST not PATCH)
//   POST   /pharma/visits/{id}/attachments

import 'dart:io';
import 'package:dio/dio.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/context/org_context.dart';
import '../models/visit_model.dart';
import 'visit_remote_datasource.dart';

class VisitPharmaDataSource implements VisitRemoteDataSource {
  final Dio _dio;
  final OrgContext _orgContext;

  VisitPharmaDataSource({required Dio dio, required OrgContext orgContext})
      : _dio = dio,
        _orgContext = orgContext;

  String get _orgId => _orgContext.effectiveOrgId;

  // ── GET /pharma/orgs/{orgId}/visits ───────────────────────────────────────
  @override
  Future<List<VisitModel>> getAll({String? officerActorId}) async {
    try {
      final response = await _dio.get(
        '/pharma/orgs/$_orgId/visits',
        queryParameters: {
          if (officerActorId != null && officerActorId.isNotEmpty)
            'officer_id': officerActorId,
        },
      );
      final raw = response.data;
      final list = (raw is Map ? (raw['data'] ?? []) : raw) as List? ?? [];
      return list
          .whereType<Map<String, dynamic>>()
          .map(VisitModel.fromJson)
          .toList();
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  // ── GET /pharma/visits/{id} ───────────────────────────────────────────────
  @override
  Future<VisitModel> getById(String id) async {
    try {
      final response = await _dio.get('/pharma/visits/$id');
      return VisitModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  // ── POST /pharma/orgs/{orgId}/visits/check-in ─────────────────────────────
  @override
  Future<VisitModel> checkIn(Map<String, dynamic> body) async {
    try {
      final response = await _dio.post(
        '/pharma/orgs/$_orgId/visits/check-in',
        data: body,
      );
      final visit = (response.data['visit'] ?? response.data)
          as Map<String, dynamic>;
      return VisitModel.fromJson(visit);
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  // ── POST /pharma/visits/{id}/check-out ───────────────────────────────────
  // API spec uses POST (confirmed from nexora-api-endpoints.md:
  //   POST api/v1/pharma/visits/{id}/check-out → FieldVisitController@checkOut)
  @override
  Future<VisitModel> checkOut(String id, Map<String, dynamic> body) async {
    try {
      final response = await _dio.post(
        '/pharma/visits/$id/check-out',
        data: body,
      );
      final visit = (response.data['visit'] ?? response.data)
          as Map<String, dynamic>;
      return VisitModel.fromJson(visit);
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  // ── POST /pharma/visits/{id}/attachments ─────────────────────────────────
  // multipart/form-data. Max 20MB. jpg/jpeg/png or pdf/doc/docx.
  @override
  Future<Map<String, dynamic>> uploadAttachment({
    required String visitId,
    required File file,
    String? caption,
    double? latitude,
    double? longitude,
  }) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          file.path,
          filename: file.path.split(Platform.pathSeparator).last,
        ),
        if (caption != null && caption.isNotEmpty) 'caption': caption,
        if (latitude != null) 'latitude': latitude.toString(),
        if (longitude != null) 'longitude': longitude.toString(),
      });
      final response = await _dio.post(
        '/pharma/visits/$visitId/attachments',
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );
      return (response.data['attachment'] ?? response.data)
          as Map<String, dynamic>;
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