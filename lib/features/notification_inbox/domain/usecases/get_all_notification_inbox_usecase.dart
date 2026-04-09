import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/app_notification_entity.dart';
import '../repositories/notification_inbox_repository.dart';

class GetAllNotificationInboxUseCase implements UseCase<List<AppNotificationEntity>, NoParams> {
  final NotificationInboxRepository repository;
  GetAllNotificationInboxUseCase(this.repository);

  @override
  Future<Either<Failure, List<AppNotificationEntity>>> call(NoParams _) =>
      repository.getAll();
}
