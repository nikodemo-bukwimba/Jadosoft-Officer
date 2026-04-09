import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/app_notification_entity.dart';
import '../repositories/notification_inbox_repository.dart';

class GetNotificationInboxParams {
  final String id;
  const GetNotificationInboxParams({required this.id});
}

class GetNotificationInboxUseCase implements UseCase<AppNotificationEntity, GetNotificationInboxParams> {
  final NotificationInboxRepository repository;
  GetNotificationInboxUseCase(this.repository);

  @override
  Future<Either<Failure, AppNotificationEntity>> call(GetNotificationInboxParams p) =>
      repository.getById(p.id);
}
