import 'package:flutter_test/flutter_test.dart';
import 'package:studytrack/main.dart';

void main() {
  testWidgets('StudyTrackApp dapat ditampilkan', (WidgetTester tester) async {
    await tester.pumpWidget(const StudyTrackApp());

    expect(find.byType(StudyTrackApp), findsOneWidget);
  });
}
