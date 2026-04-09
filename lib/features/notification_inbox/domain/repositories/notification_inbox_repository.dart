import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/app_notification_entity.dart';

abstract class NotificationInboxRepository {
  Future<Either<Failure, List<AppNotificationEntity>>> getAll();
  Future<Either<Failure, AppNotificationEntity>>       getById(String id);
  Future<Either<Failure, AppNotificationEntity>>       create(AppNotificationEntity entity);
  Future<Either<Failure, AppNotificationEntity>>       update(AppNotificationEntity entity);
  Future<Either<Failure, void>>                 delete(String id);
}
