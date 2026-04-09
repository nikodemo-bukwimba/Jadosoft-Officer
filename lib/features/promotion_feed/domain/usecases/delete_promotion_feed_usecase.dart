import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/promotion_feed_repository.dart';

class DeletePromotionFeedParams {
  final String id;
  const DeletePromotionFeedParams({required this.id});
}

class DeletePromotionFeedUseCase implements UseCase<void, DeletePromotionFeedParams> {
  final PromotionFeedRepository repository;
  DeletePromotionFeedUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(DeletePromotionFeedParams p) =>
      repository.delete(p.id);
}
