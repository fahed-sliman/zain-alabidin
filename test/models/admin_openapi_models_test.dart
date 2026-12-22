import 'package:flutter_test/flutter_test.dart';
import 'package:my_masjid/models/admin/admin_announcement.dart';
import 'package:my_masjid/models/admin/admin_supervisor.dart';
import 'package:my_masjid/models/announcement_model.dart';

void main() {
  test('AdminSupervisor parses a nested user payload', () {
    final supervisor = AdminSupervisor.fromJson(<String, dynamic>{
      'id': 'admin-1',
      'isActive': true,
      'user': {
        'name': 'عبدالعزيز الحربي',
        'email': 'aziz@masjid.com',
        'phone': '0509998877',
      },
    });

    expect(supervisor.id, 'admin-1');
    expect(supervisor.name, 'عبدالعزيز الحربي');
    expect(supervisor.email, 'aziz@masjid.com');
    expect(supervisor.phone, '0509998877');
    expect(supervisor.role, '');
    expect(supervisor.isActive, isTrue);
  });

  test('AdminSupervisor still reads flat spec-style keys', () {
    final supervisor = AdminSupervisor.fromJson(<String, dynamic>{
      'id': 'admin-2',
      'name': 'ماجد القحطاني',
      'email': 'majed@masjid.com',
      'isActive': false,
    });

    expect(supervisor.name, 'ماجد القحطاني');
    expect(supervisor.isActive, isFalse);
  });

  test('admin and parent announcements tolerate audience and timestamps', () {
    final json = <String, dynamic>{
      'id': 'a1',
      'title': 'اجتماع أولياء الأمور',
      'content': 'اجتماع في المسجد',
      'audience': 'ALL',
      'createdAt': '2026-09-12T10:00:00.000Z',
      'attachments': ['https://example.com/cover.png'],
    };

    final admin = AdminAnnouncement.fromJson(json);
    expect(admin.title, 'اجتماع أولياء الأمور');
    expect(admin.content, 'اجتماع في المسجد');
    expect(admin.category, 'ALL');
    expect(admin.date, isNotEmpty);

    final parent = AnnouncementModel.fromJson(json);
    expect(parent.category, 'ALL');
    expect(parent.imageUrl, 'https://example.com/cover.png');
  });
}
