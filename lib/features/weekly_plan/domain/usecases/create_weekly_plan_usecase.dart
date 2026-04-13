import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/weekly_plan_entity.dart';
import '../repositories/weekly_plan_repository.dart';

class CreateWeeklyPlanParams {
  final DateTime weekStartDate;
  final String? objectives;
  final String? notes;
  final List<WeeklyPlanItemEntity> items;

  const CreateWeeklyPlanParams({
    required this.weekStartDate,
    this.objectives,
    this.notes,
    this.items = const [],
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
        officerActorId: '',
        weekStartDate: p.weekStartDate,
        weekEndDate: p.weekStartDate.add(const Duration(days: 6)),
        objectives: p.objectives?.trim(),
        notes: p.notes?.trim(),
        status: 'draft',
        items: p.items,
      ),
    );
  }
}