import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/widgets/clay_button.dart';
import '../core/widgets/clay_card.dart';
import '../models/course_task.dart';
import '../services/api_service.dart';

class TaskFormPage extends StatefulWidget {
  const TaskFormPage({super.key, this.task});

  final CourseTask? task;

  @override
  State<TaskFormPage> createState() => _TaskFormPageState();
}

class _TaskFormPageState extends State<TaskFormPage> {
  final _formKey = GlobalKey<FormState>();
  final ApiService _apiService = ApiService();
  final List<_PendingAttachment> _pendingAttachments = [];

  late final TextEditingController _courseNameController;
  late final TextEditingController _courseCodeController;
  late final TextEditingController _titleController;
  late final TextEditingController _subtitleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _weightController;
  late final TextEditingController _tagsController;
  late final TextEditingController _lecturerNameController;
  late final TextEditingController _departmentController;
  late final TextEditingController _officeHoursController;
  late final TextEditingController _lecturerContactController;

  late DateTime _deadline;
  late String _priority;
  late String _status;
  CourseTask? _savedTask;
  bool _isSaving = false;

  bool get _isEditing => widget.task != null;

  @override
  void initState() {
    super.initState();
    final task = widget.task;
    _savedTask = task;
    _courseNameController = TextEditingController(text: task?.courseName ?? '');
    _courseCodeController = TextEditingController(text: task?.courseCode ?? '');
    _titleController = TextEditingController(text: task?.taskTitle ?? '');
    _subtitleController = TextEditingController(text: task?.subtitle ?? '');
    _descriptionController = TextEditingController(
      text: task?.description ?? '',
    );
    _weightController = TextEditingController(
      text: (task?.weightPercentage ?? 10).toString(),
    );
    _tagsController = TextEditingController(text: task?.tags.join(', ') ?? '');
    _lecturerNameController = TextEditingController(
      text: task?.lecturer.name ?? '',
    );
    _departmentController = TextEditingController(
      text: task?.lecturer.department ?? '',
    );
    _officeHoursController = TextEditingController(
      text: task?.lecturer.officeHours ?? '',
    );
    _lecturerContactController = TextEditingController(
      text: task?.lecturer.contact ?? '',
    );
    _deadline =
        task?.deadline.toLocal() ?? DateTime.now().add(const Duration(days: 7));
    _priority = task?.priority ?? 'Sedang';
    _status = task?.status ?? 'Belum Dimulai';
  }

  @override
  void dispose() {
    _courseNameController.dispose();
    _courseCodeController.dispose();
    _titleController.dispose();
    _subtitleController.dispose();
    _descriptionController.dispose();
    _weightController.dispose();
    _tagsController.dispose();
    _lecturerNameController.dispose();
    _departmentController.dispose();
    _officeHoursController.dispose();
    _lecturerContactController.dispose();
    _apiService.dispose();
    super.dispose();
  }

  Future<void> _selectDeadline() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _deadline,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(
            primary: AppColors.terracotta,
            surface: AppColors.surface,
          ),
        ),
        child: child!,
      ),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_deadline),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(
            primary: AppColors.terracotta,
            surface: AppColors.surface,
          ),
        ),
        child: child!,
      ),
    );
    if (time == null || !mounted) return;
    setState(() {
      _deadline = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> _pickAttachments() async {
    if (_isSaving) return;

    try {
      final files = await FilePicker.pickFiles(type: FileType.any);
      if (!mounted || files.isEmpty) return;

      final selectedFiles = <_PendingAttachment>[];
      final rejectedFiles = <String>[];
      for (final file in files) {
        final size = file.lengthSync() ?? await file.length();
        if (size == null || size > 25 * 1024 * 1024) {
          rejectedFiles.add(file.name);
          continue;
        }
        final alreadyAdded = _pendingAttachments.any(
          (attachment) => attachment.file.uri == file.uri,
        );
        if (!alreadyAdded) {
          selectedFiles.add(_PendingAttachment(file: file, size: size));
        }
      }

      if (!mounted) return;
      if (selectedFiles.isNotEmpty) {
        setState(() => _pendingAttachments.addAll(selectedFiles));
      }
      if (rejectedFiles.isNotEmpty) {
        _showMessage(
          'Lampiran harus dapat dibaca dan berukuran maksimal 25 MB: '
          '${rejectedFiles.join(', ')}',
        );
      }
    } catch (error) {
      if (mounted) _showMessage('Gagal memilih lampiran: $error');
    }
  }

  Future<void> _saveTask() async {
    final form = _formKey.currentState;
    if (_isSaving || form == null || !form.validate()) return;

    final tags = _tagsController.text
        .split(',')
        .map((tag) => tag.trim())
        .where((tag) => tag.isNotEmpty)
        .toList();
    final payload = <String, dynamic>{
      'course_name': _courseNameController.text.trim(),
      'course_code': _courseCodeController.text.trim(),
      'task_title': _titleController.text.trim(),
      'subtitle': _subtitleController.text.trim(),
      'description': _descriptionController.text.trim(),
      'priority': _priority,
      'status': _status,
      'weight_percentage': int.parse(_weightController.text.trim()),
      'deadline': _deadline.toUtc().toIso8601String(),
      'tags': tags,
      'lecturer': {
        'name': _lecturerNameController.text.trim(),
        'department': _departmentController.text.trim(),
        'office_hours': _officeHoursController.text.trim(),
        'contact': _lecturerContactController.text.trim(),
      },
    };

    setState(() => _isSaving = true);
    var taskSaved = false;
    try {
      var savedTask = _savedTask == null
          ? await _apiService.createTask(payload)
          : await _apiService.updateTask(_savedTask!.id, payload);
      taskSaved = true;
      if (!mounted) return;
      setState(() => _savedTask = savedTask);

      for (final attachment in List<_PendingAttachment>.of(
        _pendingAttachments,
      )) {
        savedTask = await _apiService.uploadAttachment(
          savedTask.id,
          fileName: attachment.file.name,
          fileSize: attachment.size,
          fileStream: attachment.file.readAsByteStream(),
        );
        if (!mounted) return;
        setState(() {
          _savedTask = savedTask;
          _pendingAttachments.remove(attachment);
        });
      }

      if (mounted) Navigator.pop(context, savedTask);
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      _showMessage(
        taskSaved
            ? 'Tugas tersimpan, tetapi lampiran gagal diunggah: $error'
            : error.toString(),
      );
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

  String _formatFileSize(int size) {
    if (size < 1024) return '$size B';
    if (size < 1024 * 1024) return '${(size / 1024).toStringAsFixed(1)} KB';
    return '${(size / (1024 * 1024)).toStringAsFixed(1)} MB';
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
        title: Text(_isEditing ? 'Edit Tugas' : 'Tambah Tugas'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _section(
                  title: 'Informasi Tugas',
                  icon: Icons.assignment_outlined,
                  children: [
                    _input(
                      _courseNameController,
                      'Mata Kuliah',
                      required: true,
                    ),
                    const SizedBox(height: 13),
                    _input(
                      _courseCodeController,
                      'Kode Mata Kuliah',
                      required: true,
                    ),
                    const SizedBox(height: 13),
                    _input(_titleController, 'Judul Tugas', required: true),
                    const SizedBox(height: 13),
                    _input(_subtitleController, 'Subjudul', maxLines: 2),
                    const SizedBox(height: 13),
                    _input(_descriptionController, 'Deskripsi', maxLines: 4),
                    const SizedBox(height: 13),
                    Row(
                      children: [
                        Expanded(
                          child: _dropdown(
                            label: 'Prioritas',
                            value: _priority,
                            options: const ['Tinggi', 'Sedang', 'Rendah'],
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _priority = value);
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _dropdown(
                            label: 'Status',
                            value: _status,
                            options: const [
                              'Belum Dimulai',
                              'Sedang Dikerjakan',
                              'Selesai',
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _status = value);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 13),
                    _input(
                      _weightController,
                      'Bobot (%)',
                      required: true,
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        final weight = int.tryParse(value?.trim() ?? '');
                        if (weight == null || weight < 0 || weight > 100) {
                          return 'Isi angka 0–100';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 13),
                    _input(_tagsController, 'Tag, pisahkan dengan koma'),
                    const SizedBox(height: 15),
                    InkWell(
                      onTap: _selectDeadline,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 15,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceSoft,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.calendar_month_rounded,
                              color: AppColors.terracotta,
                            ),
                            const SizedBox(width: 11),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Tenggat Waktu',
                                    style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    _formatDeadline(_deadline),
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.edit_calendar_rounded,
                              color: AppColors.textSecondary,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    _buildAttachments(),
                  ],
                ),
                const SizedBox(height: 18),
                _section(
                  title: 'Dosen Pengampu',
                  icon: Icons.person_outline_rounded,
                  children: [
                    _input(
                      _lecturerNameController,
                      'Nama Dosen',
                      required: true,
                    ),
                    const SizedBox(height: 13),
                    _input(_departmentController, 'Departemen', required: true),
                    const SizedBox(height: 13),
                    _input(
                      _officeHoursController,
                      'Jam Konsultasi',
                      required: true,
                    ),
                    const SizedBox(height: 13),
                    _input(
                      _lecturerContactController,
                      'Email atau Kontak Dosen',
                      required: true,
                      keyboardType: TextInputType.emailAddress,
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                ClayButton(
                  label: _isEditing ? 'Simpan Perubahan' : 'Simpan Tugas',
                  icon: _isEditing
                      ? Icons.save_rounded
                      : Icons.add_task_rounded,
                  onPressed: _isSaving ? null : _saveTask,
                  isFullWidth: true,
                  height: 56,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAttachments() {
    final savedAttachments = _savedTask?.attachments ?? [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Lampiran', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 9),
        OutlinedButton.icon(
          onPressed: _isSaving ? null : _pickAttachments,
          icon: const Icon(Icons.attach_file_rounded),
          label: const Text('Pilih Lampiran'),
        ),
        if (savedAttachments.isEmpty && _pendingAttachments.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 5),
            child: Text(
              'Belum ada lampiran',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
          ),
        for (final attachment in savedAttachments)
          _attachmentTile(
            name: attachment.fileName,
            detail: '${attachment.fileType} • ${attachment.fileSize}',
            icon: Icons.insert_drive_file_rounded,
          ),
        for (var index = 0; index < _pendingAttachments.length; index++)
          _attachmentTile(
            name: _pendingAttachments[index].file.name,
            detail:
                '${_formatFileSize(_pendingAttachments[index].size)} • '
                'Menunggu diunggah',
            icon: Icons.upload_file_rounded,
            onRemove: _isSaving
                ? null
                : () => setState(() => _pendingAttachments.removeAt(index)),
          ),
        const SizedBox(height: 4),
        const Text(
          'Maksimal 25 MB per file',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
        ),
      ],
    );
  }

  Widget _attachmentTile({
    required String name,
    required String detail,
    required IconData icon,
    VoidCallback? onRemove,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      leading: Icon(icon, color: AppColors.terracotta),
      title: Text(
        name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(detail),
      trailing: onRemove == null
          ? null
          : IconButton(
              tooltip: 'Hapus pilihan',
              onPressed: onRemove,
              icon: const Icon(Icons.close_rounded),
            ),
    );
  }

  Widget _section({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return ClayCard(
      color: AppColors.surface,
      padding: const EdgeInsets.all(18),
      radius: 25,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.terracotta),
              const SizedBox(width: 9),
              Text(title, style: Theme.of(context).textTheme.titleLarge),
            ],
          ),
          const SizedBox(height: 17),
          ...children,
        ],
      ),
    );
  }

  Widget _input(
    TextEditingController controller,
    String label, {
    bool required = false,
    int maxLines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(labelText: label),
      validator:
          validator ??
          (required
              ? (value) =>
                    value == null || value.trim().isEmpty ? 'Wajib diisi' : null
              : null),
    );
  }

  Widget _dropdown({
    required String label,
    required String value,
    required List<String> options,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: options
          .map((option) => DropdownMenuItem(value: option, child: Text(option)))
          .toList(),
      onChanged: _isSaving ? null : onChanged,
    );
  }
}

class _PendingAttachment {
  const _PendingAttachment({required this.file, required this.size});

  final PlatformFile file;
  final int size;
}
