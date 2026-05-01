// === FILE: lib/features/visit/data/datasources/visit_remote_datasource.dart ===
// Abstract interface matching the 5 real API endpoints exactly.

import 'dart:io';
import '../models/visit_model.dart';

abstract class VisitRemoteDataSource {
  /// GET /pharma/orgs/{orgId}/visits
  Future<List<VisitModel>> getAll({String? officerActorId});

  /// GET /pharma/visits/{id}
  Future<VisitModel> getById(String id);

  Future<List<VisitModel>> getByCustomer(String customerId);

  /// POST /pharma/orgs/{orgId}/visits/check-in
  Future<VisitModel> checkIn(Map<String, dynamic> body);

  /// POST /pharma/visits/{id}/check-out
  Future<VisitModel> checkOut(String id, Map<String, dynamic> body);

  /// POST /pharma/visits/{id}/attachments  (multipart/form-data)
  Future<Map<String, dynamic>> uploadAttachment({
    required String visitId,
    required File file,
    String? caption,
    double? latitude,
    double? longitude,
  });
}
