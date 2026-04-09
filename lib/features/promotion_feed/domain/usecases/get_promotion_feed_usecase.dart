import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/promotion_entity.dart';
import '../repositories/promotion_feed_repository.dart';

class GetPromotionFeedParams {
  final String id;
  const GetPromotionFeedParams({required this.id});
}

class GetPromotionFeedUseCase implements UseCase<PromotionEntity, GetPromotionFeedParams> {
  final PromotionFeedRepository repository;
  GetPromotionFeedUseCase(this.repository);

  @override
  Future<Either<Failure, PromotionEntity>> call(GetPromotionFeedParams p) =>
      repository.getById(p.id);
}
