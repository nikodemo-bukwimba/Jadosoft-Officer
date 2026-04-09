import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/app_notification_entity.dart';
import '../repositories/notification_inbox_repository.dart';

class UpdateNotificationInboxParams {
  final AppNotificationEntity entity;
  const UpdateNotificationInboxParams({required this.entity});
}

class UpdateNotificationInboxUseCase implements UseCase<AppNotificationEntity, UpdateNotificationInboxParams> {
  final NotificationInboxRepository repository;
  UpdateNotificationInboxUseCase(this.repository);

  @override
  Future<Either<Failure, AppNotificationEntity>> call(UpdateNotificationInboxParams p) async {
    return repository.update(p.entity);
  }
}
