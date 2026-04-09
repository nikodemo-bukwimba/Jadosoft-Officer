import 'package:dartz/dartz.dart';
import 'package:jadosoft_officer/core/error/failures.dart';
import 'package:jadosoft_officer/core/usecase/usecase.dart';
import 'package:jadosoft_officer/features/officer_dashboard/domain/providers/visit_data_provider.dart';
import 'package:jadosoft_officer/features/visit/domain/entities/visit_entity.dart';
import 'package:jadosoft_officer/features/visit/domain/usecases/get_all_visit_usecase.dart';

class VisitDataProviderImpl implements VisitDataProvider {
  final GetAllVisitUseCase _useCase;

  VisitDataProviderImpl({required GetAllVisitUseCase repository})
      : _useCase = repository;

  @override
  Future<Either<Failure, List<VisitEntity>>> getAll() =>
      _useCase(NoParams());
}