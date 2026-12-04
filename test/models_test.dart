import 'package:flutter_test/flutter_test.dart';
import 'package:studytrack/models/course_task.dart';

void main() {
  test('CourseTask memetakan checklist, lampiran, dan dosen', () {
    final task = CourseTask.fromJson({
      '_id': 'task-1',
      'course_code': 'INF-438',
      'course_name': 'Kriptografi',
      'task_title': 'Tugas Kriptografi',
      'priority': 'Tinggi',
      'status': 'Sedang Dikerjakan',
      'deadline': '2026-12-03T23:59:00Z',
      'checklist_percentage': 50,
      'lecturer': {
        'name': 'Prof. Wardhana',
        'department': 'Computer Science',
        'office_hours': 'Thu 2-4 PM',
        'contact': 'lecturer@example.edu',
      },
      'checklists': [
        {
          'item_id': 'check-1',
          'title': 'Implementasi AES',
          'is_completed': true,
        },
        {'item_id': 'check-2', 'title': 'Laporan', 'is_completed': false},
      ],
      'attachments': [
        {
          'file_id': 'attachment-1',
          'file_name': 'brief.pdf',
          'file_type': 'PDF',
          'file_size': '2 MB',
          'local_path': 'uploads/brief.pdf',
        },
      ],
    });

    expect(task.id, 'task-1');
    expect(task.checklistPercentage, 50);
    expect(
      task.checklists.singleWhere((item) => item.isCompleted).itemId,
      'check-1',
    );
    expect(task.attachments.single.fileName, 'brief.pdf');
    expect(task.lecturer.contact, 'lecturer@example.edu');
  });

}
