import '../../domain/entities/weekly_plan_entity.dart';

class WeeklyPlanItemModel extends WeeklyPlanItemEntity {
  const WeeklyPlanItemModel({
    super.id,
    super.customerId,
    super.customerName,
    super.title,
    super.objective,
    required super.plannedDate,
    super.plannedStartTime,
    super.plannedEndTime,
    super.notes,
    super.status,
  });

  factory WeeklyPlanItemModel.fromJson(Map<String, dynamic> json) =>
      WeeklyPlanItemModel(
        id: json['id']?.toString(),
        customerId: json['customer_id']?.toString(),
        customerName: json['customer_name'] as String?,
        title: json['title'] as String?,
        objective: json['objective'] as String?,
        plannedDate: json['planned_date'] != null
            ? DateTime.parse(json['planned_date'].toString())
            : DateTime.now(),
        plannedStartTime: json['planned_start_time'] as String?,
        plannedEndTime: json['planned_end_time'] as String?,
        notes: json['notes'] as String?,
        status: json['status'] as String? ?? 'planned',
      );

  Map<String, dynamic> toJson() => {
        if (customerId != null) 'customer_id': customerId,
        if (customerName != null) 'customer_name': customerName,
        if (title != null) 'title': title,
        if (objective != null) 'objective': objective,
        'planned_date':
            '${plannedDate.year}-${plannedDate.month.toString().padLeft(2, '0')}-${plannedDate.day.toString().padLeft(2, '0')}',
        if (plannedStartTime != null) 'planned_start_time': plannedStartTime,
        if (plannedEndTime != null) 'planned_end_time': plannedEndTime,
        if (notes != null) 'notes': notes,
        if (customerId != null) 'item_type': 'customer_visit',
        // 'item_type': customerId != null ? 'customer_visit' : 'general',
      };

  factory WeeklyPlanItemModel.fromEntity(WeeklyPlanItemEntity e) =>
      WeeklyPlanItemModel(
        id: e.id,
        customerId: e.customerId,
        customerName: e.customerName,
        title: e.title,
        objective: e.objective,
        plannedDate: e.plannedDate,
        plannedStartTime: e.plannedStartTime,
        plannedEndTime: e.plannedEndTime,
        notes: e.notes,
        status: e.status,
      );
}

class WeeklyPlanModel extends WeeklyPlanEntity {
  const WeeklyPlanModel({
    required super.id,
    required super.officerActorId,
    required super.weekStartDate,
    required super.weekEndDate,
    super.objectives,
    super.notes,
    required super.status,
    super.submittedAt,
    super.approvedAt,
    super.rejectedAt,
    super.rejectionReason,
    super.items,
    super.createdAt,
  });

  factory WeeklyPlanModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? [];
    return WeeklyPlanModel(
      id: json['id']?.toString() ?? '',
      officerActorId: json['officer_actor_id']?.toString() ?? '',
      weekStartDate: json['week_start_date'] != null
          ? DateTime.parse(json['week_start_date'].toString())
          : DateTime.now(),
      weekEndDate: json['week_end_date'] != null
          ? DateTime.parse(json['week_end_date'].toString())
          : DateTime.now(),
      objectives: json['objectives'] as String?,
      notes: json['notes'] as String?,
      status: json['status'] as String? ?? 'draft',
      submittedAt: json['submitted_at'] != null
          ? DateTime.parse(json['submitted_at'].toString())
          : null,
      approvedAt: json['approved_at'] != null
          ? DateTime.parse(json['approved_at'].toString())
          : null,
      rejectedAt: json['rejected_at'] != null
          ? DateTime.parse(json['rejected_at'].toString())
          : null,
      rejectionReason: json['rejection_reason'] as String?,
      items: rawItems
          .map((e) => WeeklyPlanItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'week_start_date':
            '${weekStartDate.year}-${weekStartDate.month.toString().padLeft(2, '0')}-${weekStartDate.day.toString().padLeft(2, '0')}',
        if (objectives != null) 'objectives': objectives,
        if (notes != null) 'notes': notes,
        if (items.isNotEmpty)
          'items': items
              .map((e) => WeeklyPlanItemModel.fromEntity(e).toJson())
              .toList(),
      };

  factory WeeklyPlanModel.fromEntity(WeeklyPlanEntity e) => WeeklyPlanModel(
        id: e.id,
        officerActorId: e.officerActorId,
        weekStartDate: e.weekStartDate,
        weekEndDate: e.weekEndDate,
        objectives: e.objectives,
        notes: e.notes,
        status: e.status,
        submittedAt: e.submittedAt,
        approvedAt: e.approvedAt,
        rejectedAt: e.rejectedAt,
        rejectionReason: e.rejectionReason,
        items: e.items,
        createdAt: e.createdAt,
      );
}
