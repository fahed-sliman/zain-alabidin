import 'package:flutter_test/flutter_test.dart';

import 'package:my_masjid/core/constants/app_assets.dart';
import 'package:my_masjid/models/announcement_model.dart';

void main() {
  group('AnnouncementModel.fromJson', () {
    test('parses the parent-feed shape with attachments', () {
      final model = AnnouncementModel.fromJson(<String, dynamic>{
        'id': 'a1',
        'subject': 'محاضرة الجمعة',
        'description': 'تفاصيل المحاضرة',
        'publishedAt': '2026-09-04',
        'category': 'أخبار',
        'isPinned': true,
        'attachments': <dynamic>[
          <String, dynamic>{'url': 'assets/images/announcement_1.png'},
        ],
      });

      expect(model.id, 'a1');
      expect(model.title, 'محاضرة الجمعة');
      expect(model.content, 'تفاصيل المحاضرة');
      expect(model.date, '04/09/2026');
      expect(model.category, 'أخبار');
      expect(model.isPinned, isTrue);
      expect(model.imageUrl, 'assets/images/announcement_1.png');
      expect(model.coverImage, 'assets/images/announcement_1.png');
    });

    test('accepts a string attachment and snake_case keys', () {
      final model = AnnouncementModel.fromJson(<String, dynamic>{
        'id': 'a2',
        'title': 'عنوان',
        'body': 'نص',
        'created_at': '2026-08-31',
        'image_url': 'assets/images/announcement_1.png',
        'type': 'عام',
        'is_pinned': '1',
      });

      expect(model.title, 'عنوان');
      expect(model.content, 'نص');
      expect(model.date, '31/08/2026');
      expect(model.imageUrl, 'assets/images/announcement_1.png');
      expect(model.category, 'عام');
      expect(model.isPinned, isTrue);
    });

    test('falls back to the mosque logo when no image exists', () {
      final model = AnnouncementModel.fromJson(<String, dynamic>{
        'id': 'a3',
        'title': 'بدون صورة',
        'content': '...',
      });

      expect(model.imageUrl, '');
      expect(model.coverImage, AppAssets.mosqueLogo);
    });

    test('applies tolerant defaults', () {
      final model = AnnouncementModel.fromJson(const <String, dynamic>{});

      expect(model, const AnnouncementModel.empty());
    });
  });

  group('toJson', () {
    test('round-trips through fromJson', () {
      const model = AnnouncementModel(
        id: 'a4',
        title: 'عنوان',
        content: 'محتوى',
        date: '04/09/2026',
        imageUrl: 'assets/images/announcement_1.png',
        category: 'أخبار',
        isPinned: true,
      );

      expect(AnnouncementModel.fromJson(model.toJson()), model);
    });
  });
}
