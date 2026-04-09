import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/promotion_entity.dart';
import '../repositories/promotion_feed_repository.dart';

class CreatePromotionFeedParams {
  final String title;
  final String? body;
  final String? updateType;
  final String? targetSegment;
  final bool sendInApp;
  final bool sendWhatsapp;
  final bool sendSms;

  const CreatePromotionFeedParams({
    required this.title,
    this.body,
    this.updateType,
    this.targetSegment,
    required this.sendInApp,
    required this.sendWhatsapp,
    required this.sendSms,
  });
}

class CreatePromotionFeedUseCase
    implements UseCase<PromotionEntity, CreatePromotionFeedParams> {
  final PromotionFeedRepository repository;
  CreatePromotionFeedUseCase(this.repository);

  @override
  Future<Either<Failure, PromotionEntity>> call(
    CreatePromotionFeedParams p,
  ) async {
    // -- Validation gate --
    // No validation rules configured

    return repository.create(
      PromotionEntity(
        id: '',
        title: p.title.trim(),
        body: p.body?.trim(),
        updateType: p.updateType?.trim(),
        targetSegment: p.targetSegment?.trim(),
        sendInApp: p.sendInApp,
        sendWhatsapp: p.sendWhatsapp,
        sendSms: p.sendSms,
        status: '',
        createdAt: DateTime.now(),
      ),
    );
  }
}
