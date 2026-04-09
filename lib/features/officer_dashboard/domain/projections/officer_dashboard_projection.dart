import 'package:equatable/equatable.dart';
import '../../../visit/domain/entities/visit_entity.dart';
import '../../../daily_report/domain/entities/daily_report_entity.dart';

class OfficerDashboardProjection extends Equatable {
  final int visitsToday;
  final int visitsThisWeek;
  final int totalCustomers;
  final int pendingPlan;
  final List<DailyReportEntity> reportStatus;
  final List<VisitEntity> recentVisits;
  final DateTime generatedAt;

  const OfficerDashboardProjection({
    required this.visitsToday,
    required this.visitsThisWeek,
    required this.totalCustomers,
    required this.pendingPlan,
    required this.reportStatus,
    required this.recentVisits,
    required this.generatedAt,
  });

  @override
  List<Object?> get props => [
        visitsToday,
        visitsThisWeek,
        totalCustomers,
        pendingPlan,
        reportStatus,
        recentVisits,
        generatedAt,
      ];
}