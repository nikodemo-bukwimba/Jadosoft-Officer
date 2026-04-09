import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/weekly_plan_entity.dart';
import '../repositories/weekly_plan_repository.dart';
import '../value_objects/weekly_plan_status.dart';

/// Officer-scoped domain service.
/// Only transitions an officer can perform: draft→submitted, rejected→submitted.
class WeeklyPlanDomainService {
  final WeeklyPlanRepository repository;

  WeeklyPlanDomainService({required this.repository});

  Future<Either<Failure, WeeklyPlanEntity>> submit(String id) async {
    final loadResult = await repository.getById(id);
    return loadResult.fold(Left.new, (entity) {
      final current = WeeklyPlanStatusX.fromString(entity.status);
      if (!current.canTransitionTo(WeeklyPlanStatus.submitted)) {
        return Left(
          ValidationFailure(
            'Cannot submit a plan with status "${current.displayName}"',
          ),
        );
      }
      return repository.submit(id);
    });
  }
}