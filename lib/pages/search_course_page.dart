import 'dart:async';

import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/widgets/clay_card.dart';
import '../core/widgets/clay_chip.dart';
import '../models/course_task.dart';
import '../services/api_service.dart';

class SearchCoursePage extends StatefulWidget {
  const SearchCoursePage({super.key});

  @override
  State<SearchCoursePage> createState() => _SearchCoursePageState();
}

class _SearchCoursePageState extends State<SearchCoursePage> {
  final ApiService _apiService = ApiService();
  final TextEditingController _searchController = TextEditingController();

  late Future<List<CourseTask>> _tasksFuture;

  Timer? _searchDebounce;

  String _selectedStatus = 'Semua';

  final List<String> _statuses = const [
    'Semua',
    'Belum Dimulai',
    'Sedang Dikerjakan',
    'Selesai',
  ];

  @override
  void initState() {
    super.initState();
    _tasksFuture = _apiService.fetchTasks();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    _apiService.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();

    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;

      setState(() {
        _tasksFuture = _apiService.fetchTasks(search: value.trim());
      });
    });
  }

  Future<void> _refreshTasks() async {
    setState(() {
      _tasksFuture = _apiService.fetchTasks(
        search: _searchController.text.trim(),
      );
    });

    try {
      await _tasksFuture;
    } catch (_) {
      // Error ditampilkan melalui FutureBuilder.
    }
  }

  List<CourseTask> _filterTasks(List<CourseTask> tasks) {
    if (_selectedStatus == 'Semua') {
      return tasks;
    }

    return tasks.where((task) => task.status == _selectedStatus).toList();
  }

  int _getStatusCount(List<CourseTask> tasks, String status) {
    if (status == 'Semua') {
      return tasks.length;
    }

    return tasks.where((task) => task.status == status).length;
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'Tinggi':
        return AppColors.terracotta;
      case 'Rendah':
        return AppColors.sage;
      default:
        return AppColors.mustard;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Selesai':
        return AppColors.sage;
      case 'Sedang Dikerjakan':
        return AppColors.mustard;
      default:
        return AppColors.textSecondary;
    }
  }

  String _formatDate(DateTime date) {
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

    return '${date.day} ${months[date.month - 1]}';
  }

  String _formatDeadline(CourseTask task) {
    final deadline = task.deadline.toLocal();
    final now = DateTime.now();

    final today = DateTime(now.year, now.month, now.day);
    final dueDate = DateTime(deadline.year, deadline.month, deadline.day);

    final difference = dueDate.difference(today).inDays;

    final hour = deadline.hour.toString().padLeft(2, '0');
    final minute = deadline.minute.toString().padLeft(2, '0');

    final time = '$hour.$minute';

    if (task.isCompleted) {
      return '${_formatDate(deadline)} • $time';
    }

    if (difference < 0) {
      return 'Terlambat • ${_formatDate(deadline)} • $time';
    }

    if (difference == 0) {
      return 'Hari ini • $time';
    }

    if (difference == 1) {
      return 'Besok • $time';
    }

    return '${_formatDate(deadline)} • $time';
  }

  void _showComingSoon(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature sedang disiapkan.'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.terracotta,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned(
              top: 5,
              right: -12,
              child: Icon(
                Icons.wb_sunny_rounded,
                size: 105,
                color: AppColors.mustard.withValues(alpha: 0.22),
              ),
            ),
            Positioned(
              top: 190,
              right: 5,
              child: Icon(
                Icons.eco_rounded,
                size: 48,
                color: AppColors.sage.withValues(alpha: 0.2),
              ),
            ),
            Positioned(
              bottom: 25,
              left: -18,
              child: Icon(
                Icons.spa_rounded,
                size: 100,
                color: AppColors.sage.withValues(alpha: 0.17),
              ),
            ),
            Column(
              children: [
                Expanded(
                  child: FutureBuilder<List<CourseTask>>(
                    future: _tasksFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.terracotta,
                          ),
                        );
                      }

                      if (snapshot.hasError) {
                        return _buildError(snapshot.error.toString());
                      }

                      final tasks = snapshot.data ?? [];
                      final visibleTasks = _filterTasks(tasks);

                      return RefreshIndicator(
                        color: AppColors.terracotta,
                        onRefresh: _refreshTasks,
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(22, 18, 22, 24),
                          children: [
                            _buildHeader(),
                            const SizedBox(height: 27),
                            _buildSearchBar(),
                            const SizedBox(height: 28),
                            _buildStatusFilters(tasks),
                            const SizedBox(height: 34),
                            _buildSectionHeader(visibleTasks.length),
                            const SizedBox(height: 18),
                            if (visibleTasks.isEmpty)
                              _buildEmptyState()
                            else
                              ...visibleTasks.map(
                                (task) => Padding(
                                  padding: const EdgeInsets.only(bottom: 20),
                                  child: _buildTaskCard(task),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 66,
          height: 66,
          decoration: BoxDecoration(
            color: AppColors.terracotta,
            borderRadius: BorderRadius.circular(21),
            boxShadow: const [
              BoxShadow(
                color: AppColors.clayShadow,
                offset: Offset(5, 7),
                blurRadius: 12,
              ),
            ],
          ),
          child: const Icon(
            Icons.school_rounded,
            color: AppColors.white,
            size: 37,
          ),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'STUDYTRACK',
                style: TextStyle(
                  color: AppColors.terracotta,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 2),
              Text('Tugas', style: Theme.of(context).textTheme.headlineLarge),
            ],
          ),
        ),
        _buildHeaderAction(
          Icons.notifications_none_rounded,
          () => _showComingSoon('Notifikasi'),
        ),
        const SizedBox(width: 10),
        _buildHeaderAction(
          Icons.person_outline_rounded,
          () => _showComingSoon('Profil'),
        ),
      ],
    );
  }

  Widget _buildHeaderAction(IconData icon, VoidCallback onTap) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(19),
        boxShadow: const [
          BoxShadow(
            color: AppColors.clayShadow,
            offset: Offset(3, 4),
            blurRadius: 9,
          ),
        ],
      ),
      child: IconButton(
        onPressed: onTap,
        icon: Icon(icon, color: AppColors.textPrimary, size: 25),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Row(
      children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(23),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.clayShadow,
                  offset: Offset(4, 6),
                  blurRadius: 13,
                ),
              ],
            ),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 15,
              ),
              decoration: const InputDecoration(
                hintText: 'Cari tugas, mata kuliah, tag...',
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: AppColors.terracotta,
                  size: 27,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 19),
              ),
            ),
          ),
        ),
        const SizedBox(width: 13),
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: AppColors.mustard,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: AppColors.clayShadow,
                offset: Offset(4, 6),
                blurRadius: 12,
              ),
            ],
          ),
          child: IconButton(
            onPressed: () {
              FocusScope.of(context).unfocus();
              _showComingSoon('Filter lanjutan');
            },
            icon: const Icon(
              Icons.tune_rounded,
              color: AppColors.textPrimary,
              size: 28,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusFilters(List<CourseTask> tasks) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _statuses.map((status) {
          final selected = _selectedStatus == status;
          final count = _getStatusCount(tasks, status);

          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: ClayChip(
              label: '$status $count',
              isSelected: selected,
              onTap: () {
                setState(() {
                  _selectedStatus = status;
                });
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSectionHeader(int count) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tugas Aktif & Segera Jatuh Tempo',
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontSize: 21, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text(
          '$count tugas',
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 15),
        ),
      ],
    );
  }

  Widget _buildTaskCard(CourseTask task) {
    final priorityColor = _getPriorityColor(task.priority);
    final statusColor = _getStatusColor(task.status);

    return ClayCard(
      color: AppColors.surface,
      padding: const EdgeInsets.all(16),
      radius: 27,
      onTap: () {
        _showComingSoon('Detail ${task.taskTitle}');
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: 8,
            decoration: BoxDecoration(
              color: priorityColor,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 9,
                  children: [
                    _buildTag(task.courseName, AppColors.sage),
                    _buildTag(task.priority, priorityColor),
                    _buildTag(task.status, statusColor),
                  ],
                ),
                const SizedBox(height: 23),
                Text(
                  task.taskTitle,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (task.courseCode.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Text(
                    task.courseCode,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
                const SizedBox(height: 17),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_month_rounded,
                      size: 23,
                      color: AppColors.terracotta,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _formatDeadline(task),
                        style: TextStyle(
                          color: task.isOverdue
                              ? AppColors.danger
                              : AppColors.textSecondary,
                          fontSize: 14,
                          fontWeight: task.isOverdue
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 3),
          const Icon(Icons.chevron_right_rounded, color: AppColors.textLight),
        ],
      ),
    );
  }

  Widget _buildTag(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.19),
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

  Widget _buildEmptyState() {
    return ClayCard(
      color: AppColors.surface,
      padding: const EdgeInsets.all(28),
      child: Column(
        children: [
          const Icon(
            Icons.assignment_turned_in_outlined,
            size: 53,
            color: AppColors.terracotta,
          ),
          const SizedBox(height: 15),
          const Text(
            'Tidak ada tugas ditemukan',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Coba kata kunci atau filter status lainnya.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () {
              _searchController.clear();
              setState(() {
                _selectedStatus = 'Semua';
                _tasksFuture = _apiService.fetchTasks();
              });
            },
            child: const Text(
              'Reset pencarian',
              style: TextStyle(
                color: AppColors.terracotta,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 60,
              color: AppColors.terracotta,
            ),
            const SizedBox(height: 17),
            const Text(
              'Tidak dapat memuat tugas',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 19,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              error,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  _tasksFuture = _apiService.fetchTasks(
                    search: _searchController.text.trim(),
                  );
                });
              },
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNavigation() {
    return Container(
      padding: const EdgeInsets.fromLTRB(25, 12, 25, 10),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: AppColors.clayShadow,
            offset: Offset(0, -4),
            blurRadius: 15,
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: _buildNavigationItem(
                icon: Icons.search_rounded,
                label: 'Pencarian',
                isSelected: true,
                onTap: () {},
              ),
            ),
            Expanded(
              child: _buildNavigationItem(
                icon: Icons.bar_chart_rounded,
                label: 'Capaian',
                isSelected: false,
                onTap: () => _showComingSoon('Dashboard Capaian'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavigationItem({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 48,
            decoration: BoxDecoration(
              color: isSelected ? AppColors.terracotta : Colors.transparent,
              borderRadius: BorderRadius.circular(18),
              boxShadow: isSelected
                  ? const [
                      BoxShadow(
                        color: AppColors.clayShadow,
                        offset: Offset(3, 5),
                        blurRadius: 10,
                      ),
                    ]
                  : [],
            ),
            child: Icon(
              icon,
              color: isSelected ? AppColors.white : AppColors.textSecondary,
              size: 27,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            style: TextStyle(
              color: isSelected
                  ? AppColors.terracotta
                  : AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
