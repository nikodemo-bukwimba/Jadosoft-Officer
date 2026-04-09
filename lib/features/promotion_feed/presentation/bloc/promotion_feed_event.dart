import '../../domain/entities/promotion_entity.dart';
import '../../domain/usecases/create_promotion_feed_usecase.dart';

abstract class PromotionFeedEvent {}

class PromotionFeedLoadAllRequested extends PromotionFeedEvent {}

class PromotionFeedLoadOneRequested extends PromotionFeedEvent {
  final String id;
  PromotionFeedLoadOneRequested(this.id);
}

class PromotionFeedCreateRequested extends PromotionFeedEvent {
  final CreatePromotionFeedParams params;
  PromotionFeedCreateRequested(this.params);
}

class PromotionFeedUpdateRequested extends PromotionFeedEvent {
  final PromotionEntity entity;
  PromotionFeedUpdateRequested(this.entity);
}

class PromotionFeedDeleteRequested extends PromotionFeedEvent {
  final String id;
  PromotionFeedDeleteRequested(this.id);
}

class PromotionFeedFormReset extends PromotionFeedEvent {}
