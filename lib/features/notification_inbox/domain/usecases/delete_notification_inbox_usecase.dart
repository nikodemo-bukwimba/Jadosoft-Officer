import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/notification_inbox_repository.dart';

class DeleteNotificationInboxParams {
  final String id;
  const DeleteNotificationInboxParams({required this.id});
}

class DeleteNotificationInboxUseCase implements UseCase<void, DeleteNotificationInboxParams> {
  final NotificationInboxRepository repository;
  DeleteNotificationInboxUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(DeleteNotificationInboxParams p) =>
      repository.delete(p.id);
}
