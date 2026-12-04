import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:studytrack/services/api_service.dart';

void main() {
  test('createTask mengirim POST dan memetakan tugas dari respons', () async {
    late http.Request capturedRequest;
    final service = ApiService(
      client: MockClient((request) async {
        capturedRequest = request;
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              '_id': 'task-created',
              'course_code': 'INF-101',
              'course_name': 'Pemrograman',
              'task_title': 'Latihan CRUD',
              'priority': 'Sedang',
              'status': 'Belum Dimulai',
              'deadline': '2026-12-11T00:00:00.000Z',
            },
          }),
          201,
        );
      }),
    );
    addTearDown(service.dispose);

    final task = await service.createTask({
      'course_code': 'INF-101',
      'course_name': 'Pemrograman',
      'task_title': 'Latihan CRUD',
    });

    expect(capturedRequest.method, 'POST');
    expect(capturedRequest.url.path, '/api/tasks');
    expect(jsonDecode(capturedRequest.body)['task_title'], 'Latihan CRUD');
    expect(task.id, 'task-created');
  });

  test('updateTask mengirim PATCH ke ID tugas yang sesuai', () async {
    late http.Request capturedRequest;
    final service = ApiService(
      client: MockClient((request) async {
        capturedRequest = request;
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              '_id': 'task-123',
              'course_code': 'INF-101',
              'course_name': 'Pemrograman',
              'task_title': 'Judul baru',
              'priority': 'Sedang',
              'status': 'Belum Dimulai',
              'deadline': '2026-12-11T00:00:00.000Z',
            },
          }),
          200,
        );
      }),
    );
    addTearDown(service.dispose);

    final task = await service.updateTask('task-123', {
      'task_title': 'Judul baru',
    });

    expect(capturedRequest.method, 'PATCH');
    expect(capturedRequest.url.path, '/api/tasks/task-123');
    expect(task.taskTitle, 'Judul baru');
  });

  test('uploadAttachment mengirim file sebagai multipart ke tugas', () async {
    late http.BaseRequest capturedRequest;
    final service = ApiService(
      client: MockClient((request) async {
        capturedRequest = request;
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              '_id': 'task-123',
              'course_code': 'INF-101',
              'course_name': 'Pemrograman',
              'task_title': 'Tugas dengan lampiran',
              'priority': 'Sedang',
              'status': 'Belum Dimulai',
              'deadline': '2026-12-11T00:00:00.000Z',
              'attachments': [
                {
                  'file_id': 'att-1',
                  'file_name': 'materi.pdf',
                  'file_type': 'PDF',
                  'file_size': '4 B',
                  'local_path': 'uploads/materi.pdf',
                },
              ],
            },
          }),
          201,
        );
      }),
    );
    addTearDown(service.dispose);

    final task = await service.uploadAttachment(
      'task-123',
      fileName: 'materi.pdf',
      fileSize: 4,
      fileStream: Stream<List<int>>.value([1, 2, 3, 4]),
    );

    expect(capturedRequest, isA<http.Request>());
    final request = capturedRequest as http.Request;
    expect(request.url.path, '/api/tasks/task-123/attachments');
    expect(
      request.headers['content-type'],
      startsWith('multipart/form-data; boundary='),
    );
    final body = latin1.decode(request.bodyBytes);
    expect(body, contains('name="file"; filename="materi.pdf"'));
    expect(task.attachments.single.fileName, 'materi.pdf');
  });
}
