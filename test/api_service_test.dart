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
}
