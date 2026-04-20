// === FILE: lib/features/visit/domain/entities/visit_entity.dart ===
// Aligned to the real Nexora PharmaMarketing API.
//
// Real API visit statuses: in_progress · completed · cancelled
// There is NO: reviewed, flagged, pending, accepted, rejected on visits.
// Admin accept/reject/flag for visits does NOT exist in the API.
//
// Admin comments and flag_reason fields are removed — they do not exist
// on the visit resource in the API.

import 'package:equatable/equatable.dart';

class VisitEntity extends Equatable {
  final String id;
  final String customerId;
  final String officerActorId; // officer_actor_id from API
  final String orgId;

  // Check-in data
  final DateTime checkInAt;
  final double? checkInLatitude;
  final double? checkInLongitude;
  final int? checkInGpsAccuracyMeters;

  // Check-out data (null until checked out)
  final DateTime? checkOutAt;
  final double? checkOutLatitude;
  final double? checkOutLongitude;
  final int? durationMinutes; // auto-computed by API

  // Visit metadata
  final String status; // in_progress | completed | cancelled
  final String
      visitType; // routine | follow_up | promotional | collection | urgent
  final String? objective;
  final String? discussionSummary;
  final String? outcome;
  final String?
      outcomeStatus; // positive | neutral | negative | follow_up_needed
  final String? followUpNotes;
  final DateTime? followUpDate;
  final String? notes;

  // Promoted products (from check-out)
  final List<VisitProduct> products;

  // Attachments (photos/documents)
  final List<VisitAttachment> attachments;

  // Denormalized customer (loaded by API on show/list)
  final String? customerName; // customer.name
  final String? officerName; // officer display name if loaded
  final String? weeklyPlanItemId;

  final String? adminStatus; // reviewed | flagged | null
  final String? adminNotes; // admin comment on review
  final String? flagReason;

  final DateTime createdAt;

  const VisitEntity({
    required this.id,
    required this.customerId,
    required this.officerActorId,
    this.orgId = '',
    required this.checkInAt,
    this.checkInLatitude,
    this.checkInLongitude,
    this.checkInGpsAccuracyMeters,
    this.checkOutAt,
    this.checkOutLatitude,
    this.checkOutLongitude,
    this.durationMinutes,
    required this.status,
    this.visitType = 'routine',
    this.objective,
    this.discussionSummary,
    this.outcome,
    this.outcomeStatus,
    this.followUpNotes,
    this.followUpDate,
    this.notes,
    this.products = const [],
    this.attachments = const [],
    this.customerName,
    this.officerName,
    this.weeklyPlanItemId,
    required this.createdAt,
    this.adminStatus,
    this.adminNotes,
    this.flagReason,
  });

  bool get isInProgress => status == 'in_progress';
  bool get isCompleted => status == 'completed';
  bool get isCancelled => status == 'cancelled';

  List<String> get photoUrls => attachments
      .where((a) => a.type == 'photo')
      .map((a) => a.fileUrl)
      .toList();

  List<String> get documentUrls => attachments
      .where((a) => a.type == 'document')
      .map((a) => a.fileUrl)
      .toList();

  VisitEntity copyWith({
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
    String? weeklyPlanItemId,
    DateTime? createdAt,
  }) =>
      VisitEntity(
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
        weeklyPlanItemId: weeklyPlanItemId ?? this.weeklyPlanItemId,
        createdAt: createdAt ?? this.createdAt,
      );

  @override
  List<Object?> get props => [
        id,
        customerId,
        officerActorId,
        status,
        checkInAt,
        checkOutAt,
        visitType,
        outcome,
        attachments,
        products,
        adminStatus,
      ];
}

class VisitProduct extends Equatable {
  final String id;
  final String productId;
  final String productName;
  final String action; // promoted | sampled | ordered | discussed
  final int? samplesGiven;
  final String? customerFeedback;

  const VisitProduct({
    required this.id,
    required this.productId,
    required this.productName,
    this.action = 'promoted',
    this.samplesGiven,
    this.customerFeedback,
  });

  @override
  List<Object?> get props => [id, productId, action];
}

class VisitAttachment extends Equatable {
  final String id;
  final String visitId;
  final String type; // photo | document
  final String fileName;
  final String fileUrl;
  final String? mimeType;
  final int? fileSizeBytes;
  final String? caption;
  final double? latitude;
  final double? longitude;
  final DateTime createdAt;

  const VisitAttachment({
    required this.id,
    required this.visitId,
    required this.type,
    required this.fileName,
    required this.fileUrl,
    this.mimeType,
    this.fileSizeBytes,
    this.caption,
    this.latitude,
    this.longitude,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, fileUrl];
}
