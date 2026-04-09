import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../models/notification_received_webhook_payload.dart';

class PushNotificationWebhookHandler {
  PushNotificationWebhookHandler();

  /// Routes incoming webhook to the appropriate handler by event type.
  Future<Either<Failure, void>> handle(Map<String, dynamic> data) async {
    try {
      final event = data['event'] as String?;
      if (event == null) {
        return Left(ValidationFailure('Missing event field in webhook payload'));
      }

      switch (event) {
      case 'notification.received':
        final payload = NotificationReceivedWebhookPayload.fromJson(data);
        await _handleNotificationReceived(payload);
        break;
        default:
          return Left(ValidationFailure('Unknown webhook event: ' + event));
      }

      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<void> _handleNotificationReceived(NotificationReceivedWebhookPayload payload) async {
    // TODO: implement handler for notification.received
  }
}
