const mongoose = require('mongoose');

const semesterConfigSchema = new mongoose.Schema(
  {
    student_name: { type: String, required: true },
    semester_label: { type: String, required: true },
    academic_year: { type: String, required: true },
    daily_quote: { type: String, required: true },
  },
  {
    collection: 'semester_config',
    timestamps: { createdAt: 'created_at', updatedAt: 'updated_at' },
  }
);

module.exports = mongoose.model('SemesterConfig', semesterConfigSchema);
