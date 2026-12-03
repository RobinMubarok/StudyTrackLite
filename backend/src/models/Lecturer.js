const mongoose = require('mongoose');

const lecturerSchema = new mongoose.Schema(
  {
    name: { type: String, required: true },
    department: { type: String, required: true },
    office_hours: { type: String, required: true },
    contact_email: { type: String, required: true },
    contact_phone: { type: String, default: '' },
  },
  {
    collection: 'lecturers',
    timestamps: { createdAt: 'created_at', updatedAt: 'updated_at' },
  }
);

module.exports = mongoose.model('Lecturer', lecturerSchema);
