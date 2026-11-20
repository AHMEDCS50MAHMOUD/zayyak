import 'package:zayyak/features/notifications/domain/entities/notification.dart';

class NotificationModel extends AppNotification {
  const NotificationModel({
    required super.id,
    required super.userId,
    required super.type,
    required super.title,
    required super.body,
    required super.isRead,
    required super.createdAt,
    super.relatedId,
    super.relatedType,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id:          json['id'] as String,
      userId:      json['user_id'] as String,
      type:        NotificationType.fromString(json['type'] as String),
      title:       json['title'] as String,
      body:        json['body'] as String,
      isRead:      json['is_read'] as bool,
      createdAt:   DateTime.parse(json['created_at'] as String).toLocal(),
      relatedId:   json['related_id'] as String?,
      relatedType: json['related_type'] as String?,
    );
  }
}
