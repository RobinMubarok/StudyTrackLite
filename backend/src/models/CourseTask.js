const mongoose = require('mongoose');

const checklistItemSchema = new mongoose.Schema(
  {
    item_id: { type: String, required: true },
    title: { type: String, required: true },
    is_completed: { type: Boolean, default: false },
  },
  { _id: false }
);

const attachmentSchema = new mongoose.Schema(
  {
    file_id: { type: String, required: true },
    file_name: { type: String, required: true },
    file_type: { type: String, required: true },
    file_size: { type: String, required: true },
    local_path: { type: String, required: true },
    uploaded_at: { type: Date, default: Date.now },
  },
  { _id: false }
);

const lecturerSnapshotSchema = new mongoose.Schema(
  {
    name: { type: String, required: true },
    department: { type: String, required: true },
    office_hours: { type: String, required: true },
    contact: { type: String, required: true },
  },
  { _id: false }
);

const courseTaskSchema = new mongoose.Schema(
  {
    semester_id: { type: mongoose.Schema.Types.ObjectId, ref: 'SemesterConfig' },
    lecturer_id: { type: mongoose.Schema.Types.ObjectId, ref: 'Lecturer' },
    lecturer: { type: lecturerSnapshotSchema, required: true },
    course_code: { type: String, required: true, trim: true },
    course_name: { type: String, required: true, trim: true },
    task_title: { type: String, required: true, trim: true },
    subtitle: { type: String, default: '' },
    description: { type: String, default: '' },
    priority: {
      type: String,
      enum: ['Tinggi', 'Sedang', 'Rendah'],
      default: 'Sedang',
    },
    status: {
      type: String,
      enum: ['Belum Dimulai', 'Sedang Dikerjakan', 'Selesai'],
      default: 'Belum Dimulai',
    },
    weight_percentage: { type: Number, default: 10, min: 0, max: 100 },
    deadline: { type: Date, required: true },
    tags: { type: [String], default: [] },
    checklists: { type: [checklistItemSchema], default: [] },
    attachments: { type: [attachmentSchema], default: [] },
    created_at: { type: Date, default: Date.now },
  },
  {
    collection: 'course_tasks',
    toJSON: { virtuals: true },
    toObject: { virtuals: true },
  }
);

courseTaskSchema.virtual('checklist_percentage').get(function () {
  if (!this.checklists || this.checklists.length === 0) return 0;
  const completedCount = this.checklists.filter((item) => item.is_completed).length;
  return Math.round((completedCount / this.checklists.length) * 100);
});

module.exports = mongoose.model('CourseTask', courseTaskSchema);
