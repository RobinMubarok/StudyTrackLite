import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/constants/app_colors.dart';
import '../core/widgets/clay_button.dart';
import '../core/widgets/clay_card.dart';
import '../core/widgets/clay_chip.dart';
import '../models/course_task.dart';
import '../services/api_service.dart';
import 'task_form_page.dart';

class CourseTaskDetailPage extends StatefulWidget {
  const CourseTaskDetailPage({super.key, required this.taskId});

  final String taskId;

  @override
  State<CourseTaskDetailPage> createState() => _CourseTaskDetailPageState();
}

class _CourseTaskDetailPageState extends State<CourseTaskDetailPage> {
  final ApiService _apiService = ApiService();

  CourseTask? _task;
  bool _isLoading = true;
  bool _isUpdating = false;
  bool _hasChanges = false;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadTask();
  }

  @override
  void dispose() {
    _apiService.dispose();
    super.dispose();
  }

  Future<void> _loadTask() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final task = await _apiService.fetchTaskDetail(widget.taskId);
      if (!mounted) return;
      setState(() {
        _task = task;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = error.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _updateTask(Future<CourseTask> Function() update) async {
    if (_isUpdating) return;
    setState(() => _isUpdating = true);
    try {
      final updatedTask = await update();
      if (!mounted) return;
      setState(() {
        _task = updatedTask;
        _isUpdating = false;
        _hasChanges = true;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _isUpdating = false);
      _showMessage(error.toString());
    }
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Hapus tugas?'),
        content: const Text(
          'Tugas ini dan lampirannya akan dihapus dari StudyTrack.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Hapus',
              style: TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _isUpdating = true);
    try {
      await _apiService.deleteTask(widget.taskId);
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      setState(() => _isUpdating = false);
      _showMessage(error.toString());
    }
  }

  Future<void> _editTask() async {
    final task = _task;
    if (task == null || _isUpdating) return;

    final updatedTask = await Navigator.of(context).push<CourseTask>(
      MaterialPageRoute(builder: (_) => TaskFormPage(task: task)),
    );
    if (updatedTask != null && mounted) {
      setState(() {
        _task = updatedTask;
        _hasChanges = true;
      });
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.terracotta,
      ),
    );
  }

  Color _priorityColor(String priority) {
    switch (priority) {
      case 'Tinggi':
        return AppColors.terracotta;
      case 'Rendah':
        return AppColors.sage;
      default:
        return AppColors.mustard;
    }
  }

  String _formatDeadline(DateTime value) {
    final date = value.toLocal();
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '${date.day} ${months[date.month - 1]} ${date.year} • $hour.$minute';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: IconButton(
          onPressed: () => Navigator.pop(context, _hasChanges),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Detail Tugas'),
        actions: [
          IconButton(
            onPressed: _isUpdating ? null : _editTask,
            tooltip: 'Edit tugas',
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.terracotta),
            )
          : _loadError != null
          ? _buildError()
          : _buildDetails(_task!),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 58,
              color: AppColors.terracotta,
            ),
            const SizedBox(height: 14),
            const Text(
              'Detail tugas tidak dapat dimuat',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _loadError!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadTask,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetails(CourseTask task) {
    final priorityColor = _priorityColor(task.priority);
    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 34),
          children: [
            ClayCard(
              color: AppColors.surface,
              padding: const EdgeInsets.all(20),
              radius: 27,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ClayChip(
                        label: task.courseName,
                        isSelected: false,
                        onTap: () {},
                      ),
                      _Tag(label: task.priority, color: priorityColor),
                      _Tag(
                        label: task.status,
                        color: task.isCompleted
                            ? AppColors.sage
                            : AppColors.mustard,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    task.taskTitle,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  if (task.subtitle.isNotEmpty) ...[
                    const SizedBox(height: 7),
                    Text(
                      task.subtitle,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_month_rounded,
                        color: AppColors.terracotta,
                        size: 22,
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          _formatDeadline(task.deadline),
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        'Bobot ${task.weightPercentage}%',
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  if (task.description.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    Text(
                      task.description,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        height: 1.5,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Checklist',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Text(
                  '${task.checklistPercentage}% selesai',
                  style: const TextStyle(
                    color: AppColors.sage,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClayCard(
              color: AppColors.surface,
              padding: const EdgeInsets.symmetric(vertical: 5),
              radius: 24,
              child: task.checklists.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(18),
                      child: Text(
                        'Belum ada checklist untuk tugas ini.',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    )
                  : Column(
                      children: task.checklists.map((item) {
                        return CheckboxListTile(
                          value: item.isCompleted,
                          onChanged: _isUpdating || task.isCompleted
                              ? null
                              : (value) => _updateTask(
                                  () => _apiService.toggleChecklist(
                                    task.id,
                                    item.itemId,
                                    value ?? false,
                                  ),
                                ),
                          activeColor: AppColors.sage,
                          controlAffinity: ListTileControlAffinity.leading,
                          title: Text(
                            item.title,
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              decoration: item.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
            ),
            const SizedBox(height: 22),
            Text('Lampiran', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            ClayCard(
              color: AppColors.surface,
              padding: const EdgeInsets.all(16),
              radius: 23,
              child: task.attachments.isEmpty
                  ? const Text(
                      'Belum ada lampiran.',
                      style: TextStyle(color: AppColors.textSecondary),
                    )
                  : Column(
                      children: task.attachments.map((attachment) {
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(
                            Icons.insert_drive_file_rounded,
                            color: AppColors.terracotta,
                          ),
                          title: Text(
                            attachment.fileName,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            '${attachment.fileType} • ${attachment.fileSize}',
                          ),
                        );
                      }).toList(),
                    ),
            ),
            const SizedBox(height: 22),
            Text(
              'Dosen Pengampu',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            _buildLecturer(task.lecturer),
            const SizedBox(height: 24),
            if (!task.isCompleted)
              ClayButton(
                label: 'Tandai Selesai',
                icon: Icons.check_circle_outline_rounded,
                backgroundColor: AppColors.sage,
                onPressed: _isUpdating
                    ? null
                    : () => _updateTask(
                        () => _apiService.markTaskCompleted(task.id),
                      ),
                isFullWidth: true,
                height: 54,
              ),
            const SizedBox(height: 12),
            ClayButton(
              label: 'Hapus Tugas',
              icon: Icons.delete_outline_rounded,
              backgroundColor: AppColors.surfaceSoft,
              foregroundColor: AppColors.danger,
              onPressed: _isUpdating ? null : _confirmDelete,
              isFullWidth: true,
              height: 52,
            ),
          ],
        ),
        if (_isUpdating)
          Positioned.fill(
            child: ColoredBox(
              color: AppColors.background.withValues(alpha: 0.35),
              child: const Center(
                child: CircularProgressIndicator(color: AppColors.terracotta),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildLecturer(Lecturer lecturer) {
    return ClayCard(
      color: AppColors.surface,
      padding: const EdgeInsets.all(17),
      radius: 23,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.terracotta.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(17),
            ),
            child: const Icon(
              Icons.person_rounded,
              color: AppColors.terracotta,
              size: 27,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lecturer.name.isEmpty
                      ? 'Informasi dosen belum tersedia'
                      : lecturer.name,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (lecturer.department.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    lecturer.department,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ],
                if (lecturer.officeHours.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Konsultasi: ${lecturer.officeHours}',
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ],
                if (lecturer.contact.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: () async {
                      await Clipboard.setData(
                        ClipboardData(text: lecturer.contact),
                      );
                      if (mounted) _showMessage('Kontak dosen disalin.');
                    },
                    child: Text(
                      lecturer.contact,
                      style: const TextStyle(
                        color: AppColors.terracotta,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color == AppColors.mustard ? AppColors.textPrimary : color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
