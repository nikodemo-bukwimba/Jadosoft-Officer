import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/promotion_entity.dart';
import '../repositories/promotion_feed_repository.dart';

class UpdatePromotionFeedParams {
  final PromotionEntity entity;
  const UpdatePromotionFeedParams({required this.entity});
}

class UpdatePromotionFeedUseCase implements UseCase<PromotionEntity, UpdatePromotionFeedParams> {
  final PromotionFeedRepository repository;
  UpdatePromotionFeedUseCase(this.repository);

  @override
  Future<Either<Failure, PromotionEntity>> call(UpdatePromotionFeedParams p) async {
    return repository.update(p.entity);
  }
}
