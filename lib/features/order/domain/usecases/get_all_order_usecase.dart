// get_all_order_usecase.dart
import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/order_entity.dart';
import '../repositories/order_repository.dart';

class GetAllOrderParams {
  final String? actorId;
  final String? status;
  const GetAllOrderParams({this.actorId, this.status});
}

class GetAllOrderUseCase {
  final OrderRepository repository;
  GetAllOrderUseCase(this.repository);

  Future<Either<Failure, List<OrderEntity>>> call(GetAllOrderParams p) =>
      repository.getAll(actorId: p.actorId, status: p.status);
}