# Backend Engineering Lab

> A structured, evidence-driven learning lab for backend engineering.

Repository ini adalah ruang kerja untuk mempelajari dan membuktikan kemampuan backend engineering melalui pemahaman konsep, implementasi, pengujian, code review, serta observasi perilaku sistem.

Program belajar mengintegrasikan lima bidang: **Go, Data Structures & Algorithms (DSA), PostgreSQL, Middleware Engineering, dan Communication Protocols**. Materi dipelajari sebagai satu perjalanan yang saling terhubung, tetapi setiap bidang tetap memiliki latihan dan evaluasi kompetensinya sendiri.

**Catatan:** "30 hari" berarti 30 urutan hari belajar, bukan tenggat kalender. Tidak ada kewajiban menyelesaikan satu hari dalam 24 jam atau mengejar nilai sempurna. Kecepatan mengikuti bukti pemahaman dan kesiapan, bukan tanggal.

---

## 1. Tujuan Repository

Repository ini digunakan untuk:

- Menyimpan latihan, eksperimen, mini-project, dan project integrasi.
- Merekam proses belajar, keputusan teknis, temuan bug, hasil pengujian, dan evaluasi.
- Melacak kemampuan berdasarkan bukti, bukan sekadar materi yang sudah dibaca.
- Membiasakan diri membaca, meninjau, menguji, dan memahami codebase.
- Membangun portofolio proses engineering yang dapat diperiksa kembali.

Target kompetensi utama:

| Kompetensi | Makna | Bukti yang dicari |
| --- | --- | --- |
| **Describe** | Mampu menjelaskan konsep dengan kata-kata sendiri. | Penjelasan, diagram, tracing, atau jawaban lisan/tertulis. |
| **Implement** | Mampu menerapkan konsep dalam kode atau eksperimen. | Kode, test, query, konfigurasi, atau hasil eksperimen. |
| **Reason** | Mampu menjelaskan alasan, trade-off, batasan, dan konsekuensi pilihan teknis. | Code review, analisis, diagnosis, dan keputusan teknis. |

Tujuannya bukan mengumpulkan sebanyak mungkin file, melainkan menghasilkan bukti bahwa konsep dapat dipahami, digunakan, dan dipertanggungjawabkan.

## 2. Ruang Lingkup Pembelajaran

| Bidang | Fokus utama |
| --- | --- |
| **Go Language** | Dasar bahasa, tipe data, control flow, function, collection, pointer, struct, method, interface, error handling, package, module, testing, debugging, dan tooling. |
| **Data Structures & Algorithms** | Computational thinking, kompleksitas, array, hash table, linked list, stack, queue, searching, sorting, two pointers, sliding window, recursion, tree, heap, dan graph. |
| **PostgreSQL Engineering** | Data modeling, schema, constraints, CRUD, query, join, aggregation, CTE, window function, normalization, transaction, MVCC, locking, migration, index, EXPLAIN, integrasi Go, testing, security, backup, dan restore. |
| **Middleware Engineering** | HTTP handlers, middleware lifecycle, chaining, request ID, logging, recovery, timeout, authentication, authorization, CORS, rate limiting, validation, testing, dan security review. |
| **Communication Protocols** | Client-server, DNS, IP, TCP, TLS, HTTP, request/response, API contract, JSON, OpenAPI, authentication, caching, timeout, retry, idempotency, rate limiting, streaming, dan troubleshooting. |

Materi sumber dari kelima kurikulum dipertahankan. Tingkat prioritas teknologi akan dinilai berdasarkan relevansi dan bukti, bukan dengan menghapus konsep dasar yang masih penting.

### Kategori relevansi teknologi

- **P0 · Obsolete/abandoned:** teknologi atau pola sudah usang. Pahami konteks historis atau prinsip dasarnya bila masih relevan.
- **P1 · Limited/declining:** masih dijumpai, tetapi penggunaannya terbatas atau menurun. Kenali dan pahami konteks penggunaannya.
- **P2 · Current/relevant:** masih relevan dan digunakan. Menjadi prioritas utama.
- **P3 · Emerging:** berpotensi berkembang. Pelajari secara selektif dan jangan menganggap tren sebagai bukti adopsi.

Klasifikasi dapat berubah dan perlu diverifikasi saat diperlukan.

## 3. Cara Belajar

Setiap batch mengikuti alur operasional berikut. Kedalaman per tahap disesuaikan dengan ukuran masalah.

1. **Batch Preparation:** ruang lingkup, prasyarat, target, checklist, dan diagnosis awal.
2. **Material & Objectives:** materi, tujuan, alasan mempelajarinya, dan relevansinya.
3. **Understanding:** memahami *what, why, how, when,* serta batasan konsep.
4. **Problem Discovery & Requirements:** mendefinisikan masalah, aktor, kebutuhan, batasan, dan acceptance criteria.
5. **System Design:** merancang alur, tanggung jawab komponen, data, API, keamanan, observability, dan UI bila diperlukan.
6. **Implementation Planning:** menyusun urutan implementasi dan dependensi.
7. **Implementation:** membangun solusi secara bertahap.
8. **Code Review:** menilai correctness, readability, responsibility, maintainability, dan security.
9. **Testing & Verification:** membuktikan perilaku melalui test dan eksperimen.
10. **Logs & Observability:** memeriksa log, error, latency, query, dan bukti perilaku sistem.
11. **Monitoring & Reliability:** mengamati kesehatan dan keandalan sistem sesuai skala latihan.
12. **Documentation & Evaluation:** mencatat hasil, lalu mengevaluasi Describe, Implement, dan Reason.

**Prinsip penting:** jangan langsung menulis kode untuk project sebelum masalah, kebutuhan, batasan, dan desainnya cukup jelas. Perencanaan dibuat proporsional: latihan kecil tidak membutuhkan dokumen birokratis, sedangkan project yang lebih besar membutuhkan proses yang lebih lengkap.

### Pola sesi

- **Active Study:** mempelajari materi baru, implementasi, review, testing, dan observasi.
- **Thursday · RESDAY:** retrieval practice saja. Tidak ada materi baru, implementasi project baru, atau konsep UI/design/motion baru. Tidak digunakan sebagai hari mengejar ketertinggalan.
- **Weekly Integration:** mengintegrasikan materi yang telah dipelajari ketika sudah siap. Tidak dipaksakan pada tanggal tertentu.
- **Final Integration:** menggabungkan kompetensi yang relevan ke dalam hasil akhir yang scope dan arahnya ditentukan oleh pemilik repository.

Hari belajar adalah urutan, bukan deadline. Setiap sesi boleh berhenti ketika kapasitas belajar atau kriteria sesi sudah tercapai.

## 4. Aturan Kerja

1. **Project ownership:** pemilik repository menentukan ide, domain, tujuan, dan scope project. Tidak ada project yang dipilih sepihak oleh mentor.
2. **Waterfall sebelum build:** setiap project melewati penalaran, requirements, scope, acceptance criteria, design, implementation plan, implementation, verification, dan dokumentasi.
3. **Bukti lebih penting daripada klaim:** membaca materi belum berarti menguasai. Kompetensi dinilai dari hasil penjelasan, implementasi, dan penalaran.
4. **Tidak mengejar 100%:** target penyelesaian batch adalah lebih dari 70% bukti kompetensi dan tidak ada kompetensi kritis yang berada pada nilai nol. Skor bukan pengganti evaluasi kualitatif.
5. **Tidak ada deadline buatan:** jangan mengorbankan pemahaman demi kalender atau jumlah jam belajar.
6. **Scope control:** topik di luar batch saat ini dicatat sebagai materi lanjutan. Pelajari hanya bila menjadi prasyarat atau disetujui sebagai perluasan scope.
7. **Testing dan observability sejak awal:** keduanya diperkenalkan sejak latihan kecil, lalu diperdalam secara bertahap.
8. **Clean Code & Software Design:** setiap sesi aktif membahas satu prinsip yang relevan dengan kode hari itu. Tidak perlu memaksakan prinsip yang belum sesuai.
9. **Documentation:** dokumentasi teknis, catatan keputusan, dan laporan evaluasi dipelihara dengan bantuan mentor. Pemilik repository tetap meninjau akurasi dan memahami isinya.
10. **UI boundary:** bila latihan membutuhkan UI, implementasi UI dan API-fetching ditangani oleh mentor. Kode fetching dipisahkan dari komponen UI. Pemilik repository tetap meninjau dan melakukan user acceptance testing.

### Status kompetensi

| Status | Arti |
| --- | --- |
| **Not assessed** | Belum diperiksa. |
| **Exposed** | Pernah melihat atau mendapat penjelasan. |
| **Guided** | Dapat mengerjakan dengan petunjuk/bantuan. |
| **Independent** | Dapat mengerjakan sendiri pada konteks yang sesuai. |
| **Explainable/Reasoned** | Dapat menjelaskan alasan, batasan, trade-off, dan menerapkannya dengan pertimbangan. |

Status diberikan per kompetensi, bukan berdasarkan perasaan bahwa satu topik sudah selesai.

## 5. Struktur Repository

Struktur awal yang disarankan:

```text
.
├── README.md
├── curriculum/
│   ├── source-materials/       # Lima kurikulum sumber, dipertahankan
│   └── integrated-roadmap.md   # Urutan belajar yang menghubungkan kelima bidang
├── daily-logs/
│   └── YYYY-MM-DD-day-XX.md    # Satu catatan untuk setiap sesi/hari belajar
├── batches/
│   └── batch-XX/
│       ├── objectives.md
│       ├── checklist.md
│       └── evaluation.md
├── notes/
│   ├── go/
│   ├── dsa/
│   ├── postgresql/
│   ├── middleware/
│   └── protocols/
├── experiments/                # Eksperimen kecil dan hasil pengamatan
├── projects/                    # Mini, semi-big, dan final project
└── docs/
    ├── decisions/               # Catatan keputusan teknis dan desain
    └── reports/                 # Laporan evaluasi, testing, dan observability
```

Folder boleh disesuaikan ketika kebutuhan nyata muncul. Jangan membuat abstraksi atau folder kosong hanya demi terlihat kompleks.

## 6. Daily Activity Log

Buat satu file di `daily-logs/` untuk setiap sesi belajar. Gunakan template berikut dan isi bagian yang relevan.

### Template harian

Salin bagian ini ke file baru, misalnya `daily-logs/YYYY-MM-DD-day-01.md`.

```markdown
# Day XX · [Judul/Fokus Sesi]

- **Tanggal:** YYYY-MM-DD
- **Tipe sesi:** Active Study / RESDAY / Weekly Integration
- **Batch:** Batch XX
- **Bidang utama:** Go / DSA / PostgreSQL / Middleware / Protocols / Integrasi
- **Topik terkait:**
- **Durasi (opsional):**
- **Status sesi:** In progress / Completed / Needs remediation

## 1. Target Hari Ini
- [ ] Target 1:
- [ ] Target 2:
- [ ] Target 3:

## 2. Daily Activity
| No. | Aktivitas | Apa yang saya kerjakan? | Hasil/bukti (path atau link) | Status |
| --- | --- |---| --- | --- |
| 1 | | | | Not started / In progress / Done |
| 2 | | | | Not started / In progress / Done |
| 3 | | | | Not started / In progress / Done |

## 3. Pemahaman
- **What:** Apa konsep yang dipelajari?
- **Why:** Masalah apa yang diselesaikan konsep ini?
- **How:** Bagaimana mekanismenya?
- **When:** Kapan konsep ini tepat digunakan?
- **Limitations:** Apa batasan atau kondisi gagalnya?

## 4. Bukti Kompetensi
- **Describe:** Apa yang dapat saya jelaskan tanpa menyalin materi?
- **Implement:** Apa yang berhasil saya buat/ubah/uji? Mandiri atau dengan bantuan?
- **Reason:** Keputusan apa yang dapat saya pertanggungjawabkan? Apa trade-off-nya?

## 5. Code Review & Design
- **Clean Code / Software Design principle:**
- **Bagian kode yang ditinjau:**
- **Temuan:**
- **Perbaikan atau alasan tidak diubah:**

## 6. Testing & Verification
| Test/eksperimen | Cara menjalankan | Hasil yang diharapkan | Hasil aktual | Status |
| --- | --- |---| --- | --- |
| | | | | |

## 7. Logs & Observability
- **Log/metric/hasil pengamatan:**
- **Apa yang terlihat?**
- **Apa yang belum diketahui?**

## 8. Blockers & Kesalahan
- **Masalah:**
- **Dugaan penyebab:**
- **Cara diagnosis:**
- **Penyelesaian atau status:**

## 9. UI/UX Review (isi bila UI relevan)
- **Design System concept:**
- **Motion recommendation:**
- **Skenario acceptance test:**
- **Hasil pengujian manual:**
- **Temuan aksesibilitas/usability/responsiveness:**

## 10. Evaluasi Kompetensi
| Kompetensi/topik | Describe | Implement | Reason | Bukti/catatan |
| --- | --- |---| --- | --- |
| | Not assessed / Exposed / Guided / Independent / Explainable | Not assessed / Exposed / Guided / Independent / Explainable | Not assessed / Exposed / Guided / Independent / Explainable | |

- **Hal yang sudah kuat:**
- **Gap yang masih ada:**
- **Perlu remedial?** Ya / Tidak

## 11. Refleksi & Langkah Berikutnya
- **Hal terpenting yang saya pahami hari ini:**
- **Hal yang masih membingungkan:**
- **Satu kesalahan/asumsi yang berhasil dikoreksi:**
- **Langkah berikutnya:**

## 12. Referensi
- Dokumentasi/sumber:
- File atau eksperimen terkait:
```

### Contoh pengisian (simulasi, bukan catatan progres aktual)

Contoh berikut hanya menunjukkan tingkat detail yang diharapkan. Ganti isi dan hasilnya dengan pekerjaan yang benar-benar dilakukan.

```markdown
# Day 01 · Go Setup dan Program Pertama

- **Tanggal:** 2026-12-18 (contoh format)
- **Tipe sesi:** Active Study
- **Batch:** Batch 01
- **Bidang utama:** Go
- **Topik terkait:** Environment, struktur program Go, menjalankan program
- **Durasi (opsional):** 90 menit
- **Status sesi:** Completed

## 1. Target Hari Ini
- [x] Memastikan Go terpasang dan versinya terbaca.
- [x] Membuat program Go sederhana.
- [x] Menjalankan program dan memahami alur eksekusinya.

## 2. Daily Activity
| No. | Aktivitas | Apa yang saya kerjakan? | Hasil/bukti (path atau link) | Status |
| --- | --- |---| --- | --- |
| 1 | Cek environment | Menjalankan `go version` dan memeriksa konfigurasi. | `notes/go/day-01-environment.md` | Done |
| 2 | Program pertama | Membuat dan menjalankan program sederhana. | `experiments/go/day-01/` | Done |
| 3 | Observasi error | Sengaja menjalankan perintah dari direktori yang salah lalu memeriksa pesan error. | `daily-logs/...` | Done |

## 3. Pemahaman
- **What:** Go adalah bahasa pemrograman yang digunakan untuk membangun program.
- **Why:** Environment yang benar diperlukan agar program dapat dibangun dan dijalankan secara konsisten.
- **How:** Toolchain Go membaca source code dan menjalankan proses build/run sesuai perintah yang digunakan.
- **When:** Pemeriksaan environment dilakukan saat setup awal atau ketika hasil build berbeda antar mesin.
- **Limitations:** Program yang berhasil dijalankan belum membuktikan bahwa logika program sudah benar.

## 4. Bukti Kompetensi
- **Describe:** Dapat menjelaskan fungsi `go version` dan perbedaan file source dengan program yang dijalankan.
- **Implement:** Membuat dan menjalankan program sederhana dengan panduan minimal.
- **Reason:** Belum cukup bukti untuk menjelaskan seluruh tahapan build secara mandiri.

## 5. Code Review & Design
- **Clean Code / Software Design principle:** Readability melalui nama yang jelas.
- **Bagian kode yang ditinjau:** Program pertama.
- **Temuan:** Nama fungsi dan variabel harus menjelaskan maksudnya.
- **Perbaikan atau alasan tidak diubah:** Mengganti nama yang terlalu umum menjadi lebih deskriptif.

## 6. Testing & Verification
| Test/eksperimen | Cara menjalankan | Hasil yang diharapkan | Hasil aktual | Status |
| --- | --- |---| --- | --- |
| Cek versi Go | `go version` | Versi Go tampil | Versi tampil | Pass |
| Jalankan program | `go run .` | Program berjalan | Program berjalan | Pass |

## 7. Logs & Observability
- **Log/metric/hasil pengamatan:** Output terminal dan pesan error dari toolchain.
- **Apa yang terlihat?** Perintah yang benar menghasilkan output; direktori/perintah yang keliru menghasilkan pesan error.
- **Apa yang belum diketahui?** Detail internal seluruh tahapan build.

## 8. Blockers & Kesalahan
- **Masalah:** Perintah dijalankan dari direktori yang tidak berisi module/program.
- **Dugaan penyebab:** Working directory tidak sesuai.
- **Cara diagnosis:** Memeriksa direktori aktif dan struktur file.
- **Penyelesaian atau status:** Berpindah ke direktori project lalu menjalankan ulang.

## 10. Evaluasi Kompetensi
| Kompetensi/topik | Describe | Implement | Reason | Bukti/catatan |
| --- | --- |---| --- | --- |
| Go environment | Independent | Independent | Guided | Perintah dan hasil tersimpan di log. |
| Alur build/run | Exposed | Guided | Exposed | Perlu tracing lebih lanjut. |

- **Hal yang sudah kuat:** Dapat memeriksa environment dan menjalankan program.
- **Gap yang masih ada:** Belum dapat menjelaskan detail proses build.
- **Perlu remedial?** Tidak untuk setup; tracing build dapat diperdalam saat relevan.

## 11. Refleksi & Langkah Berikutnya
- **Hal terpenting yang saya pahami hari ini:** Program yang berjalan belum tentu benar secara logika.
- **Hal yang masih membingungkan:** Tahapan internal build.
- **Satu kesalahan/asumsi yang berhasil dikoreksi:** Error perintah tidak selalu berarti instalasi Go rusak.
- **Langkah berikutnya:** Melanjutkan batch sesuai roadmap setelah kriteria sesi ini diverifikasi.
```

Jangan menyalin status `Pass`, `Independent`, atau hasil contoh ke catatan sendiri kecuali benar-benar dibuktikan.

## 7. RESDAY Log

Pada hari Kamis, gunakan sesi untuk mengingat kembali materi tanpa membuka catatan terlebih dahulu. Setelah itu, periksa jawaban dan catat gap.

```markdown
# RESDAY · Recall Review

- **Tanggal:** YYYY-MM-DD
- **Materi yang di-recall:**

## Recall tanpa melihat catatan
1. Pertanyaan:
   - Jawaban dari ingatan:
   - Koreksi setelah verifikasi:
2. Pertanyaan:
   - Jawaban dari ingatan:
   - Koreksi setelah verifikasi:

## Kesalahan atau bagian yang terlupa
-

## Konsep yang masih dapat dijelaskan
-

## Gap yang perlu dibawa ke sesi aktif berikutnya
-

## Bukti
- Catatan/jawaban:
- Referensi untuk verifikasi setelah recall:
```

Tidak ada materi baru atau kewajiban mengejar pekerjaan yang tertinggal pada RESDAY.

## 8. Batch Evaluation

Setiap batch memiliki file evaluasi tersendiri di `batches/batch-XX/evaluation.md`.

| Area | Hasil |
| --- | --- |
| Describe | Persentase/ringkasan bukti dan contoh penjelasan mandiri. |
| Implement | Persentase/ringkasan implementasi dan hasil test. |
| Reason | Persentase/ringkasan penalaran dan trade-off. |
| Critical gaps | Kompetensi kritis yang belum terbukti. |
| Remediation | Latihan terarah untuk gap yang ditemukan. |
| Decision | Completed / Needs remediation / Not assessed. |

Batch dapat dinyatakan selesai ketika bukti kompetensi melampaui 70% dan tidak ada kompetensi kritis yang berada di nol. Nilai tidak boleh dinaikkan hanya agar batch terlihat selesai. Bila belum memenuhi kriteria, lakukan remedial yang spesifik, bukan mengulang semua materi tanpa alasan.

## 9. Perfectionism & Scope Protection

Kualitas penting, tetapi penyempurnaan tanpa batas dapat menghambat pembelajaran dan meningkatkan risiko regresi.

- **Warning 1 · Scope Drift:** pekerjaan mulai keluar dari tujuan batch atau acceptance criteria. Catat sebagai improvement dan kembali ke sasaran utama.
- **Warning 2 · Diminishing Returns / Regression Risk:** penyempurnaan berulang memberi manfaat kecil atau mulai meningkatkan kompleksitas/regression risk. Bekukan bagian yang kriterianya sudah terpenuhi, kecuali ada defect nyata.
- **Warning 3 · Stabilization Lock:** scope sudah tidak stabil setelah peringatan sebelumnya. Hentikan penambahan fitur, desain, atau perluasan pembahasan untuk scope tersebut. Fokus hanya pada diagnosis, perbaikan, pengembalian baseline bila perlu, pengujian ulang, dan dokumentasi stabilisasi.

Peringatan ini tidak digunakan untuk mengabaikan bug, masalah keamanan, pelanggaran aksesibilitas, atau acceptance criteria yang belum terpenuhi. Peringatan di-reset ketika scope diterima dan stabil atau ketika scope baru yang benar-benar berbeda dimulai.

## 10. Definition of Done untuk Satu Sesi

Satu sesi tidak harus menghasilkan banyak kode. Sesi dianggap memiliki hasil yang dapat ditinjau ketika:

- Target sesi dan aktivitas yang dilakukan tercatat.
- Ada bukti nyata: kode, test, eksperimen, diagnosis, diagram, recall, penjelasan, atau hasil review.
- Temuan, blocker, dan gap dicatat secara jujur.
- Status Describe, Implement, dan Reason diperbarui berdasarkan bukti.
- Langkah berikutnya jelas dan tetap berada dalam scope.

## 11. Prinsip Penutup

**Learn deliberately. Build incrementally. Verify with evidence. Explain your decisions.**

Repository ini adalah rekam jejak proses engineering. Konsistensi, kejujuran evaluasi, dan kemampuan menjelaskan keputusan lebih bernilai daripada banyaknya commit atau tampilan progres yang sempurna.
