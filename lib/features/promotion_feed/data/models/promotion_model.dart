import '../../domain/entities/promotion_entity.dart';

class PromotionModel extends PromotionEntity {
  const PromotionModel({
    required super.id,
    required super.title,
    required super.body,
    required super.updateType,
    required super.targetSegment,
    required super.sendInApp,
    required super.sendWhatsapp,
    required super.sendSms,
    required super.status,
    required super.createdAt,
  });

  factory PromotionModel.fromJson(Map<String, dynamic> json) {
    return PromotionModel(
      id: json['id'] as String,
      title: json['title'] as String,
      body: json['body'] as String?,
      updateType: json['update_type'] as String?,
      targetSegment: json['target_segment'] as String?,
      sendInApp: json['send_in_app'] as bool? ?? false,
      sendWhatsapp: json['send_whatsapp'] as bool? ?? false,
      sendSms: json['send_sms'] as bool? ?? false,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
      'id': id,
      'title': title,
      'body': body,
      'update_type': updateType,
      'target_segment': targetSegment,
      'send_in_app': sendInApp,
      'send_whatsapp': sendWhatsapp,
      'send_sms': sendSms,
      'status': status,
      'created_at': createdAt.toIso8601String(),
  };

  factory PromotionModel.fromEntity(PromotionEntity entity) {
    return PromotionModel(
      id: entity.id,
      title: entity.title,
      body: entity.body,
      updateType: entity.updateType,
      targetSegment: entity.targetSegment,
      sendInApp: entity.sendInApp,
      sendWhatsapp: entity.sendWhatsapp,
      sendSms: entity.sendSms,
      status: entity.status,
      createdAt: entity.createdAt,
    );
  }
}
