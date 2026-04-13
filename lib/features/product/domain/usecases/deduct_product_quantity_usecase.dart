// deduct_product_quantity_usecase.dart — Officer App
// ─────────────────────────────────────────────────────────────
// In the officer app, inventory deduction is handled server-side
// by the Nexora admin order endpoint (POST /commerce/orgs/{id}/orders/admin).
// This stub satisfies the injection_container dependency only.
// ─────────────────────────────────────────────────────────────

import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/product_repository.dart';

class DeductProductQuantityParams {
  final String productId;
  final int quantity;
  const DeductProductQuantityParams({
    required this.productId,
    required this.quantity,
  });
}

class DeductProductQuantityUseCase
    implements UseCase<void, DeductProductQuantityParams> {
  // ignore: unused_field
  final ProductRepository repository;
  DeductProductQuantityUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(DeductProductQuantityParams p) async {
    // No-op: Nexora deducts inventory server-side on order creation.
    return const Right(null);
  }
}