import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/weekly_plan_entity.dart';
import '../repositories/weekly_plan_repository.dart';

class SubmitWeeklyPlanParams {
  final String id;
  const SubmitWeeklyPlanParams({required this.id});
}

class SubmitWeeklyPlanUseCase
    implements UseCase<WeeklyPlanEntity, SubmitWeeklyPlanParams> {
  final WeeklyPlanRepository repository;
  SubmitWeeklyPlanUseCase(this.repository);

  @override
  Future<Either<Failure, WeeklyPlanEntity>> call(
      SubmitWeeklyPlanParams p) async {
    return repository.submit(p.id);
  }
}