class NotificationReceivedWebhookPayload {
  final String event;
  final String notificationId;
  final String title;
  final String body;
  final String type;

  const NotificationReceivedWebhookPayload({
    required this.event,
    required this.notificationId,
    required this.title,
    required this.body,
    required this.type,
  });

  factory NotificationReceivedWebhookPayload.fromJson(Map<String, dynamic> json) {
    return NotificationReceivedWebhookPayload(
      event: json['event'] as String,
      notificationId: json['notification_id'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      type: json['type'] as String,
    );
  }
}
