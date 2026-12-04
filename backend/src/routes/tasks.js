const express = require('express');
const fs = require('fs');
const path = require('path');
const multer = require('multer');
const CourseTask = require('../models/CourseTask');

const router = express.Router();

const uploadDir = path.resolve(process.cwd(), process.env.UPLOAD_DIR || 'uploads');
if (!fs.existsSync(uploadDir)) {
  fs.mkdirSync(uploadDir, { recursive: true });
}

const storage = multer.diskStorage({
  destination: (_req, _file, cb) => cb(null, uploadDir),
  filename: (_req, file, cb) => {
    const safeName = file.originalname.replace(/[^a-zA-Z0-9._-]/g, '_');
    cb(null, `${Date.now()}-${safeName}`);
  },
});

const upload = multer({
  storage,
  limits: { fileSize: 25 * 1024 * 1024 },
});

function formatFileSize(bytes) {
  if (bytes < 1024) return `${bytes} B`;
  if (bytes < 1024 * 1024) return `${(bytes / 1024).toFixed(1)} KB`;
  return `${(bytes / (1024 * 1024)).toFixed(1)} MB`;
}

// GET /api/tasks?search={query}&status={status}
router.get('/', async (req, res, next) => {
  try {
    const { search, status } = req.query;
    const filter = {};

    if (status && status !== 'Semua') {
      filter.status = status;
    }

    if (search && search.trim() !== '') {
      const regex = new RegExp(search.trim(), 'i');
      filter.$or = [
        { course_name: regex },
        { course_code: regex },
        { task_title: regex },
        { subtitle: regex },
        { tags: regex },
      ];
    }

    const tasks = await CourseTask.find(filter).sort({ deadline: 1, created_at: -1 });
    res.json({
      success: true,
      count: tasks.length,
      data: tasks,
    });
  } catch (err) {
    next(err);
  }
});

// GET /api/tasks/:id
router.get('/:id', async (req, res, next) => {
  try {
    const task = await CourseTask.findById(req.params.id);
    if (!task) {
      return res.status(404).json({ success: false, message: 'Tugas tidak ditemukan' });
    }
    res.json({ success: true, data: task });
  } catch (err) {
    next(err);
  }
});

// POST /api/tasks
router.post('/', async (req, res, next) => {
  try {
    const task = await CourseTask.create(req.body);
    res.status(201).json({ success: true, data: task });
  } catch (err) {
    next(err);
  }
});

// PATCH /api/tasks/:id
router.patch('/:id', async (req, res, next) => {
  try {
    const editableFields = [
      'course_code',
      'course_name',
      'task_title',
      'subtitle',
      'description',
      'priority',
      'status',
      'weight_percentage',
      'deadline',
      'tags',
      'lecturer',
    ];
    const updates = Object.fromEntries(
      editableFields
        .filter((field) => req.body?.[field] !== undefined)
        .map((field) => [field, req.body[field]])
    );

    if (Object.keys(updates).length === 0) {
      return res.status(400).json({
        success: false,
        message: 'Data tugas untuk diperbarui wajib disertakan',
      });
    }

    const task = await CourseTask.findByIdAndUpdate(
      req.params.id,
      { $set: updates },
      { new: true, runValidators: true }
    );

    if (!task) {
      return res.status(404).json({ success: false, message: 'Tugas tidak ditemukan' });
    }

    res.json({ success: true, data: task });
  } catch (err) {
    next(err);
  }
});

// Shared handler for toggling/updating checklist item
async function handleChecklistUpdate(req, res, next) {
  try {
    const taskId = req.params.id;
    const itemId = req.params.itemId || req.body.item_id;

    if (!itemId) {
      return res.status(400).json({ success: false, message: 'item_id wajib disertakan' });
    }

    const task = await CourseTask.findById(taskId);
    if (!task) {
      return res.status(404).json({ success: false, message: 'Tugas tidak ditemukan' });
    }

    const item = task.checklists.find((c) => c.item_id === itemId);
    if (!item) {
      return res.status(404).json({ success: false, message: 'Item checklist tidak ditemukan' });
    }

    if (typeof req.body?.is_completed === 'boolean') {
      item.is_completed = req.body.is_completed;
    } else {
      item.is_completed = !item.is_completed;
    }

    if (task.status === 'Belum Dimulai' && item.is_completed) {
      task.status = 'Sedang Dikerjakan';
    }

    await task.save();
    res.json({
      success: true,
      checklist_percentage: task.checklist_percentage,
      data: task,
    });
  } catch (err) {
    next(err);
  }
}

// PATCH /api/tasks/:id/checklist/:itemId (SRS Section 7)
router.patch('/:id/checklist/:itemId', handleChecklistUpdate);
// PATCH /api/tasks/:id/checklist (Sequence Diagram 6.3)
router.patch('/:id/checklist', handleChecklistUpdate);

// PATCH /api/tasks/:id/complete
router.patch('/:id/complete', async (req, res, next) => {
  try {
    const task = await CourseTask.findById(req.params.id);
    if (!task) {
      return res.status(404).json({ success: false, message: 'Tugas tidak ditemukan' });
    }

    task.status = 'Selesai';
    await task.save();

    res.json({
      success: true,
      message: 'Tugas ditandai selesai',
      data: task,
    });
  } catch (err) {
    next(err);
  }
});

// POST /api/tasks/:id/attachments
router.post('/:id/attachments', upload.single('file'), async (req, res, next) => {
  try {
    const task = await CourseTask.findById(req.params.id);
    if (!task) {
      if (req.file && fs.existsSync(req.file.path)) {
        fs.unlinkSync(req.file.path);
      }
      return res.status(404).json({ success: false, message: 'Tugas tidak ditemukan' });
    }

    if (!req.file) {
      return res.status(400).json({ success: false, message: 'File lampiran wajib diunggah' });
    }

    const ext = path.extname(req.file.originalname).replace('.', '').toUpperCase() || 'FILE';
    const attachment = {
      file_id: `att_${Date.now()}`,
      file_name: req.file.originalname,
      file_type: ext,
      file_size: formatFileSize(req.file.size),
      local_path: path.join(process.env.UPLOAD_DIR || 'uploads', req.file.filename).replace(/\\/g, '/'),
      uploaded_at: new Date(),
    };

    task.attachments.push(attachment);
    await task.save();

    res.status(201).json({
      success: true,
      attachment,
      data: task,
    });
  } catch (err) {
    next(err);
  }
});

// GET /api/tasks/:id/attachments/:fileId/download
router.get('/:id/attachments/:fileId/download', async (req, res, next) => {
  try {
    const task = await CourseTask.findById(req.params.id);
    if (!task) {
      return res.status(404).json({ success: false, message: 'Tugas tidak ditemukan' });
    }

    const attachment = task.attachments.find((a) => a.file_id === req.params.fileId);
    if (!attachment) {
      return res.status(404).json({ success: false, message: 'Lampiran tidak ditemukan' });
    }

    const fullPath = path.resolve(process.cwd(), attachment.local_path);
    if (!fs.existsSync(fullPath)) {
      return res.status(404).json({ success: false, message: 'File fisik lampiran tidak ditemukan di server' });
    }

    res.download(fullPath, attachment.file_name);
  } catch (err) {
    next(err);
  }
});

// DELETE /api/tasks/:id
router.delete('/:id', async (req, res, next) => {
  try {
    const task = await CourseTask.findByIdAndDelete(req.params.id);
    if (!task) {
      return res.status(404).json({ success: false, message: 'Tugas tidak ditemukan' });
    }

    for (const att of task.attachments || []) {
      const fullPath = path.resolve(process.cwd(), att.local_path);
      if (fs.existsSync(fullPath)) {
        fs.unlinkSync(fullPath);
      }
    }

    res.json({
      success: true,
      message: 'Tugas berhasil dihapus',
      deleted_id: req.params.id,
    });
  } catch (err) {
    next(err);
  }
});

module.exports = router;
