import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'pages/search_course_page.dart';
import 'services/api_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const StudyTrackApp());
}

class StudyTrackApp extends StatelessWidget {
  const StudyTrackApp({super.key, this.apiServiceFactory});

  final ApiService Function()? apiServiceFactory;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StudyTrack',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: SearchCoursePage(apiServiceFactory: apiServiceFactory),
    );
  }
}
