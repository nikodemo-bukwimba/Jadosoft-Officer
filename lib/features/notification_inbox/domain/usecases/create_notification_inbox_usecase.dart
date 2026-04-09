import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/app_notification_entity.dart';
import '../repositories/notification_inbox_repository.dart';

class CreateNotificationInboxParams {
  final String title;
  final String? body;
  final String type;
  final bool isRead;
  final String? actionUrl;

  const CreateNotificationInboxParams({
    required this.title,
    this.body,
    required this.type,
    required this.isRead,
    this.actionUrl,
  });
}

class CreateNotificationInboxUseCase
    implements UseCase<AppNotificationEntity, CreateNotificationInboxParams> {
  final NotificationInboxRepository repository;
  CreateNotificationInboxUseCase(this.repository);

  @override
  Future<Either<Failure, AppNotificationEntity>> call(
    CreateNotificationInboxParams p,
  ) async {
    // -- Validation gate --
    // No validation rules configured

    return repository.create(
      AppNotificationEntity(
        id: '',
        title: p.title.trim(),
        body: p.body?.trim(),
        type: p.type.trim(),
        isRead: p.isRead,
        actionUrl: p.actionUrl?.trim(),
        createdAt: DateTime.now(),
      ),
    );
  }
}
