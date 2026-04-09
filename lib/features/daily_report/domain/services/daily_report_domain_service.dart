import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/daily_report_entity.dart';
import '../guards/daily_report_transition_guard.dart';
import '../repositories/daily_report_repository.dart';
import '../value_objects/daily_report_status.dart';

class DailyReportDomainService {
  final DailyReportRepository repository;
  final DailyReportTransitionGuard guard;

  DailyReportDomainService({required this.repository, required this.guard});

  Future<Either<Failure, DailyReportEntity>> transition({
    required String id,
    required DailyReportStatus targetStatus,
  }) async {
    switch (targetStatus) {
      case DailyReportStatus.submitted:
        return repository.submit(id);

      default:
        return const Left(ValidationFailure('Transition not supported'));
    }
  }
}