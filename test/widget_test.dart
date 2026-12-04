import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:studytrack/main.dart';
import 'package:studytrack/services/api_service.dart';

ApiService _fakeApiService() {
  return ApiService(
    client: MockClient((request) async {
      return http.Response(
        jsonEncode({'success': true, 'count': 0, 'data': []}),
        200,
      );
    }),
  );
}

void main() {
  testWidgets('StudyTrackApp dapat ditampilkan', (WidgetTester tester) async {
    await tester.pumpWidget(StudyTrackApp(apiServiceFactory: _fakeApiService));

    expect(find.byType(StudyTrackApp), findsOneWidget);
  });

  testWidgets('StudyTrack tidak menampilkan halaman capaian', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(StudyTrackApp(apiServiceFactory: _fakeApiService));

    expect(find.text('Capaian'), findsNothing);
    expect(find.text('Tambah Tugas'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Form tambah tugas menampilkan validasi wajib', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(StudyTrackApp(apiServiceFactory: _fakeApiService));
    await tester.tap(find.text('Tambah Tugas'));
    await tester.pumpAndSettle();

    expect(find.text('Informasi Tugas'), findsOneWidget);
    expect(find.text('Pilih Lampiran'), findsOneWidget);
    await tester.ensureVisible(find.text('Simpan Tugas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan Tugas'));
    await tester.pump();

    expect(find.text('Wajib diisi'), findsNWidgets(7));
    expect(tester.takeException(), isNull);
  });
}
