class CourseTask {
  final String id;
  final String courseCode;
  final String courseName;
  final String taskTitle;
  final String subtitle;
  final String description;
  final String priority;
  final String status;
  final int weightPercentage;
  final DateTime deadline;
  final List<String> tags;
  final int checklistPercentage;

  const CourseTask({
    required this.id,
    required this.courseCode,
    required this.courseName,
    required this.taskTitle,
    required this.subtitle,
    required this.description,
    required this.priority,
    required this.status,
    required this.weightPercentage,
    required this.deadline,
    required this.tags,
    required this.checklistPercentage,
  });

  factory CourseTask.fromJson(Map<String, dynamic> json) {
    return CourseTask(
      id: json['_id']?.toString() ?? '',
      courseCode: json['course_code'] ?? '',
      courseName: json['course_name'] ?? '',
      taskTitle: json['task_title'] ?? '',
      subtitle: json['subtitle'] ?? '',
      description: json['description'] ?? '',
      priority: json['priority'] ?? 'Sedang',
      status: json['status'] ?? 'Belum Dimulai',
      weightPercentage: (json['weight_percentage'] as num?)?.toInt() ?? 0,
      deadline: DateTime.parse(json['deadline'].toString()),
      tags: List<String>.from(json['tags'] ?? []),
      checklistPercentage: (json['checklist_percentage'] as num?)?.toInt() ?? 0,
    );
  }

  bool get isCompleted => status == 'Selesai';

  bool get isOverdue => !isCompleted && deadline.isBefore(DateTime.now());
}
