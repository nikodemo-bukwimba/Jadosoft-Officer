import '../../domain/entities/app_notification_entity.dart';
import '../../domain/usecases/create_notification_inbox_usecase.dart';

abstract class NotificationInboxEvent {}

class NotificationInboxLoadAllRequested extends NotificationInboxEvent {}

class NotificationInboxLoadOneRequested extends NotificationInboxEvent {
  final String id;
  NotificationInboxLoadOneRequested(this.id);
}

class NotificationInboxCreateRequested extends NotificationInboxEvent {
  final CreateNotificationInboxParams params;
  NotificationInboxCreateRequested(this.params);
}

class NotificationInboxUpdateRequested extends NotificationInboxEvent {
  final AppNotificationEntity entity;
  NotificationInboxUpdateRequested(this.entity);
}

class NotificationInboxDeleteRequested extends NotificationInboxEvent {
  final String id;
  NotificationInboxDeleteRequested(this.id);
}

class NotificationInboxFormReset extends NotificationInboxEvent {}
