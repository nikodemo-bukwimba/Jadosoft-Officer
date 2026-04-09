import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../projections/officer_dashboard_projection.dart';
import '../providers/visit_data_provider.dart';
import '../providers/weekly_plan_data_provider.dart';
import '../providers/daily_report_data_provider.dart';
import '../providers/customer_data_provider.dart';
import '../../../visit/domain/entities/visit_entity.dart';
import '../../../weekly_plan/domain/entities/weekly_plan_entity.dart';
import '../../../daily_report/domain/entities/daily_report_entity.dart';
import '../../../customer/domain/entities/customer_entity.dart';

class GetOfficerDashboardUseCase {
  final VisitDataProvider _visitProvider;
  final WeeklyPlanDataProvider _weekly_planProvider;
  final DailyReportDataProvider _daily_reportProvider;
  final CustomerDataProvider _customerProvider;

  GetOfficerDashboardUseCase({
    required VisitDataProvider visitProvider,
    required WeeklyPlanDataProvider weekly_planProvider,
    required DailyReportDataProvider daily_reportProvider,
    required CustomerDataProvider customerProvider,
  })      : _visitProvider = visitProvider,
        _weekly_planProvider = weekly_planProvider,
        _daily_reportProvider = daily_reportProvider,
        _customerProvider = customerProvider;

  Future<Either<Failure, OfficerDashboardProjection>> call() async {
    final visitResult = await _visitProvider.getAll();
    if (visitResult.isLeft()) {
      return visitResult.fold((f) => Left(f), (_) => throw StateError('unreachable'));
    }
    final visitList = visitResult.getOrElse(() => throw StateError('unreachable'));
    final customerResult = await _customerProvider.getAll();
    if (customerResult.isLeft()) {
      return customerResult.fold((f) => Left(f), (_) => throw StateError('unreachable'));
    }
    final customerList = customerResult.getOrElse(() => throw StateError('unreachable'));
    final weekly_planResult = await _weekly_planProvider.getAll();
    if (weekly_planResult.isLeft()) {
      return weekly_planResult.fold((f) => Left(f), (_) => throw StateError('unreachable'));
    }
    final weekly_planList = weekly_planResult.getOrElse(() => throw StateError('unreachable'));
    final daily_reportResult = await _daily_reportProvider.getAll();
    if (daily_reportResult.isLeft()) {
      return daily_reportResult.fold((f) => Left(f), (_) => throw StateError('unreachable'));
    }
    final daily_reportList = daily_reportResult.getOrElse(() => throw StateError('unreachable'));

    final visitsToday = visitList.length;
    final visitsThisWeek = visitList.length;
    final totalCustomers = customerList.length;
    final pendingPlan = weekly_planList.length;
    final sortedreportStatus = List.of(daily_reportList)..sort((a, b) => b.reportDate.compareTo(a.reportDate));
    final reportStatus = sortedreportStatus.take(5).toList();
    final sortedrecentVisits = List.of(visitList)..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final recentVisits = sortedrecentVisits.take(5).toList();

    return Right(OfficerDashboardProjection(
      visitsToday: visitsToday,
      visitsThisWeek: visitsThisWeek,
      totalCustomers: totalCustomers,
      pendingPlan: pendingPlan,
      reportStatus: reportStatus,
      recentVisits: recentVisits,
      generatedAt: DateTime.now(),
    ));
  }
}
