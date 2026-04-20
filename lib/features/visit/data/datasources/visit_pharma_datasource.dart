// === FILE: lib/features/visit/data/datasources/visit_pharma_datasource.dart ===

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

  // ── Normalize file URLs to match the configured API host ─────────────────
  // Handles: relative paths, localhost vs 127.0.0.1 mismatch, http vs https.
  String _resolveUrl(String? url) {
    if (url == null || url.isEmpty) return '';
    try {
      final apiUri = Uri.parse(_dio.options.baseUrl);
      // Relative URL → prepend server root (strip /api/v1 suffix)
      if (!url.startsWith('http://') && !url.startsWith('https://')) {
        final base = _dio.options.baseUrl
            .replaceAll(RegExp(r'/api/v1/?$'), '')
            .replaceAll(RegExp(r'/$'), '');
        return '$base$url';
      }
      // Absolute URL → replace scheme+host+port with the configured API host
      final fileUri = Uri.parse(url);
      return fileUri
          .replace(
            scheme: apiUri.scheme,
            host: apiUri.host,
            port: apiUri.hasPort ? apiUri.port : null,
          )
          .toString();
    } catch (_) {
      return url;
    }
  }

  // Apply URL normalization to all attachment file_url fields after parsing
  VisitModel _normalizeAttachmentUrls(VisitModel model) {
    if (model.attachments.isEmpty) return model;
    final fixed = model.attachments.map((a) {
      final resolved = _resolveUrl(a.fileUrl);
      if (resolved == a.fileUrl) return a;
      return VisitAttachmentModel(
        id: a.id,
        visitId: a.visitId,
        type: a.type,
        fileName: a.fileName,
        fileUrl: resolved, // ← normalized
        mimeType: a.mimeType,
        fileSizeBytes: a.fileSizeBytes,
        caption: a.caption,
        latitude: a.latitude,
        longitude: a.longitude,
        createdAt: a.createdAt,
      );
    }).toList();
    return VisitModel(
      id: model.id,
      customerId: model.customerId,
      officerActorId: model.officerActorId,
      orgId: model.orgId,
      checkInAt: model.checkInAt,
      checkInLatitude: model.checkInLatitude,
      checkInLongitude: model.checkInLongitude,
      checkInGpsAccuracyMeters: model.checkInGpsAccuracyMeters,
      checkOutAt: model.checkOutAt,
      checkOutLatitude: model.checkOutLatitude,
      checkOutLongitude: model.checkOutLongitude,
      durationMinutes: model.durationMinutes,
      status: model.status,
      visitType: model.visitType,
      objective: model.objective,
      discussionSummary: model.discussionSummary,
      outcome: model.outcome,
      outcomeStatus: model.outcomeStatus,
      followUpNotes: model.followUpNotes,
      followUpDate: model.followUpDate,
      notes: model.notes,
      products: model.products,
      attachments: fixed,
      customerName: model.customerName,
      officerName: model.officerName,
      weeklyPlanItemId: model.weeklyPlanItemId,
      createdAt: model.createdAt,
    );
  }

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
          .map((j) => _normalizeAttachmentUrls(VisitModel.fromJson(j)))
          .toList();
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<VisitModel> getById(String id) async {
    try {
      final response = await _dio.get('/pharma/visits/$id');
      return _normalizeAttachmentUrls(
        VisitModel.fromJson(response.data as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<VisitModel> checkIn(Map<String, dynamic> body) async {
    try {
      final response = await _dio.post(
        '/pharma/orgs/$_orgId/visits/check-in',
        data: body,
      );
      final visit =
          (response.data['visit'] ?? response.data) as Map<String, dynamic>;
      return _normalizeAttachmentUrls(VisitModel.fromJson(visit));
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<VisitModel> checkOut(String id, Map<String, dynamic> body) async {
    try {
      final response = await _dio.patch(
        '/pharma/visits/$id/check-out',
        data: body,
      );
      final visit =
          (response.data['visit'] ?? response.data) as Map<String, dynamic>;
      return _normalizeAttachmentUrls(VisitModel.fromJson(visit));
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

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
        options: Options(
          contentType: 'multipart/form-data',
          sendTimeout: const Duration(seconds: 120),
          receiveTimeout: const Duration(seconds: 120),
        ),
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
