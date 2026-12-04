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

    try {
      final response = await _client
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 15));

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Format respons backend tidak valid.');
      }

      if (response.statusCode == 200 && decoded['success'] == true) {
        final data = decoded['data'];

        if (data is! List) {
          throw const FormatException(
            'Data tugas tidak ditemukan dalam respons.',
          );
        }

        return data
            .map((item) => CourseTask.fromJson(item as Map<String, dynamic>))
            .toList();
      }

      throw Exception(decoded['message'] ?? 'Gagal mengambil data tugas.');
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

  void dispose() {
    _client.close();
  }
}
