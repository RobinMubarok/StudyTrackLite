# DOKUMEN SPESIFIKASI PENGEMBANGAN PERANGKAT LUNAK
**Nama Proyek:** StudyTrack (Boho-Clay Edition)  
**Versi Dokumen:** 1.0  
**Tech Stack:** Flutter (Frontend), Node.js/Express atau Dart Shelf (Middleware API), MongoDB Localhost (Database)  
**Arsitektur Layar:** 3 Halaman Utama (2 Navigasi Utama + 1 Halaman Endpoint Detail)

---

## 1. PROJECT MANAGEMENT & PEMBAGIAN TIM
Sebagai Project Manager, alokasi sumber daya untuk 4 anggota tim dibagi berdasarkan spesialisasi agar pengembangan berjalan paralel (*concurrent engineering*):

1. **Karyawan 1 – UI/UX Designer & Asset Specialist**
   * **Tanggung Jawab:** Merancang sistem desain *Claymorphism* (shadow, bevel, radius), membuat/mengkurasi aset ornamen 3D gaya *Boho Interior* (palet warna terracotta, sage green, cream, mustard, bentuk organik), dan menyusun prototipe 3 halaman.
2. **Karyawan 2 – Flutter Frontend Developer (State & UI)**
   * **Tanggung Jawab:** Mengimplementasikan komponen *custom widget* Claymorphism di Flutter, manajemen navigasi 3 halaman, integrasi ornamen 3D, serta animasi transisi yang halus.
3. **Karyawan 3 – Backend & Database Engineer (MongoDB Localhost)**
   * **Tanggung Jawab:** Merancang skema MongoDB Localhost, membangun REST API lokal (`http://localhost:3000` atau `10.0.2.2` untuk emulator Android), membuat fitur *aggregation* untuk kalkulasi progres otomatis, dan mengelola penyimpanan file lokal (PDF/ZIP).
4. **Karyawan 4 – QA Engineer & API Integrator**
   * **Tanggung Jawab:** Menghubungkan Flutter ke API lokal menggunakan `Dio`/`http`, menulis skenario pengujian (*test case*), memastikan sinkronisasi *checklist* dan progres berjalan *real-time*, serta menangani *error handling* saat koneksi localhost terputus.

---

## 2. USER REQUIREMENT SPECIFICATION (URS)
### 2.1 Latar Belakang & Tujuan
Mahasiswa membutuhkan aplikasi manajemen tugas perkuliahan yang ringkas, estetis, dan menenangkan secara visual (*stress-free*) untuk memantau tenggat waktu tugas serta persentase penyelesaian studi dalam satu semester tanpa kerumitan navigasi yang berlebihan.

### 2.2 Kebutuhan Pengguna (User Stories)
* **URS-01 (Pencarian & Filter Tugas):** Sebagai mahasiswa, saya ingin dapat mencari tugas berdasarkan nama mata kuliah atau judul tugas, serta memfilternya berdasarkan status (*Semua, Belum Dimulai, Sedang Dikerjakan*) pada halaman utama.
* **URS-02 (Pemantauan Progres):** Sebagai mahasiswa, saya ingin melihat ringkasan progres belajar saya dalam bentuk persentase melingkar (*circular progress*) dan rincian jumlah tugas berdasarkan statusnya.
* **URS-03 (Akses Detail Tugas/Mata Kuliah):** Sebagai mahasiswa, saya ingin menekan salah satu kartu tugas/mata kuliah di halaman pencarian untuk membuka halaman detail yang memuat deskripsi, bobot nilai, tenggat waktu, *checklist* sub-tugas, lampiran file, dan info dosen.
* **URS-04 (Interaksi Checklist & Status):** Sebagai mahasiswa, saya ingin mencentang sub-tugas pada halaman detail sehingga persentase progres tugas dan progres keseluruhan terbarui secara otomatis, serta dapat menandai tugas sebagai "Selesai" atau menghapusnya.
* **URS-05 (Estetika & Kenyamanan Visual):** Sebagai pengguna, saya menginginkan antarmuka tombol yang terasa empuk dan interaktif (*Claymorphism*) dengan hiasan visual bertema *3D Boho Interior* yang hangat.

---

## 3. SOFTWARE REQUIREMENT SPECIFICATION (SRS)

### 3.1 Arsitektur Aplikasi (Batasan 3 Halaman)
Sesuai spesifikasi, aplikasi dibatasi secara ketat hanya memiliki **3 halaman**:
1. **Halaman 1: Eksplorasi & Pencarian Tugas/Mata Kuliah (`SearchCoursePage`)** – Halaman awal (*default*) dengan bilah pencarian, filter status, dan daftar kartu tugas mata kuliah.
2. **Halaman 2: Dasbor Progres Belajar (`ProgressDashboardPage`)** – Halaman kedua (diakses melalui *Bottom Navigation Bar* dengan 2 tab) yang menampilkan motivasi harian dan statistik progres semester.
3. **Halaman 3: Endpoint Detail Tugas & Mata Kuliah (`CourseTaskDetailPage`)** – Halaman tujuan (*endpoint*) yang muncul ketika pengguna mengetuk salah satu kartu mata kuliah/tugas dari Halaman 1. (Menggabungkan tampilan referensi gambar 3 & 4 dalam satu layar *scrollable*).

### 3.2 Kebutuhan Fungsional (Functional Requirements)
| Kode | Fitur | Deskripsi Sistem |
| :--- | :--- | :--- |
| **FR-01** | Pencarian Real-time | Sistem memfilter daftar tugas/mata kuliah berdasarkan input teks pada bilah pencarian (mencocokkan `course_name`, `task_title`, atau `tags`). |
| **FR-02** | Filter Chip Status | Sistem menyaring daftar berdasarkan kategori: `Semua`, `Belum Dimulai`, `Sedang Dikerjakan`, dan `Selesai`. |
| **FR-03** | Kalkulasi Progres | Sistem menghitung persentase `Checklist Progress` pada Halaman 3 berdasarkan rasio item yang dicentang, serta menghitung persentase total pada Halaman 2 berdasarkan tugas berstatus `Selesai` dibagi total tugas. |
| **FR-04** | Manajemen Lampiran | Sistem memungkinkan pengguna menambahkan (*Add File*), melihat (*View*), dan mengunduh (*Download*) file lampiran (seperti PDF) yang disimpan path-nya di MongoDB. |
| **FR-05** | Aksi Penyelesaian & Hapus | Tombol *Tandai Selesai* mengubah status tugas menjadi `Selesai` dan memperbarui grafik di Halaman 2. Tombol *Hapus* menghapus dokumen tugas dari MongoDB. |
| **FR-06** | Kontak Dosen | Sistem menampilkan informasi dosen pengampu (Nama, Departemen, Jam Konsultasi) dan menyediakan tombol aksi *Contact Lecturer*. |

### 3.3 Kebutuhan Non-Fungsional (Non-Functional Requirements)
* **NFR-01 (Konektivitas Localhost):** Aplikasi harus dapat berkomunikasi dengan server MongoDB Localhost melalui REST API lokal dengan waktu respons di bawah 200ms.
* **NFR-02 (Standar Desain Claymorphism):** Seluruh tombol interaktif dan kartu utama wajib menerapkan efek *inner shadow* (atas-kiri terang, bawah-kanan gelap) serta *outer drop shadow* lembut dengan sudut membulat (`border-radius: 20px - 32px`).
* **NFR-03 (Tema Ornamen 3D Boho Interior):** Latar belakang dan header memuat elemen ilustrasi 3D bergaya *Bohemian Interior* (seperti sofa kulit cokelat bundar, vas keramik dengan daun kering/pampas, bentuk lengkung organik berwarna *terracotta*, *mustard ochre*, *sage green*, dan *warm cream*).

---

## 4. PANDUAN DESAIN UI/UX (CLAYMORPHISM & 3D BOHO)

### 4.1 Palet Warna (Boho Warm Palette)
* **Background Utama:** `#FAF6F0` (*Warm Alabaster / Cream*)
* **Permukaan Kartu (Clay Base):** `#FFFFFF` dengan tint `#F4EDE4`
* **Aksen Primer (Terracotta):** `#C86D51` (Untuk indikator prioritas tinggi & aksen utama)
* **Aksen Sekunder (Mustard Ochre):** `#E09F3E` (Untuk grafik progres & elemen highlight)
* **Aksen Tersier (Sage Green):** `#6B8E78` (Untuk tombol *Tandai Selesai* & bar *Checklist*)
* **Teks Utama:** `#2D241E` (*Deep Espresso*)

### 4.2 Spesifikasi Komponen Claymorphism (Flutter)
Untuk tombol (seperti *Tandai Selesai*, *Kirim Tugas*, *Hapus*, dan *Filter Chip*):
* **Border Radius:** `24.0`
* **Outer Shadow:** `BoxShadow(color: Color(0x268C7A6B), offset: Offset(6, 8), blurRadius: 16)`
* **Inner Highlight (Top-Left):** Menggunakan paket `flutter_inset_box_shadow` dengan warna putih semi-transparan `Color(0xCCFFFFFF)`, offset `(-4, -4)`, blur `8`.
* **Inner Shadow (Bottom-Right):** Warna gelap hangat `Color(0x335C4938)`, offset `(4, 4)`, blur `8`.

### 4.3 Integrasi Ornamen 3D Boho Interior
* **Halaman 1 (Pencarian):** Ornamen 3D abstrak lengkung organik dan tanaman pot mini di sudut atas header.
* **Halaman 2 (Progres):** Karakter/elemen 3D mahasiswa bersantai di kursi *armchair* kulit cokelat bergaya boho (mengadaptasi gaya ilustrasi 3D pada referensi) di kartu *"Semangat Hari Ini"*, disertai bingkai lengkung organik di belakang grafik melingkar.
* **Halaman 3 (Detail):** Ikon-ikon 3D lembut untuk kategori mata kuliah, kalender tenggat waktu, dan kartu profil dosen.

---

## 5. ENTITY RELATIONSHIP DIAGRAM (ERD) - MONGODB SCHEMA
Karena menggunakan **MongoDB (NoSQL)**, desain data menggunakan pendekatan *Document-Oriented* dengan pola *Embedding* untuk sub-dokumen yang selalu diakses bersamaan (seperti `checklists` dan `attachments`) serta *Referencing* untuk data dosen dan semester.

```mermaid
erDiagram
    SEMESTER_CONFIG ||--o{ COURSE_TASKS : "memiliki"
    LECTURERS ||--o{ COURSE_TASKS : "mengampu"
    COURSE_TASKS ||--|{ CHECKLIST_ITEMS : "memuat (embedded)"
    COURSE_TASKS ||--o{ ATTACHMENTS : "memuat (embedded)"

    SEMESTER_CONFIG {
        ObjectId _id PK
        string student_name
        string semester_label
        string academic_year
        string daily_quote
    }

    LECTURERS {
        ObjectId _id PK
        string name
        string department
        string office_hours
        string contact_email
        string contact_phone
    }

    COURSE_TASKS {
        ObjectId _id PK
        ObjectId semester_id FK
        ObjectId lecturer_id FK
        string course_code
        string course_name
        string task_title
        string subtitle
        string description
        string priority "Tinggi | Sedang | Rendah"
        string status "Belum Dimulai | Sedang Dikerjakan | Selesai"
        int weight_percentage
        datetime deadline
        array tags
        datetime created_at
    }

    CHECKLIST_ITEMS {
        string item_id
        string title
        boolean is_completed
    }

    ATTACHMENTS {
        string file_id
        string file_name
        string file_type
        string file_size
        string local_path
        datetime uploaded_at
    }
```

### Contoh Dokumen JSON pada Koleksi `course_tasks` (MongoDB Localhost)
```json
{
  "_id": { "$oid": "674d1a2b8f9c1234567890ab" },
  "course_code": "INF-438",
  "course_name": "Kriptografi",
  "task_title": "Tugas Kriptografi",
  "subtitle": "Lab Exercise: Symmetric & Asymmetric Implementations",
  "description": "Implementasikan algoritma AES-128 dan RSA-2048 menggunakan bahasa (C++ / Python / Go) dalam file archive .ZIP.",
  "priority": "Tinggi",
  "status": "Sedang Dikerjakan",
  "weight_percentage": 15,
  "deadline": "2026-12-03T23:59:00Z",
  "lecturer": {
    "name": "Prof. Dr. Ir. H. Wardhana",
    "department": "Dept. of Computer Science",
    "office_hours": "Thu 2–4 PM",
    "contact": "wardhana@univ.ac.id"
  },
  "checklists": [
    { "item_id": "chk_1", "title": "Implement AES-128 Encryption & Decryption", "is_completed": true },
    { "item_id": "chk_2", "title": "Implement RSA Key Generation (2048-bit)", "is_completed": true },
    { "item_id": "chk_3", "title": "Generate benchmark time graphs & final PDF report", "is_completed": false }
  ],
  "attachments": [
    {
      "file_id": "att_1",
      "file_name": "tugas-kriptografi.pdf",
      "file_type": "PDF",
      "file_size": "2.4 MB",
      "uploaded_at": "2026-09-14T10:00:00Z"
    }
  ]
}
```

---

## 6. UNIFIED MODELING LANGUAGE (UML)

### 6.1 Use Case Diagram
Menggambarkan interaksi aktor (Mahasiswa) dengan ketiga halaman sistem.

```mermaid
flowchart LR
    Actor((Mahasiswa))

    subgraph StudyTrack_System [Aplikasi StudyTrack - 3 Halaman]
        UC1([Mencari Mata Kuliah / Tugas])
        UC2([Memfilter Status Tugas])
        UC3([Melihat Dasbor Progres Belajar])
        UC4([Melihat Detail Tugas & Mata Kuliah])
        UC5([Mengubah Status Checklist Sub-Tugas])
        UC6([Mengelola File Lampiran])
        UC7([Menandai Tugas Selesai / Hapus])
        UC8([Menghubungi Dosen Pengampu])
    end

    Actor --> UC1
    Actor --> UC2
    Actor --> UC3
    Actor --> UC4
    UC4 -.->|include| UC5
    UC4 -.->|extend| UC6
    UC4 -.->|extend| UC7
    UC4 -.->|extend| UC8
```

### 6.2 Activity Diagram (Alur Utama Pengguna)
Alur kerja mulai dari membuka aplikasi, mencari mata kuliah, membuka endpoint detail, hingga memperbarui progres di MongoDB.

```mermaid
stateDiagram-v2
    [*] --> Halaman1_Pencarian
    
    state Halaman1_Pencarian {
        [*] --> TampilSemuaTugas
        TampilSemuaTugas --> FilterPencarian : Ketik Nama Matkul / Klik Chip
        FilterPencarian --> TampilSemuaTugas : Reset Filter
    }

    Halaman1_Pencarian --> Halaman2_Progres : Klik Tab Progres (NavBar)
    Halaman2_Progres --> Halaman1_Pencarian : Klik Tab Tugas (NavBar)

    Halaman1_Pencarian --> Halaman3_DetailEndpoint : Klik Kartu Mata Kuliah
    
    state Halaman3_DetailEndpoint {
        [*] --> BacaDetailDanLampiran
        BacaDetailDanLampiran --> UpdateChecklist : Centang Item Checklist
        UpdateChecklist --> HitungUlangPersentase : PATCH /api/tasks/:id
        HitungUlangPersentase --> BacaDetailDanLampiran
        BacaDetailDanLampiran --> KlikTandaiSelesai : Tekan Tombol Clay "Tandai Selesai"
        BacaDetailDanLampiran --> KlikHapus : Tekan Tombol Clay "Hapus"
    }

    KlikTandaiSelesai --> Halaman1_Pencarian : Update Status & Kembali
    KlikHapus --> Halaman1_Pencarian : Delete Dokumen & Kembali
```

### 6.3 Sequence Diagram (Interaksi Flutter ke MongoDB Localhost)
Menjelaskan proses teknis saat pengguna mencentang *checklist* pada halaman detail dan bagaimana perubahan tersebut memengaruhi halaman progres.

```mermaid
sequenceDiagram
    actor User as Mahasiswa
    participant UI as Flutter UI (Halaman 3: Detail)
    participant API as Local REST API (Node/Dart)
    participant DB as MongoDB Localhost

    User->>UI: Tap Checkbox pada item Checklist
    UI->>UI: Animasi tombol Claymorphism (Pressed state)
    UI->>API: PATCH /api/tasks/{id}/checklist (item_id, is_completed)
    API->>DB: db.course_tasks.updateOne({_id}, {$set: ...})
    DB-->>API: Acknowledge (ModifiedCount: 1)
    API->>DB: Hitung ulang persentase checklist
    DB-->>API: Return dokumen tugas terbaru
    API-->>UI: HTTP 200 OK (Updated JSON)
    UI->>UI: Perbarui Progress Bar (misal: 66% -> 100%)
    
    Note over User, DB: Ketika pengguna berpindah ke Halaman 2 (Progres)
    User->>UI: Navigasi ke Halaman 2 (Progres)
    UI->>API: GET /api/progress/summary
    API->>DB: db.course_tasks.aggregate([$group by status])
    DB-->>API: Return agregasi (Total, Selesai, Sedang Dikerjakan, Belum Dimulai)
    API-->>UI: HTTP 200 OK (Summary JSON)
    UI->>UI: Render Circular Progress & Ornamen 3D Boho
```

### 6.4 Class Diagram (Struktur Kode Flutter)
Struktur kelas di sisi aplikasi mobile Flutter agar kode tetap bersih dan mudah dikelola oleh tim developer.

```mermaid
classDiagram
    class CourseTask {
        +String id
        +String courseCode
        +String courseName
        +String taskTitle
        +String subtitle
        +String description
        +String priority
        +String status
        +int weightPercentage
        +DateTime deadline
        +Lecturer lecturer
        +List~ChecklistItem~ checklists
        +List~Attachment~ attachments
        +double get checklistPercentage
        +factory fromJson(Map json)
        +Map toJson()
    }

    class ChecklistItem {
        +String itemId
        +String title
        +bool isCompleted
    }

    class Attachment {
        +String fileId
        +String fileName
        +String fileType
        +String fileSize
        +String localPath
    }

    class Lecturer {
        +String name
        +String department
        +String officeHours
        +String contact
    }

    class ApiService {
        -String baseUrl = "http://10.0.2.2:3000/api"
        +Future~List~CourseTask~~ fetchTasks(String query, String status)
        +Future~CourseTask~ fetchTaskDetail(String id)
        +Future~CourseTask~ toggleChecklist(String taskId, String itemId)
        +Future~void~ markTaskCompleted(String taskId)
        +Future~void~ deleteTask(String taskId)
        +Future~Map~ fetchProgressSummary()
    }

    class ClayButtonWidget {
        +String label
        +IconData icon
        +Color baseColor
        +VoidCallback onPressed
        +Widget build()
    }

    CourseTask "1" *-- "1..*" ChecklistItem
    CourseTask "1" *-- "0..*" Attachment
    CourseTask "1" *-- "1" Lecturer
    ApiService ..> CourseTask : manages
```

---

## 7. SPESIFIKASI ENDPOINT API (LOCALHOST BRIDGE)
Karena Flutter tidak disarankan terhubung langsung ke driver MongoDB demi keamanan dan stabilitas *thread*, Karyawan 3 akan menyediakan *lightweight local server* dengan endpoint berikut:

1. `GET /api/tasks?search={query}&status={status}`  
   *Mengambil daftar mata kuliah & tugas untuk **Halaman 1**.*
2. `GET /api/progress`  
   *Mengambil statistik agregasi (Total Tugas, Selesai, Sedang Dikerjakan, Belum Dimulai, dan Persentase) untuk **Halaman 2**.*
3. `GET /api/tasks/:id`  
   *Mengambil data lengkap satu tugas (deskripsi, checklist, attachment, dosen) untuk **Halaman 3 (Endpoint Detail)**.*
4. `PATCH /api/tasks/:id`
   *Memperbarui data tugas yang dapat diedit dari formulir tugas.*
5. `PATCH /api/tasks/:id/checklist/:itemId`
   *Mengubah status centang pada item checklist di **Halaman 3**.*
6. `PATCH /api/tasks/:id/complete`
   *Mengubah status tugas menjadi `Selesai` saat tombol Clay hijau ditekan.*
7. `POST /api/tasks/:id/attachments` & `DELETE /api/tasks/:id`
   *Menambah lampiran file atau menghapus tugas dari database.*