import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/course_task.dart';

class ApiService {
  ApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const String baseUrl = String.fromEnvironment(
    'STUDYTRACK_API_URL',
    defaultValue: 'http://10.0.2.2:3000/api',
  );

  Future<List<CourseTask>> fetchTasks({
    String search = '',
    String status = 'Semua',
  }) async {
    final queryParameters = <String, String>{};

    if (search.trim().isNotEmpty) {
      queryParameters['search'] = search.trim();
    }

    if (status != 'Semua') {
      queryParameters['status'] = status;
    }

    final uri = Uri.parse('$baseUrl/tasks').replace(
      queryParameters: queryParameters.isEmpty ? null : queryParameters,
    );

    final decoded = await _request(uri);
    final data = decoded['data'];
    if (data is! List) {
      throw Exception('Data tugas tidak ditemukan dalam respons.');
    }

    return data
        .map(
          (item) => CourseTask.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
  }

  Future<CourseTask> fetchTaskDetail(String id) async {
    final decoded = await _request(Uri.parse('$baseUrl/tasks/$id'));
    return CourseTask.fromJson(
      Map<String, dynamic>.from(decoded['data'] as Map),
    );
  }

  Future<CourseTask> createTask(Map<String, dynamic> task) async {
    final decoded = await _request(
      Uri.parse('$baseUrl/tasks'),
      method: 'POST',
      body: task,
    );
    return CourseTask.fromJson(
      Map<String, dynamic>.from(decoded['data'] as Map),
    );
  }

  Future<CourseTask> updateTask(
    String taskId,
    Map<String, dynamic> task,
  ) async {
    final decoded = await _request(
      Uri.parse('$baseUrl/tasks/$taskId'),
      method: 'PATCH',
      body: task,
    );
    return CourseTask.fromJson(
      Map<String, dynamic>.from(decoded['data'] as Map),
    );
  }

  Future<CourseTask> uploadAttachment(
    String taskId, {
    required String fileName,
    required int fileSize,
    required Stream<List<int>> fileStream,
  }) async {
    final request =
        http.MultipartRequest(
            'POST',
            Uri.parse('$baseUrl/tasks/$taskId/attachments'),
          )
          ..headers['Accept'] = 'application/json'
          ..files.add(
            http.MultipartFile(
              'file',
              fileStream,
              fileSize,
              filename: fileName,
            ),
          );

    try {
      final streamedResponse = await _client
          .send(request)
          .timeout(const Duration(minutes: 2));
      final response = await http.Response.fromStream(streamedResponse)
          .timeout(const Duration(minutes: 2));
      final decoded = _decodeResponse(response);
      final data = decoded['data'];
      if (data is! Map) {
        throw const FormatException('Data tugas tidak ditemukan.');
      }

      return CourseTask.fromJson(Map<String, dynamic>.from(data));
    } on SocketException {
      throw Exception(
        'Tidak dapat terhubung ke backend. Periksa koneksi dan server.',
      );
    } on TimeoutException {
      throw Exception('Unggah lampiran terlalu lama. Coba lagi.');
    } on FormatException catch (error) {
      throw Exception(error.message);
    }
  }

  Future<CourseTask> toggleChecklist(
    String taskId,
    String itemId,
    bool isCompleted,
  ) async {
    final uri = Uri.parse('$baseUrl/tasks/$taskId/checklist/$itemId');
    final decoded = await _request(
      uri,
      method: 'PATCH',
      body: {'is_completed': isCompleted},
    );
    return CourseTask.fromJson(
      Map<String, dynamic>.from(decoded['data'] as Map),
    );
  }

  Future<CourseTask> markTaskCompleted(String taskId) async {
    final decoded = await _request(
      Uri.parse('$baseUrl/tasks/$taskId/complete'),
      method: 'PATCH',
    );
    return CourseTask.fromJson(
      Map<String, dynamic>.from(decoded['data'] as Map),
    );
  }

  Future<void> deleteTask(String taskId) async {
    await _request(Uri.parse('$baseUrl/tasks/$taskId'), method: 'DELETE');
  }

  Future<Map<String, dynamic>> _request(
    Uri uri, {
    String method = 'GET',
    Map<String, dynamic>? body,
  }) async {
    try {
      final headers = <String, String>{'Accept': 'application/json'};
      if (body != null) {
        headers['Content-Type'] = 'application/json';
      }

      late final http.Response response;
      switch (method) {
        case 'GET':
          response = await _client
              .get(uri, headers: headers)
              .timeout(const Duration(seconds: 15));
          break;
        case 'PATCH':
          response = await _client
              .patch(uri, headers: headers, body: jsonEncode(body ?? {}))
              .timeout(const Duration(seconds: 15));
          break;
        case 'POST':
          response = await _client
              .post(uri, headers: headers, body: jsonEncode(body ?? {}))
              .timeout(const Duration(seconds: 15));
          break;
        case 'DELETE':
          response = await _client
              .delete(uri, headers: headers)
              .timeout(const Duration(seconds: 15));
          break;
        default:
          throw ArgumentError.value(method, 'method', 'Metode tidak didukung');
      }
      return _decodeResponse(response);
    } on SocketException {
      throw Exception(
        'Tidak dapat terhubung ke backend. Periksa koneksi dan server.',
      );
    } on TimeoutException {
      throw Exception('Koneksi ke backend terlalu lama. Coba lagi.');
    } on FormatException catch (e) {
      throw Exception(e.message);
    }
  }

  Map<String, dynamic> _decodeResponse(http.Response response) {
    final decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Format respons backend tidak valid.');
    }

    if (response.statusCode >= 200 &&
        response.statusCode < 300 &&
        decoded['success'] == true) {
      return decoded;
    }

    throw Exception(decoded['message'] ?? 'Permintaan ke backend gagal.');
  }

  void dispose() {
    _client.close();
  }
}
