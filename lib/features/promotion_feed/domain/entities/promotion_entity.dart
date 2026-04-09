import 'package:equatable/equatable.dart';

class PromotionEntity extends Equatable {
  final String id;
  final String title;
  final String? body;
  final String? updateType;
  final String? targetSegment;
  final bool sendInApp;
  final bool sendWhatsapp;
  final bool sendSms;
  final String status;
  final DateTime createdAt;

  const PromotionEntity({
    required this.id,
    required this.title,
    this.body,
    this.updateType,
    this.targetSegment,
    required this.sendInApp,
    required this.sendWhatsapp,
    required this.sendSms,
    required this.status,
    required this.createdAt,
  });

  PromotionEntity copyWith({
    String? id,
    String? title,
    String? body,
    String? updateType,
    String? targetSegment,
    bool? sendInApp,
    bool? sendWhatsapp,
    bool? sendSms,
    String? status,
    DateTime? createdAt,
  }) {
    return PromotionEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      updateType: updateType ?? this.updateType,
      targetSegment: targetSegment ?? this.targetSegment,
      sendInApp: sendInApp ?? this.sendInApp,
      sendWhatsapp: sendWhatsapp ?? this.sendWhatsapp,
      sendSms: sendSms ?? this.sendSms,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [id, title, body, updateType, targetSegment, sendInApp, sendWhatsapp, sendSms, status, createdAt];
}
