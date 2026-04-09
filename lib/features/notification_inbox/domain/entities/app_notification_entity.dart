import 'package:equatable/equatable.dart';

class AppNotificationEntity extends Equatable {
  final String id;
  final String title;
  final String? body;
  final String type;
  final bool isRead;
  final String? actionUrl;
  final DateTime createdAt;

  const AppNotificationEntity({
    required this.id,
    required this.title,
    this.body,
    required this.type,
    required this.isRead,
    this.actionUrl,
    required this.createdAt,
  });

  AppNotificationEntity copyWith({
    String? id,
    String? title,
    String? body,
    String? type,
    bool? isRead,
    String? actionUrl,
    DateTime? createdAt,
  }) {
    return AppNotificationEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      type: type ?? this.type,
      isRead: isRead ?? this.isRead,
      actionUrl: actionUrl ?? this.actionUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [id, title, body, type, isRead, actionUrl, createdAt];
}
