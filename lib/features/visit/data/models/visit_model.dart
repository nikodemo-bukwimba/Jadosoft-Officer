// === FILE: lib/features/visit/data/models/visit_model.dart ===
// Parses the exact JSON the Nexora PharmaMarketing API returns.

import '../../domain/entities/visit_entity.dart';

double? _parseDouble(dynamic v) {
  if (v == null) return null;
  if (v is double) return v;
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v);
  return null;
}

int? _parseInt(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v);
  return null;
}

class VisitProductModel extends VisitProduct {
  const VisitProductModel({
    required super.id,
    required super.productId,
    required super.productName,
    super.action,
    super.samplesGiven,
    super.customerFeedback,
  });

  factory VisitProductModel.fromJson(Map<String, dynamic> j) =>
      VisitProductModel(
        id: j['id']?.toString() ?? '',
        productId: j['product_id']?.toString() ?? '',
        productName: j['product_name'] as String? ?? '',
        action: j['action'] as String? ?? 'promoted',
        samplesGiven: _parseInt(j['samples_given']), // ← fixed
        customerFeedback: j['customer_feedback'] as String?,
      );
}

class VisitAttachmentModel extends VisitAttachment {
  const VisitAttachmentModel({
    required super.id,
    required super.visitId,
    required super.type,
    required super.fileName,
    required super.fileUrl,
    super.mimeType,
    super.fileSizeBytes,
    super.caption,
    super.latitude,
    super.longitude,
    required super.createdAt,
  });

  factory VisitAttachmentModel.fromJson(Map<String, dynamic> j) =>
      VisitAttachmentModel(
        id: j['id']?.toString() ?? '',
        visitId: j['visit_id']?.toString() ?? '',
        type: j['type'] as String? ?? 'photo',
        fileName: j['file_name'] as String? ?? '',
        fileUrl: j['file_url'] as String? ?? '',
        mimeType: j['mime_type'] as String?,
        fileSizeBytes: _parseInt(j['file_size_bytes']), // ← fixed
        caption: j['caption'] as String?,
        latitude: _parseDouble(j['latitude']), // ← fixed
        longitude: _parseDouble(j['longitude']), // ← fixed
        createdAt: j['created_at'] != null
            ? DateTime.parse(j['created_at'].toString())
            : DateTime.now(),
      );
}

class VisitModel extends VisitEntity {
  const VisitModel({
    required super.id,
    required super.customerId,
    required super.officerActorId,
    super.orgId,
    required super.checkInAt,
    super.checkInLatitude,
    super.checkInLongitude,
    super.checkInGpsAccuracyMeters,
    super.checkOutAt,
    super.checkOutLatitude,
    super.checkOutLongitude,
    super.durationMinutes,
    required super.status,
    super.visitType,
    super.objective,
    super.discussionSummary,
    super.outcome,
    super.outcomeStatus,
    super.followUpNotes,
    super.followUpDate,
    super.notes,
    super.products,
    super.attachments,
    super.customerName,
    super.officerName,
    super.adminNotes,
    super.flagReason,
    super.adminStatus,
    super.weeklyPlanItemId,
    required super.createdAt,
  });

  factory VisitModel.fromJson(Map<String, dynamic> j) {
    final rawProducts = j['products'] as List? ?? [];
    final products = rawProducts
        .whereType<Map<String, dynamic>>()
        .map((p) => VisitProductModel.fromJson(p))
        .toList();

    final rawAttachments = j['attachments'] as List? ?? [];
    final attachments = rawAttachments
        .whereType<Map<String, dynamic>>()
        .map((a) => VisitAttachmentModel.fromJson(a))
        .toList();

    final customer = j['customer'] as Map<String, dynamic>?;
    final customerName = customer?['name'] as String?;

    return VisitModel(
      id: j['id']?.toString() ?? '',
      customerId: j['customer_id']?.toString() ?? '',
      officerActorId: j['officer_actor_id']?.toString() ?? '',
      orgId: j['org_id']?.toString() ?? '',
      checkInAt: j['check_in_at'] != null
          ? DateTime.parse(j['check_in_at'].toString())
          : DateTime.now(),
      checkInLatitude: _parseDouble(j['check_in_latitude']), // ← fixed
      checkInLongitude: _parseDouble(j['check_in_longitude']), // ← fixed
      checkInGpsAccuracyMeters:
          _parseInt(j['check_in_gps_accuracy_meters']), // ← fixed
      checkOutAt: j['check_out_at'] != null
          ? DateTime.parse(j['check_out_at'].toString())
          : null,
      checkOutLatitude: _parseDouble(j['check_out_latitude']), // ← fixed
      checkOutLongitude: _parseDouble(j['check_out_longitude']), // ← fixed
      durationMinutes: _parseInt(j['duration_minutes']), // ← fixed
      status: j['admin_status'] as String? ??
          j['status'] as String? ??
          'in_progress',
      visitType: j['visit_type'] as String? ?? 'routine',
      objective: j['objective'] as String?,
      discussionSummary: j['discussion_summary'] as String?,
      outcome: j['outcome'] as String?,
      outcomeStatus: j['outcome_status'] as String?,
      followUpNotes: j['follow_up_notes'] as String?,
      followUpDate: j['follow_up_date'] != null
          ? DateTime.tryParse(j['follow_up_date'].toString())
          : null,
      notes: j['notes'] as String?,
      products: products,
      attachments: attachments,
      customerName: customerName,
      officerName: j['officer_name'] as String?,
      weeklyPlanItemId: j['weekly_plan_item_id']?.toString(),
      createdAt: j['created_at'] != null
          ? DateTime.parse(j['created_at'].toString())
          : DateTime.now(),
      // In fromJson, add:
      adminStatus: j['admin_status'] as String?,
      adminNotes: j['admin_notes'] as String?,
      flagReason: j['flag_reason'] as String?,
    );
  }

  /// Safely parse any numeric-like value to double.
  static double? _parseDouble(dynamic v) {
    if (v == null) return null;
    if (v is double) return v;
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }

  /// Safely parse any numeric-like value to int.
  static int? _parseInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }

  Map<String, dynamic> toCheckInJson() => {
        'customer_id': customerId,
        if (visitType.isNotEmpty) 'visit_type': visitType,
        if (checkInLatitude != null) 'latitude': checkInLatitude,
        if (checkInLongitude != null) 'longitude': checkInLongitude,
        if (checkInGpsAccuracyMeters != null)
          'gps_accuracy': checkInGpsAccuracyMeters,
        if (objective != null && objective!.isNotEmpty) 'objective': objective,
        if (weeklyPlanItemId != null) 'weekly_plan_item_id': weeklyPlanItemId,
      };

  Map<String, dynamic> toCheckOutJson() => {
        if (checkOutLatitude != null) 'latitude': checkOutLatitude,
        if (checkOutLongitude != null) 'longitude': checkOutLongitude,
        if (discussionSummary != null && discussionSummary!.isNotEmpty)
          'discussion_summary': discussionSummary,
        if (outcome != null && outcome!.isNotEmpty) 'outcome': outcome,
        if (outcomeStatus != null) 'outcome_status': outcomeStatus,
        if (followUpNotes != null && followUpNotes!.isNotEmpty)
          'follow_up_notes': followUpNotes,
        if (followUpDate != null)
          'follow_up_date':
              '${followUpDate!.year}-${followUpDate!.month.toString().padLeft(2, '0')}-${followUpDate!.day.toString().padLeft(2, '0')}',
        if (notes != null && notes!.isNotEmpty) 'notes': notes,
        if (products.isNotEmpty)
          'products': products
              .map((p) => {
                    'product_id': p.productId,
                    'product_name': p.productName,
                    'action': p.action,
                    if (p.samplesGiven != null) 'samples_given': p.samplesGiven,
                    if (p.customerFeedback != null)
                      'customer_feedback': p.customerFeedback,
                  })
              .toList(),
      };

  VisitModel copyWith({
    String? id,
    String? customerId,
    String? officerActorId,
    String? orgId,
    DateTime? checkInAt,
    double? checkInLatitude,
    double? checkInLongitude,
    int? checkInGpsAccuracyMeters,
    DateTime? checkOutAt,
    double? checkOutLatitude,
    double? checkOutLongitude,
    int? durationMinutes,
    String? status,
    String? visitType,
    String? objective,
    String? discussionSummary,
    String? outcome,
    String? outcomeStatus,
    String? followUpNotes,
    DateTime? followUpDate,
    String? notes,
    List<VisitProduct>? products,
    List<VisitAttachment>? attachments,
    String? customerName,
    String? officerName,
    String? adminStatus,
    String? adminNotes,
    String? flagReason,
    String? weeklyPlanItemId,
    DateTime? createdAt,
  }) {
    return VisitModel(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      officerActorId: officerActorId ?? this.officerActorId,
      orgId: orgId ?? this.orgId,
      checkInAt: checkInAt ?? this.checkInAt,
      checkInLatitude: checkInLatitude ?? this.checkInLatitude,
      checkInLongitude: checkInLongitude ?? this.checkInLongitude,
      checkInGpsAccuracyMeters:
          checkInGpsAccuracyMeters ?? this.checkInGpsAccuracyMeters,
      checkOutAt: checkOutAt ?? this.checkOutAt,
      checkOutLatitude: checkOutLatitude ?? this.checkOutLatitude,
      checkOutLongitude: checkOutLongitude ?? this.checkOutLongitude,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      status: status ?? this.status,
      visitType: visitType ?? this.visitType,
      objective: objective ?? this.objective,
      discussionSummary: discussionSummary ?? this.discussionSummary,
      outcome: outcome ?? this.outcome,
      outcomeStatus: outcomeStatus ?? this.outcomeStatus,
      followUpNotes: followUpNotes ?? this.followUpNotes,
      followUpDate: followUpDate ?? this.followUpDate,
      notes: notes ?? this.notes,
      products: products ?? this.products,
      attachments: attachments ?? this.attachments,
      customerName: customerName ?? this.customerName,
      officerName: officerName ?? this.officerName,
      adminStatus: adminStatus ?? this.adminStatus,
      adminNotes: adminNotes ?? this.adminNotes,
      flagReason: flagReason ?? this.flagReason,
      weeklyPlanItemId: weeklyPlanItemId ?? this.weeklyPlanItemId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
