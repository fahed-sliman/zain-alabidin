import 'package:flutter_test/flutter_test.dart';

import 'package:my_masjid/models/teacher_note.dart';

void main() {
  group('TeacherNote.fromJson', () {
    test('parses the nested teacher shape', () {
      final note = TeacherNote.fromJson(<String, dynamic>{
        'teacher': <String, dynamic>{'id': 't1', 'name': 'الأستاذ خالد'},
        'date': '2026-09-04',
        'content': 'الطالب متميز',
      });

      expect(note.teacherId, 't1');
      expect(note.teacherName, 'الأستاذ خالد');
      expect(note.date, '04/09/2026');
      expect(note.content, 'الطالب متميز');
    });

    test('accepts the author alias and alternate keys', () {
      final note = TeacherNote.fromJson(<String, dynamic>{
        'author': <String, dynamic>{
          'teacher_id': 't2',
          'full_name': 'الأستاذة هدى',
        },
        'created_at': '2026-08-31T21:00:00.000Z',
        'text': 'ملاحظة',
      });

      expect(note.teacherId, 't2');
      expect(note.teacherName, 'الأستاذة هدى');
      expect(note.date, matches(RegExp(r'^\d{1,2}/\d{1,2}/\d{4}$')));
      expect(note.content, 'ملاحظة');
    });

    test('defaults to empty values', () {
      expect(
        TeacherNote.fromJson(const <String, dynamic>{}),
        const TeacherNote(),
      );
    });
  });

  group('toJson', () {
    test('round-trips through fromJson', () {
      const note = TeacherNote(
        teacherId: 't9',
        teacherName: 'معلم',
        date: '04/09/2026',
        content: 'نص',
      );

      expect(TeacherNote.fromJson(note.toJson()), note);
    });
  });
}
