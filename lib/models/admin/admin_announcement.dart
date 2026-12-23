import 'package:equatable/equatable.dart';

import '../../core/config/app_config.dart';
import '../../core/utils/date_time_ext.dart';
import '../../core/utils/json_reader.dart';
import '../announcement_model.dart';

class AdminAnnouncement extends Equatable {
  final String id;
  final String title;
  final String content;
  final String date;
  final String category;
  final bool isPinned;
  final String imageUrl;

  const AdminAnnouncement({
    required this.id,
    required this.title,
    this.content = '',
    this.date = '',
    this.category = '',
    this.isPinned = false,
    this.imageUrl = '',
  });

  factory AdminAnnouncement.fromJson(Map<String, dynamic> json) {
    final rawAttachments = json['attachments'];
    final attachmentUrl = rawAttachments is List && rawAttachments.isNotEmpty
        ? _attachmentUrl(rawAttachments.first)
        : '';
    return AdminAnnouncement(
      id: jsonString(json, ['id']),
      title: jsonString(json, ['title', 'subject']),
      content: jsonString(json, ['content', 'description', 'body']),
      date: displayDate(
        jsonString(json, [
          'date',
          'publishedAt',
          'published_at',
          'createdAt',
          'created_at',
          'updatedAt',
          'updated_at',
        ]),
      ),
      category: jsonString(json, ['category', 'type', 'audience']),
      isPinned: jsonBool(json, ['isPinned', 'is_pinned', 'pinned']),
      imageUrl: attachmentUrl.isNotEmpty
          ? attachmentUrl
          : AppConfig.resolveUrl(
              jsonString(json, [
                'imageUrl',
                'image_url',
                'imagePath',
                'image_path',
                'image',
                'coverImage',
                'cover_image',
              ]),
            ),
    );
  }

  static String _attachmentUrl(dynamic attachment) {
    if (attachment is String) return AppConfig.resolveUrl(attachment);
    if (attachment is Map) {
      final json = attachment.cast<String, dynamic>();
      return AppConfig.resolveUrl(
        jsonString(json, [
          'filePath',
          'file_path',
          'url',
          'path',
          'imageUrl',
          'image_url',
        ]),
      );
    }
    return '';
  }

  /// Admin view of the one shared announcement model/parser.
  factory AdminAnnouncement.fromAnnouncement(AnnouncementModel announcement) {
    return AdminAnnouncement(
      id: announcement.id,
      title: announcement.title,
      content: announcement.content,
      date: announcement.date,
      category: announcement.category,
      isPinned: announcement.isPinned,
      imageUrl: announcement.imageUrl,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'date': date,
      'category': category,
      'isPinned': isPinned,
      'imageUrl': imageUrl,
    };
  }

  @override
  List<Object?> get props => [
        id,
        title,
        content,
        date,
        category,
        isPinned,
        imageUrl,
      ];
}
