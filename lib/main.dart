import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'pages/search_course_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const StudyTrackApp());
}

class StudyTrackApp extends StatelessWidget {
  const StudyTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StudyTrack',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const SearchCoursePage(),
    );
  }
}
