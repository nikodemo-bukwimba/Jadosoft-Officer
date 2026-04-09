import '../../domain/entities/promotion_entity.dart';

abstract class PromotionFeedState {}

class PromotionFeedInitial          extends PromotionFeedState {}
class PromotionFeedLoading           extends PromotionFeedState {}

class PromotionFeedListLoaded extends PromotionFeedState {
  final List<PromotionEntity> items;
  PromotionFeedListLoaded(this.items);
}

class PromotionFeedDetailLoaded extends PromotionFeedState {
  final PromotionEntity item;
  PromotionFeedDetailLoaded(this.item);
}

class PromotionFeedOperationSuccess extends PromotionFeedState {
  final String message;
  PromotionFeedOperationSuccess(this.message);
}

class PromotionFeedEmpty extends PromotionFeedState {}

class PromotionFeedFailure extends PromotionFeedState {
  final String message;
  PromotionFeedFailure(this.message);
}
