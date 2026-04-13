import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../value_objects/visit_status.dart';

class VisitTransitionGuard {
  Either<Failure, VisitStatus> validate({
    required VisitStatus current,
    required VisitStatus target,
  }) {
    // Real API only supports: in_progress → completed | cancelled
    final allowed = <VisitStatus, Set<VisitStatus>>{
      VisitStatus.inProgress: {VisitStatus.completed, VisitStatus.cancelled},
      VisitStatus.completed: {},
      VisitStatus.cancelled: {},
    };

    if (!(allowed[current]?.contains(target) ?? false)) {
      return Left(ValidationFailure(
        'Cannot transition from ${current.displayName} to ${target.displayName}',
      ));
    }
    return Right(target);
  }
}