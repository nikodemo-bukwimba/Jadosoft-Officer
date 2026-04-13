// mark_order_paid_usecase.dart — Officer App
// Officers do not mark orders as paid (that is an admin action).
// This stub exists for injection_container compatibility only.
import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/order_entity.dart';
import '../repositories/order_repository.dart';

class MarkOrderPaidParams {
  final String orderId;
  final String actorId;
  final String? paymentRef;
  const MarkOrderPaidParams({
    required this.orderId,
    required this.actorId,
    this.paymentRef,
  });
}

class MarkOrderPaidUseCase
    implements UseCase<OrderEntity, MarkOrderPaidParams> {
  final OrderRepository repository;
  MarkOrderPaidUseCase(this.repository);

  @override
  Future<Either<Failure, OrderEntity>> call(MarkOrderPaidParams p) async {
    // Officers cannot mark orders paid — return current state
    return repository.getById(p.orderId);
  }
}
