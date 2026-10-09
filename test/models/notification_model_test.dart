import 'package:flutter_test/flutter_test.dart';

import 'package:my_masjid/models/notification_model.dart';

void main() {
  group('NotificationModel.fromJson', () {
    test('parses the notification payload', () {
      final model = NotificationModel.fromJson(<String, dynamic>{
        'id': 'n1',
        'title': 'تنبيه',
        'body': 'نص التنبيه',
        'type': 'info',
        'isRead': false,
        'readAt': '',
        'createdAt': '2026-09-04',
      });

      expect(model.id, 'n1');
      expect(model.title, 'تنبيه');
      expect(model.body, 'نص التنبيه');
      expect(model.type, 'info');
      expect(model.isRead, isFalse);
      expect(model.date, '04/09/2026');
    });

    test('accepts alternate keys for body and read flag', () {
      final model = NotificationModel.fromJson(<String, dynamic>{
        'id': 'n2',
        'subject': 'عنوان',
        'message': 'رسالة',
        'category': 'system',
        'read': '1',
        'read_at': '2026-09-05',
        'date': '2026-09-04',
      });

      expect(model.title, 'عنوان');
      expect(model.body, 'رسالة');
      expect(model.type, 'system');
      expect(model.isRead, isTrue);
      expect(model.readAt, '2026-09-05');
      expect(model.createdAt, '2026-09-04');
      expect(model.date, '04/09/2026');
    });

    test('applies tolerant defaults', () {
      expect(
        NotificationModel.fromJson(const <String, dynamic>{}),
        const NotificationModel.empty(),
      );
    });
  });

  group('toJson', () {
    test('round-trips through fromJson', () {
      const model = NotificationModel(
        id: 'n3',
        title: 'عنوان',
        body: 'نص',
        type: 'info',
        isRead: true,
        readAt: '05/09/2026',
        createdAt: '04/09/2026',
      );

      expect(NotificationModel.fromJson(model.toJson()), model);
    });
  });
}
