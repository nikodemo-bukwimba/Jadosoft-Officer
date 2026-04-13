import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/visit_entity.dart';
import '../repositories/visit_repository.dart';

class VisitDomainService {
  final VisitRepository repository;

  VisitDomainService({required this.repository});

  Future<Either<Failure, VisitEntity>> checkOut({
    required String id,
    required VisitEntity entity,
  }) async {
    return repository.checkOut(id, entity);
  }
}
