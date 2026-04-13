import 'package:equatable/equatable.dart';

class WeeklyPlanItemEntity extends Equatable {
  final String? id;
  final String? customerId;
  final String? customerName;
  final String? title;
  final String? objective;
  final DateTime plannedDate;
  final String? plannedStartTime;
  final String? plannedEndTime;
  final String? notes;
  final String status;

  const WeeklyPlanItemEntity({
    this.id,
    this.customerId,
    this.customerName,
    this.title,
    this.objective,
    required this.plannedDate,
    this.plannedStartTime,
    this.plannedEndTime,
    this.notes,
    this.status = 'planned',
  });

  WeeklyPlanItemEntity copyWith({
    String? id,
    String? customerId,
    String? customerName,
    String? title,
    String? objective,
    DateTime? plannedDate,
    String? plannedStartTime,
    String? plannedEndTime,
    String? notes,
    String? status,
  }) => WeeklyPlanItemEntity(
    id: id ?? this.id,
    customerId: customerId ?? this.customerId,
    customerName: customerName ?? this.customerName,
    title: title ?? this.title,
    objective: objective ?? this.objective,
    plannedDate: plannedDate ?? this.plannedDate,
    plannedStartTime: plannedStartTime ?? this.plannedStartTime,
    plannedEndTime: plannedEndTime ?? this.plannedEndTime,
    notes: notes ?? this.notes,
    status: status ?? this.status,
  );

  @override
  List<Object?> get props => [id, customerId, plannedDate, status];
}

class WeeklyPlanEntity extends Equatable {
  final String id;
  final String officerActorId;
  final DateTime weekStartDate;
  final DateTime weekEndDate;
  final String? objectives;
  final String? notes;
  final String status;
  final DateTime? submittedAt;
  final DateTime? approvedAt;
  final DateTime? rejectedAt;
  final String? rejectionReason;
  final List<WeeklyPlanItemEntity> items;
  final DateTime? createdAt;

  const WeeklyPlanEntity({
    required this.id,
    required this.officerActorId,
    required this.weekStartDate,
    required this.weekEndDate,
    this.objectives,
    this.notes,
    required this.status,
    this.submittedAt,
    this.approvedAt,
    this.rejectedAt,
    this.rejectionReason,
    this.items = const [],
    this.createdAt,
  });

  WeeklyPlanEntity copyWith({
    String? id,
    String? officerActorId,
    DateTime? weekStartDate,
    DateTime? weekEndDate,
    String? objectives,
    String? notes,
    String? status,
    DateTime? submittedAt,
    DateTime? approvedAt,
    DateTime? rejectedAt,
    String? rejectionReason,
    List<WeeklyPlanItemEntity>? items,
    DateTime? createdAt,
  }) => WeeklyPlanEntity(
    id: id ?? this.id,
    officerActorId: officerActorId ?? this.officerActorId,
    weekStartDate: weekStartDate ?? this.weekStartDate,
    weekEndDate: weekEndDate ?? this.weekEndDate,
    objectives: objectives ?? this.objectives,
    notes: notes ?? this.notes,
    status: status ?? this.status,
    submittedAt: submittedAt ?? this.submittedAt,
    approvedAt: approvedAt ?? this.approvedAt,
    rejectedAt: rejectedAt ?? this.rejectedAt,
    rejectionReason: rejectionReason ?? this.rejectionReason,
    items: items ?? this.items,
    createdAt: createdAt ?? this.createdAt,
  );

  @override
  List<Object?> get props => [id, officerActorId, weekStartDate, status];
}
