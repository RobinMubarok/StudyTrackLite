# StudyTrack Backend (Localhost REST API + MongoDB)

Backend REST API lokal untuk aplikasi **StudyTrack (Boho-Clay Edition)** sesuai `spesifikasi_teknis_desain_aplikasi_studytrack.md`.

## Struktur
- `src/server.js` — Server Express (`http://localhost:3000`, emulator Android: `http://10.0.2.2:3000`)
- `src/config/db.js` — Koneksi MongoDB Localhost (`mongodb://127.0.0.1:27017/studytrack`)
- `src/models/` — Skema Mongoose: `SemesterConfig`, `Lecturer`, `CourseTask`
- `src/routes/tasks.js` — Endpoint tugas, checklist, lampiran file (Multer), dan hapus
- `src/routes/progress.js` — Endpoint agregasi progres semester
- `src/seed.js` — Script pengisian data awal (*seed*) ke MongoDB
- `uploads/` — Direktori penyimpanan file lampiran lokal

## Menjalankan Layanan
1. Jalankan MongoDB Localhost:
   ```bat
   start-mongo.bat
   ```
2. Isi data awal (opsional, cukup sekali):
   ```bat
   npm run seed
   ```
3. Jalankan REST API:
   ```bat
   npm start
   ```

## Daftar Endpoint
- `GET /api/health` — Cek status server dan koneksi MongoDB
- `GET /api/tasks?search={query}&status={status}` — Daftar tugas & pencarian
- `GET /api/tasks/:id` — Detail tugas lengkap
- `POST /api/tasks` — Tambah tugas baru
- `PATCH /api/tasks/:id` — Perbarui data tugas
- `PATCH /api/tasks/:id/checklist/:itemId` (atau `PATCH /api/tasks/:id/checklist` dengan body `{ "item_id": "..." }`) — Toggle checklist & hitung ulang persentase
- `PATCH /api/tasks/:id/complete` — Tandai tugas `Selesai`
- `POST /api/tasks/:id/attachments` — Unggah file lampiran (`multipart/form-data`, field `file`)
- `GET /api/tasks/:id/attachments/:fileId/download` — Unduh file lampiran
- `DELETE /api/tasks/:id` — Hapus tugas
- `GET /api/progress` (atau `GET /api/progress/summary`) — Statistik agregasi progres semester
