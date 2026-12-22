import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_masjid/core/network/api_client.dart';
import 'package:my_masjid/data/repositories/notes_repository.dart';

import '../support/fakes.dart';

/// Captures the outgoing request and returns a canned HTTP response.
class _RecordingHttpAdapter implements HttpClientAdapter {
  _RecordingHttpAdapter({this.body = '[]'});

  final String body;
  RequestOptions? lastRequest;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastRequest = options;
    return ResponseBody.fromString(
      body,
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('ApiNotesRepository', () {
    test('calls /parent-notes/student with the active student header', () async {
      final authService = FakeAuthService(token: 'jwt-token', studentId: '7');
      final api = ApiClient(authService: authService);
      final adapter = _RecordingHttpAdapter(
        body: '''
        [
          {
            "teacher": {"id": 3, "name": "Teacher One"},
            "date": "2026-10-06T13:37:18.787Z",
            "content": "Please review the last verses.",
            "session": null
          }
        ]
        ''',
      );
      api.dio.httpClientAdapter = adapter;

      final notes = await ApiNotesRepository(api: api).fetchNotes();

      expect(adapter.lastRequest?.path, '/parent-notes/student');
      expect(adapter.lastRequest?.headers['Authorization'], 'Bearer jwt-token');
      expect(adapter.lastRequest?.headers['x-student-id'], '7');
      expect(notes, hasLength(1));
      expect(notes.single.teacherId, '3');
      expect(notes.single.teacherName, 'Teacher One');
      expect(notes.single.content, 'Please review the last verses.');
      expect(notes.single.date, isNotEmpty);
    });

    test('parses a session-scoped note shape as well', () async {
      final authService = FakeAuthService(token: 'jwt-token', studentId: '1');
      final api = ApiClient(authService: authService);
      api.dio.httpClientAdapter = _RecordingHttpAdapter(
        body: '''
        [
          {
            "teacher": {"id": 4, "name": "Teacher Two"},
            "date": "2026-10-07",
            "content": "Excellent participation.",
            "session": {"id": 12, "date": "2026-10-07"}
          }
        ]
        ''',
      );

      final notes = await ApiNotesRepository(api: api).fetchNotes();

      expect(notes, hasLength(1));
      expect(notes.single.date, '07/10/2026');
      expect(notes.single.content, 'Excellent participation.');
    });

    test('omits x-student-id when no child is selected', () async {
      final authService = FakeAuthService(token: 'jwt-token');
      final api = ApiClient(authService: authService);
      final adapter = _RecordingHttpAdapter();
      api.dio.httpClientAdapter = adapter;

      await ApiNotesRepository(api: api).fetchNotes();

      expect(adapter.lastRequest?.headers['Authorization'], 'Bearer jwt-token');
      expect(adapter.lastRequest?.headers.containsKey('x-student-id'), isFalse);
    });
  });
}
