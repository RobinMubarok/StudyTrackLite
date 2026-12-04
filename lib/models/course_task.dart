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
  final Lecturer lecturer;
  final List<ChecklistItem> checklists;
  final List<TaskAttachment> attachments;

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
    required this.lecturer,
    required this.checklists,
    required this.attachments,
  });

  factory CourseTask.fromJson(Map<String, dynamic> json) {
    final lecturerJson = json['lecturer'] is Map
        ? Map<String, dynamic>.from(json['lecturer'] as Map)
        : <String, dynamic>{};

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
      lecturer: Lecturer.fromJson(lecturerJson),
      checklists: (json['checklists'] as List? ?? [])
          .map(
            (item) =>
                ChecklistItem.fromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList(),
      attachments: (json['attachments'] as List? ?? [])
          .map(
            (item) =>
                TaskAttachment.fromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList(),
    );
  }

  bool get isCompleted => status == 'Selesai';

  bool get isOverdue => !isCompleted && deadline.isBefore(DateTime.now());
}

class Lecturer {
  const Lecturer({
    this.name = '',
    this.department = '',
    this.officeHours = '',
    this.contact = '',
  });

  final String name;
  final String department;
  final String officeHours;
  final String contact;

  factory Lecturer.fromJson(Map<String, dynamic> json) {
    return Lecturer(
      name: json['name']?.toString() ?? '',
      department: json['department']?.toString() ?? '',
      officeHours: json['office_hours']?.toString() ?? '',
      contact: json['contact']?.toString() ?? '',
    );
  }
}

class ChecklistItem {
  const ChecklistItem({
    required this.itemId,
    required this.title,
    required this.isCompleted,
  });

  final String itemId;
  final String title;
  final bool isCompleted;

  factory ChecklistItem.fromJson(Map<String, dynamic> json) {
    return ChecklistItem(
      itemId: json['item_id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      isCompleted: json['is_completed'] == true,
    );
  }
}

class TaskAttachment {
  const TaskAttachment({
    required this.fileId,
    required this.fileName,
    required this.fileType,
    required this.fileSize,
    required this.localPath,
  });

  final String fileId;
  final String fileName;
  final String fileType;
  final String fileSize;
  final String localPath;

  factory TaskAttachment.fromJson(Map<String, dynamic> json) {
    return TaskAttachment(
      fileId: json['file_id']?.toString() ?? '',
      fileName: json['file_name']?.toString() ?? '',
      fileType: json['file_type']?.toString() ?? '',
      fileSize: json['file_size']?.toString() ?? '',
      localPath: json['local_path']?.toString() ?? '',
    );
  }
}
