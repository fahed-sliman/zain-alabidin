import 'package:equatable/equatable.dart';

import '../core/config/app_config.dart';
import '../core/constants/app_assets.dart';
import '../core/utils/date_time_ext.dart';
import '../core/utils/json_reader.dart';

/// Announcement cover as stored by the API.
///
/// The dashboard uses `attachments[]`, the parent feed uses
/// `firstAttachment`, and local mocks use an asset path — all three are
/// normalised here (decision D10, assumption A3).
class AnnouncementModel extends Equatable {
  final String id;
  final String title;
  final String content;
  final String date;
  final String imageUrl;
  final String category;
  final bool isPinned;

  const AnnouncementModel({
    required this.id,
    required this.title,
    required this.content,
    this.date = '',
    this.imageUrl = '',
    this.category = '',
    this.isPinned = false,
  });

  const AnnouncementModel.empty()
    : id = '',
      title = '',
      content = '',
      date = '',
      imageUrl = '',
      category = '',
      isPinned = false;

  factory AnnouncementModel.fromJson(Map<String, dynamic> json) {
    final rawAttachments = json['attachments'];
    final cover = rawAttachments is List && rawAttachments.isNotEmpty
        ? _attachmentUrl(rawAttachments.first)
        : '';
    final firstAttachment = jsonObject(json, ['firstAttachment', 'first_attachment']);
    final firstAttachmentUrl = firstAttachment.isEmpty
        ? ''
        : jsonString(firstAttachment, ['filePath', 'file_path', 'url', 'path', 'imageUrl']);

    final resolved = AppConfig.resolveUrl(
      cover.isNotEmpty
          ? cover
          : firstAttachmentUrl.isNotEmpty
              ? firstAttachmentUrl
              : jsonString(json, ['imageUrl', 'image_url', 'image', 'imagePath', 'filePath']),
    );

    return AnnouncementModel(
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
      imageUrl: resolved,
      category: jsonString(json, ['category', 'type', 'audience']),
      isPinned: jsonBool(json, ['isPinned', 'is_pinned', 'pinned']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'date': date,
      'imageUrl': imageUrl,
      'category': category,
      'isPinned': isPinned,
    };
  }

  /// Falls back to the mosque logo when nothing usable was returned.
  String get coverImage => imageUrl.isEmpty ? AppAssets.mosqueLogo : imageUrl;

  static String _attachmentUrl(dynamic attachment) {
    if (attachment is String) return AppConfig.resolveUrl(attachment);
    if (attachment is Map) {
      final json = attachment.cast<String, dynamic>();
      return AppConfig.resolveUrl(
        jsonString(json, ['filePath', 'file_path', 'url', 'path', 'imageUrl', 'image_url']),
      );
    }
    return '';
  }

  @override
  List<Object?> get props => [
    id,
    title,
    content,
    date,
    imageUrl,
    category,
    isPinned,
  ];
}
