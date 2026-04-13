import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/paginated_response.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/customer_entity.dart';
import '../repositories/customer_repository.dart';

class GetAllCustomerParams {
  final String? officerId;
  const GetAllCustomerParams({this.officerId});
}

class GetAllCustomerUseCase
    implements UseCase<PaginatedResponse<CustomerEntity>, GetAllCustomerParams> {
  final CustomerRepository repository;
  GetAllCustomerUseCase(this.repository);

  @override
  Future<Either<Failure, PaginatedResponse<CustomerEntity>>> call(
    GetAllCustomerParams p,
  ) => repository.getAll(officerId: p.officerId);
}
