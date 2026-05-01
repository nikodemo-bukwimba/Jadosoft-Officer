import 'dart:io';
import 'package:dio/dio.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/context/org_context.dart';
import '../models/visit_model.dart';
import 'visit_remote_datasource.dart';

class VisitPharmaDataSource implements VisitRemoteDataSource {
  final Dio _dio;
  final OrgContext _orgContext;

  /// actorId → username cache, built from GET /orgs/{orgId}/members.
  /// Same approach as the admin app's VisitApiDataSource.
  final Map<String, String> _officerNameCache = {};

  VisitPharmaDataSource({required Dio dio, required OrgContext orgContext})
      : _dio = dio,
        _orgContext = orgContext;

  String get _orgId => _orgContext.effectiveOrgId;

  // ── Fetch officer names from org members ───────────────────────────────
  Future<void> _refreshOfficerNames() async {
    try {
      final response = await _dio.get(
        '/orgs/$_orgId/members',
        queryParameters: {'per_page': 200},
      );
      final raw = response.data;
      final list = (raw is Map ? (raw['data'] ?? []) : raw) as List? ?? [];
      _officerNameCache.clear();
      for (final item in list.whereType<Map<String, dynamic>>()) {
        final user = item['user'] as Map<String, dynamic>?;
        if (user == null) continue;
        final actorId = (user['actor_id'] ?? item['actor_id'] ?? '').toString();
        if (actorId.isEmpty) continue;
        final name = (user['username'] as String?)?.trim() ??
            (user['name'] as String?)?.trim() ??
            (user['email'] as String?)?.split('@').first ??
            '';
        if (name.isNotEmpty) _officerNameCache[actorId] = name;
      }
    } catch (_) {
      // Non-fatal — visits still load, officer shows actorId as fallback.
    }
  }

  // ── Enrich a VisitModel with resolved officer name ─────────────────────
  VisitModel _enrichOfficerName(VisitModel model) {
    if (model.officerName != null && model.officerName!.isNotEmpty) {
      return model; // API already returned a name — trust it
    }
    final actorId = model.officerActorId;
    if (actorId.isEmpty) return model;
    final resolved = _officerNameCache[actorId];
    if (resolved == null) return model;
    return model.copyWith(officerName: resolved);
  }

  // ── Normalize file URLs to match configured API host ───────────────────
  String _resolveUrl(String? url) {
    if (url == null || url.isEmpty) return '';
    try {
      final apiUri = Uri.parse(_dio.options.baseUrl);
      if (!url.startsWith('http://') && !url.startsWith('https://')) {
        final base = _dio.options.baseUrl
            .replaceAll(RegExp(r'/api/v1/?$'), '')
            .replaceAll(RegExp(r'/$'), '');
        return '$base$url';
      }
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

  // ── Normalize attachment URLs after parsing ────────────────────────────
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
        fileUrl: resolved,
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
      adminStatus: model.adminStatus,
      adminNotes: model.adminNotes,
      flagReason: model.flagReason,
      weeklyPlanItemId: model.weeklyPlanItemId,
      createdAt: model.createdAt,
    );
  }

  // ── Pipeline: parse → normalize URLs → enrich officer name ────────────
  VisitModel _process(Map<String, dynamic> j) =>
      _enrichOfficerName(_normalizeAttachmentUrls(VisitModel.fromJson(j)));

  // ── GET all visits (officer's own) ─────────────────────────────────────
  @override
  Future<List<VisitModel>> getAll({String? officerActorId}) async {
    try {
      await _refreshOfficerNames();
      final response = await _dio.get(
        '/pharma/orgs/$_orgId/visits',
        queryParameters: {
          if (officerActorId != null && officerActorId.isNotEmpty)
            'officer_id': officerActorId,
        },
      );
      final raw = response.data;
      final list = (raw is Map ? (raw['data'] ?? []) : raw) as List? ?? [];
      return list.whereType<Map<String, dynamic>>().map(_process).toList();
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  // ── GET single visit ───────────────────────────────────────────────────
  @override
  Future<VisitModel> getById(String id) async {
    try {
      if (_officerNameCache.isEmpty) await _refreshOfficerNames();
      final response = await _dio.get('/pharma/visits/$id');
      return _process(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  // ── GET all visits for a customer (all officers) ───────────────────────
  @override
  Future<List<VisitModel>> getByCustomer(String customerId) async {
    try {
      await _refreshOfficerNames();
      final response = await _dio.get(
        '/pharma/orgs/$_orgId/visits',
        queryParameters: {
          'customer_id': customerId,
          'per_page': 100,
        },
      );
      final raw = response.data;
      final list = (raw is Map
              ? (raw['data'] ?? raw['visits'] ?? raw['items'] ?? [])
              : raw) as List? ??
          [];
      return list.whereType<Map<String, dynamic>>().map(_process).toList();
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  // ── Check-in ───────────────────────────────────────────────────────────
  @override
  Future<VisitModel> checkIn(Map<String, dynamic> body) async {
    try {
      final response = await _dio.post(
        '/pharma/orgs/$_orgId/visits/check-in',
        data: body,
      );
      final visit =
          (response.data['visit'] ?? response.data) as Map<String, dynamic>;
      return _process(visit);
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  // ── Check-out ──────────────────────────────────────────────────────────
  @override
  Future<VisitModel> checkOut(String id, Map<String, dynamic> body) async {
    try {
      final response = await _dio.patch(
        '/pharma/visits/$id/check-out',
        data: body,
      );
      final visit =
          (response.data['visit'] ?? response.data) as Map<String, dynamic>;
      return _process(visit);
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  // ── Upload attachment ──────────────────────────────────────────────────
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
