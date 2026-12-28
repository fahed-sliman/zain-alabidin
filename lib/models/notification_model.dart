import 'package:equatable/equatable.dart';

import '../core/utils/date_time_ext.dart';
import '../core/utils/json_reader.dart';

/// `GET /users/student-notifications` (decision D12 — read-only, no
/// mark-as-read endpoint).
class NotificationModel extends Equatable {
  final String id;
  final String title;
  final String body;
  final String type;
  final bool isRead;
  final String readAt;
  final String createdAt;

  const NotificationModel({
    required this.id,
    required this.title,
    this.body = '',
    this.type = '',
    this.isRead = false,
    this.readAt = '',
    this.createdAt = '',
  });

  const NotificationModel.empty()
    : id = '',
      title = '',
      body = '',
      type = '',
      isRead = false,
      readAt = '',
      createdAt = '';

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: jsonString(json, ['id']),
      title: jsonString(json, ['title', 'subject']),
      body: jsonString(json, ['body', 'message', 'content', 'description']),
      type: jsonString(json, ['type', 'category']),
      isRead: jsonBool(json, ['isRead', 'is_read', 'read']),
      readAt: jsonString(json, ['readAt', 'read_at']),
      createdAt: jsonString(json, ['createdAt', 'created_at', 'date']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'type': type,
      'isRead': isRead,
      'readAt': readAt,
      'createdAt': createdAt,
    };
  }

  String get date => displayDate(createdAt);

  NotificationModel copyWith({
    String? id,
    String? title,
    String? body,
    String? type,
    bool? isRead,
    String? readAt,
    String? createdAt,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      type: type ?? this.type,
      isRead: isRead ?? this.isRead,
      readAt: readAt ?? this.readAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [id, title, body, type, isRead, readAt, createdAt];
}
