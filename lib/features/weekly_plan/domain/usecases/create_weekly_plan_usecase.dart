import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/weekly_plan_entity.dart';
import '../repositories/weekly_plan_repository.dart';

class CreateWeeklyPlanParams {
  final DateTime weekStart;
  final DateTime weekEnd;
  final List<String>? plannedCustomerIds;
  final String? plannedActivities;
  final String? notes;

  const CreateWeeklyPlanParams({
    required this.weekStart,
    required this.weekEnd,
    this.plannedCustomerIds,
    this.plannedActivities,
    this.notes,
  });
}

class CreateWeeklyPlanUseCase
    implements UseCase<WeeklyPlanEntity, CreateWeeklyPlanParams> {
  final WeeklyPlanRepository repository;
  CreateWeeklyPlanUseCase(this.repository);

  @override
  Future<Either<Failure, WeeklyPlanEntity>> call(
      CreateWeeklyPlanParams p) async {
    return repository.create(
      WeeklyPlanEntity(
        id: '',
        officerId: '', // injected server-side from auth token
        weekStart: p.weekStart,
        weekEnd: p.weekEnd,
        plannedCustomerIds: p.plannedCustomerIds,
        plannedActivities: p.plannedActivities?.trim(),
        notes: p.notes?.trim(),
        status: '',
        submittedAt: null,
        reviewedAt: null,
        createdAt: DateTime.now(),
      ),
    );
  }
}