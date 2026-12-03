require('dotenv').config();
const fs = require('fs');
const path = require('path');
const mongoose = require('mongoose');
const { connectDB } = require('./config/db');
const SemesterConfig = require('./models/SemesterConfig');
const Lecturer = require('./models/Lecturer');
const CourseTask = require('./models/CourseTask');

async function seed() {
  await connectDB();

  await Promise.all([
    SemesterConfig.deleteMany({}),
    Lecturer.deleteMany({}),
    CourseTask.deleteMany({}),
  ]);

  const uploadDir = path.resolve(process.cwd(), process.env.UPLOAD_DIR || 'uploads');
  if (!fs.existsSync(uploadDir)) {
    fs.mkdirSync(uploadDir, { recursive: true });
  }

  // Create a minimal valid PDF placeholder for the sample attachment
  const samplePdfPath = path.join(uploadDir, 'tugas-kriptografi.pdf');
  if (!fs.existsSync(samplePdfPath)) {
    const minimalPdf = `%PDF-1.4
1 0 obj << /Type /Catalog /Pages 2 0 R >> endobj
2 0 obj << /Type /Pages /Kids [3 0 R] /Count 1 >> endobj
3 0 obj << /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] /Contents 4 0 R >> endobj
4 0 obj << /Length 44 >> stream
BT /F1 12 Tf 72 720 Td (StudyTrack Sample PDF) Tj ET
endstream endobj
xref
0 5
0000000000 65535 f 
0000000009 00000 n 
0000000058 00000 n 
0000000115 00000 n 
0000000202 00000 n 
trailer << /Size 5 /Root 1 0 R >>
startxref
296
%%EOF`;
    fs.writeFileSync(samplePdfPath, minimalPdf, 'utf8');
  }

  const semester = await SemesterConfig.create({
    student_name: 'Raka Pratama',
    semester_label: 'Semester 5 (Ganjil)',
    academic_year: '2026/2027',
    daily_quote: 'Satu langkah kecil setiap hari membuat tugas besar terasa ringan.',
  });

  const lecturers = await Lecturer.insertMany([
    {
      name: 'Prof. Dr. Ir. H. Wardhana',
      department: 'Dept. of Computer Science',
      office_hours: 'Thu 2-4 PM',
      contact_email: 'wardhana@univ.ac.id',
      contact_phone: '+62-811-2233-4455',
    },
    {
      name: 'Dr. Sinta Maharani, M.Kom.',
      department: 'Dept. of Software Engineering',
      office_hours: 'Tue 10-12 AM',
      contact_email: 'sinta.maharani@univ.ac.id',
      contact_phone: '+62-812-3344-5566',
    },
    {
      name: 'Budi Santoso, S.T., M.Sc.',
      department: 'Dept. of Information Systems',
      office_hours: 'Wed 1-3 PM',
      contact_email: 'budi.santoso@univ.ac.id',
      contact_phone: '+62-813-4455-6677',
    },
  ]);

  const [profWardhana, drSinta, pakBudi] = lecturers;

  await CourseTask.insertMany([
    {
      semester_id: semester._id,
      lecturer_id: profWardhana._id,
      course_code: 'INF-438',
      course_name: 'Kriptografi',
      task_title: 'Tugas Kriptografi',
      subtitle: 'Lab Exercise: Symmetric & Asymmetric Implementations',
      description:
        'Implementasikan algoritma AES-128 dan RSA-2048 menggunakan bahasa (C++ / Python / Go) dalam file archive .ZIP.',
      priority: 'Tinggi',
      status: 'Sedang Dikerjakan',
      weight_percentage: 15,
      deadline: new Date('2026-12-03T23:59:00Z'),
      tags: ['kriptografi', 'aes', 'rsa', 'keamanan'],
      lecturer: {
        name: profWardhana.name,
        department: profWardhana.department,
        office_hours: profWardhana.office_hours,
        contact: profWardhana.contact_email,
      },
      checklists: [
        { item_id: 'chk_1', title: 'Implement AES-128 Encryption & Decryption', is_completed: true },
        { item_id: 'chk_2', title: 'Implement RSA Key Generation (2048-bit)', is_completed: true },
        { item_id: 'chk_3', title: 'Generate benchmark time graphs & final PDF report', is_completed: false },
      ],
      attachments: [
        {
          file_id: 'att_1',
          file_name: 'tugas-kriptografi.pdf',
          file_type: 'PDF',
          file_size: '2.4 MB',
          local_path: 'uploads/tugas-kriptografi.pdf',
          uploaded_at: new Date('2026-09-14T10:00:00Z'),
        },
      ],
    },
    {
      semester_id: semester._id,
      lecturer_id: drSinta._id,
      course_code: 'INF-312',
      course_name: 'Pemrograman Mobile',
      task_title: 'UI Claymorphism StudyTrack',
      subtitle: 'Implementasi 3 Halaman Boho-Clay Flutter',
      description:
        'Bangun antarmuka Flutter dengan efek Claymorphism (inner & outer shadow) dan integrasikan dengan REST API lokal.',
      priority: 'Tinggi',
      status: 'Sedang Dikerjakan',
      weight_percentage: 25,
      deadline: new Date('2026-12-10T23:59:00Z'),
      tags: ['flutter', 'ui', 'claymorphism', 'mobile'],
      lecturer: {
        name: drSinta.name,
        department: drSinta.department,
        office_hours: drSinta.office_hours,
        contact: drSinta.contact_email,
      },
      checklists: [
        { item_id: 'chk_1', title: 'Buat komponen ClayButton & ClayCard', is_completed: true },
        { item_id: 'chk_2', title: 'Implementasi SearchCoursePage & ProgressDashboardPage', is_completed: false },
        { item_id: 'chk_3', title: 'Hubungkan ApiService ke localhost:3000', is_completed: false },
      ],
      attachments: [],
    },
    {
      semester_id: semester._id,
      lecturer_id: pakBudi._id,
      course_code: 'INF-205',
      course_name: 'Basis Data Lanjut',
      task_title: 'Skema Agregasi MongoDB',
      subtitle: 'Pipeline Aggregation & Indexing',
      description:
        'Rancang skema NoSQL document-oriented dan uji pipeline agregasi untuk ringkasan progres tugas mahasiswa.',
      priority: 'Sedang',
      status: 'Selesai',
      weight_percentage: 20,
      deadline: new Date('2026-11-28T23:59:00Z'),
      tags: ['mongodb', 'nosql', 'database', 'aggregation'],
      lecturer: {
        name: pakBudi.name,
        department: pakBudi.department,
        office_hours: pakBudi.office_hours,
        contact: pakBudi.contact_email,
      },
      checklists: [
        { item_id: 'chk_1', title: 'Desain ERD & koleksi course_tasks', is_completed: true },
        { item_id: 'chk_2', title: 'Tulis query $group berdasarkan status', is_completed: true },
      ],
      attachments: [],
    },
    {
      semester_id: semester._id,
      lecturer_id: drSinta._id,
      course_code: 'INF-340',
      course_name: 'Interaksi Manusia & Komputer',
      task_title: 'Evaluasi Heuristik Prototipe',
      subtitle: 'Usability Testing 5 Responden',
      description:
        'Lakukan pengujian usability terhadap prototipe StudyTrack dan rangkum temuan perbaikan dalam laporan singkat.',
      priority: 'Rendah',
      status: 'Belum Dimulai',
      weight_percentage: 10,
      deadline: new Date('2026-12-18T23:59:00Z'),
      tags: ['imk', 'ux', 'usability'],
      lecturer: {
        name: drSinta.name,
        department: drSinta.department,
        office_hours: drSinta.office_hours,
        contact: drSinta.contact_email,
      },
      checklists: [
        { item_id: 'chk_1', title: 'Siapkan skenario tugas responden', is_completed: false },
        { item_id: 'chk_2', title: 'Rekap hasil skor SUS', is_completed: false },
      ],
      attachments: [],
    },
  ]);

  console.log('Seed data berhasil dimasukkan ke MongoDB (database: studytrack).');
  await mongoose.disconnect();
}

seed().catch((err) => {
  console.error('Seed error:', err);
  process.exit(1);
});
