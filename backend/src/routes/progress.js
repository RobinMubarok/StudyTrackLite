const express = require('express');
const CourseTask = require('../models/CourseTask');
const SemesterConfig = require('../models/SemesterConfig');

const router = express.Router();

async function getProgressSummary(_req, res, next) {
  try {
    const [grouped, semesterConfig] = await Promise.all([
      CourseTask.aggregate([
        {
          $group: {
            _id: '$status',
            count: { $sum: 1 },
          },
        },
      ]),
      SemesterConfig.findOne().sort({ created_at: -1 }),
    ]);

    const counts = {
      'Belum Dimulai': 0,
      'Sedang Dikerjakan': 0,
      'Selesai': 0,
    };

    for (const row of grouped) {
      if (Object.prototype.hasOwnProperty.call(counts, row._id)) {
        counts[row._id] = row.count;
      }
    }

    const totalTasks =
      counts['Belum Dimulai'] + counts['Sedang Dikerjakan'] + counts['Selesai'];
    const completedTasks = counts['Selesai'];
    const completionPercentage =
      totalTasks === 0 ? 0 : Math.round((completedTasks / totalTasks) * 100);

    res.json({
      success: true,
      data: {
        total_tasks: totalTasks,
        completed_tasks: completedTasks,
        in_progress_tasks: counts['Sedang Dikerjakan'],
        not_started_tasks: counts['Belum Dimulai'],
        completion_percentage: completionPercentage,
        semester: semesterConfig || {
          student_name: 'Mahasiswa StudyTrack',
          semester_label: 'Semester Ganjil',
          academic_year: '2026/2027',
          daily_quote: 'Satu langkah kecil setiap hari membawa hasil besar di akhir semester.',
        },
      },
    });
  } catch (err) {
    next(err);
  }
}

// GET /api/progress (SRS Section 7)
router.get('/', getProgressSummary);
// GET /api/progress/summary (Sequence Diagram 6.3)
router.get('/summary', getProgressSummary);

module.exports = router;
