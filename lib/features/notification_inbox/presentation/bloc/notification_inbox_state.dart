import '../../domain/entities/app_notification_entity.dart';

abstract class NotificationInboxState {}

class NotificationInboxInitial          extends NotificationInboxState {}
class NotificationInboxLoading           extends NotificationInboxState {}

class NotificationInboxListLoaded extends NotificationInboxState {
  final List<AppNotificationEntity> items;
  NotificationInboxListLoaded(this.items);
}

class NotificationInboxDetailLoaded extends NotificationInboxState {
  final AppNotificationEntity item;
  NotificationInboxDetailLoaded(this.item);
}

class NotificationInboxOperationSuccess extends NotificationInboxState {
  final String message;
  NotificationInboxOperationSuccess(this.message);
}

class NotificationInboxEmpty extends NotificationInboxState {}

class NotificationInboxFailure extends NotificationInboxState {
  final String message;
  NotificationInboxFailure(this.message);
}
