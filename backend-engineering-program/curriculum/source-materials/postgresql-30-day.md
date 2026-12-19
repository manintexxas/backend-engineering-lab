# 30-Day PostgreSQL Engineering Bootcamp

**Jalur:** Database Engineering untuk Backend Developer  
**Database utama:** PostgreSQL  
**Durasi:** 30 hari  
**Intensitas yang disarankan:** 4-5 jam per hari (sekitar 120-150 jam total)  
**Target utama:** mampu merancang, mengimplementasikan, menguji, dan memecahkan masalah database dalam aplikasi backend Go.

> **Catatan tentang target "1%"**  
> Tidak ada cara yang jujur untuk menjamin seseorang masuk persentil 1% ahli PostgreSQL hanya dalam 30 hari. Keahlian tingkat tinggi membutuhkan pengalaman menghadapi sistem dan masalah produksi. Program ini menargetkan kompetensi yang jauh di atas sekadar CRUD dan membangun fondasi kuat untuk posisi Backend Engineer Intern.

---

## 1. Definisi level kemampuan

| Level | Kemampuan | Bukti kompetensi |
|---|---|---|
| L0: Unfamiliar | Belum memahami database | Mampu menjelaskan fungsi dasar database dan DBMS |
| L1: Fundamental | Memahami database relasional | Mampu membuat database, schema, dan tabel |
| L2: SQL Practitioner | Mampu mengolah data dengan SQL | Mampu mengerjakan CRUD, JOIN, dan agregasi |
| L3: Database Developer | Mampu merancang struktur data aplikasi | Memahami relasi, constraints, normalization, dan transactions |
| L4: Backend Integrator | Mampu menghubungkan database dengan Go | Mampu membuat repository, mengelola koneksi, transaksi, dan error |
| L5: Independent Engineer | Mampu menguji dan menyelesaikan masalah database umum | Mampu melakukan debugging, testing, dan optimasi dasar |
| L6: Advanced Practitioner | Mampu menangani kebutuhan database lebih kompleks | Memahami concurrency dan operasi database tingkat lanjut |

**Target untuk persiapan magang:** L4 yang kuat, dengan sebagian kemampuan L5. L6 adalah pengembangan lanjutan, bukan syarat awal untuk menjadi intern.

---

## 2. Aturan belajar

1. **Praktik lebih banyak daripada membaca.** Jangan menghabiskan seluruh sesi untuk menonton tutorial atau membaca dokumentasi.
2. **Coba sendiri sebelum meminta solusi AI.** Saat buntu, minta petunjuk atau pertanyaan pemandu terlebih dahulu.
3. **Verifikasi hasil.** Jalankan query, periksa data, baca error, dan uji kondisi gagal.
4. **Jangan hanya mengejar kode berhasil.** Kamu harus dapat menjelaskan mengapa implementasi bekerja.
5. **Simpan bukti belajar.** Setiap hari menghasilkan SQL, catatan eksperimen, test, diagram, atau dokumentasi.
6. **Gunakan database lab terisolasi.** Jangan bereksperimen destruktif pada database utama FIXBACK atau database yang berisi data penting.
7. **Jangan melompat karena sudah mengenali istilah.** Pindah materi setelah dapat menyelesaikan praktik dan menjelaskan hasilnya.

### Alokasi waktu harian

| Aktivitas | Durasi |
|---|---:|
| Recall materi sebelumnya tanpa catatan | 30 menit |
| Memahami konsep baru | 45 menit |
| Implementasi | 90 menit |
| Latihan dan eksperimen | 60 menit |
| Debugging dan negative testing | 45 menit |
| Evaluasi dan dokumentasi | 30 menit |
| **Total** | **5 jam** |

Durasi ini adalah panduan. Materi yang sulit boleh membutuhkan waktu tambahan. Jangan mengorbankan pemahaman hanya agar jadwal terlihat selesai.

---

# Minggu 1 — Fondasi PostgreSQL dan SQL

**Tujuan:** memahami model relasional, lingkungan PostgreSQL, struktur tabel, tipe data, dan operasi data dasar.

## Hari 1 — Database architecture dan lingkungan PostgreSQL

**Materi**
- Data, informasi, database, dan DBMS.
- Perbedaan database dengan DBMS.
- Konsep client-server.
- PostgreSQL server, database, connection, dan client.
- Pengenalan terminal `psql` dan GUI database client.

**Praktik**
- Instal PostgreSQL atau jalankan melalui Docker.
- Hubungkan ke server menggunakan `psql`.
- Buat database khusus latihan.
- Jalankan `SELECT version();` dan `SELECT current_database();`.
- Buat dan hapus satu database latihan.

**Eksperimen**
- Bedakan server PostgreSQL yang berjalan dengan database yang ada di dalam server.
- Tutup koneksi dan amati apa yang terjadi ketika query dikirim lagi.
- Bandingkan penggunaan `psql` dan GUI client.

**Output:** catatan cara menjalankan PostgreSQL, membuka koneksi, dan membuat database lab.

## Hari 2 — Relational model, schema, table, row, dan column

**Materi**
- Relational database.
- Table, row, column, record, dan attribute.
- Database dan schema.
- Relasi antartabel secara konseptual.

**Praktik**
- Buat schema `social_app`.
- Buat tabel `users` dan `posts` tanpa relasi terlebih dahulu.
- Masukkan beberapa baris data.
- Periksa struktur dan isi tabel.

**Eksperimen**
- Bandingkan satu tabel besar dengan beberapa tabel yang terpisah.
- Identifikasi data yang berulang dan berpotensi menimbulkan inkonsistensi.

**Output:** dua tabel sederhana dan diagram hubungan awal.

## Hari 3 — Data types

**Materi**
- Integer: `SMALLINT`, `INTEGER`, `BIGINT`.
- Angka desimal: `NUMERIC`, `REAL`, `DOUBLE PRECISION`.
- `TEXT`, `VARCHAR`, `BOOLEAN`.
- `DATE`, `TIME`, `TIMESTAMP`, `TIMESTAMPTZ`.
- `UUID`, `JSON`, dan `JSONB`.
- Perbedaan `NULL` dan nilai kosong.

**Praktik**
- Pilih tipe data untuk kolom user, post, status, jumlah, dan waktu.
- Masukkan nilai yang valid dan tidak valid.
- Periksa hasil penyimpanan dan representasinya.

**Eksperimen**
- Bandingkan `TIMESTAMP` dan `TIMESTAMPTZ`.
- Bandingkan `TEXT` dan `VARCHAR(n)`.
- Uji perbandingan terhadap `NULL`.
- Diskusikan kapan JSONB masuk akal dan kapan data sebaiknya menjadi kolom relasional.

**Output:** tabel dengan tipe data yang dipilih beserta alasan pemilihannya.

## Hari 4 — DDL dan pengelolaan schema

**Materi**
- `CREATE DATABASE`, `CREATE SCHEMA`, `CREATE TABLE`.
- `ALTER TABLE`.
- `DROP TABLE` dan `TRUNCATE`.
- `DEFAULT` dan generated identity.

**Praktik**
- Buat tabel dari requirement sederhana.
- Tambahkan kolom dengan `ALTER TABLE`.
- Ubah default value.
- Hapus tabel latihan dan buat ulang.

**Eksperimen**
- Amati efek `DROP`, `DELETE`, dan `TRUNCATE`.
- Uji perubahan kolom pada tabel yang sudah berisi data.
- Catat perubahan yang berpotensi merusak data.

**Output:** file SQL untuk membuat dan mengubah schema.

## Hari 5 — Constraints dan integritas data

**Materi**
- `PRIMARY KEY`.
- `FOREIGN KEY`.
- `UNIQUE`.
- `NOT NULL`.
- `CHECK`.
- `ON DELETE` dan `ON UPDATE` actions.

**Praktik**
- Tambahkan primary key pada users dan posts.
- Hubungkan `posts.user_id` ke `users.id`.
- Tambahkan aturan unik untuk username.
- Tambahkan CHECK untuk nilai yang memiliki batas.

**Eksperimen**
- Masukkan primary key duplikat.
- Masukkan username duplikat.
- Masukkan foreign key yang tidak ada.
- Hapus parent row yang masih memiliki child row.
- Bandingkan `ON DELETE RESTRICT`, `CASCADE`, dan `SET NULL`.

**Output:** schema yang menjaga integritas data melalui constraints.

## Hari 6 — DML dan CRUD

**Materi**
- `INSERT`.
- `SELECT`.
- `UPDATE`.
- `DELETE`.
- `RETURNING`.
- Parameter dan ekspresi SQL dasar.

**Praktik**
- Buat, baca, ubah, dan hapus user serta post.
- Gunakan `RETURNING` untuk mendapatkan data hasil perubahan.
- Buat query yang membatasi baris menggunakan `WHERE`.

**Eksperimen**
- Amati risiko `UPDATE` tanpa `WHERE`.
- Amati risiko `DELETE` tanpa `WHERE`.
- Uji operasi terhadap ID yang tidak ditemukan.
- Bedakan hasil query yang mengembalikan nol baris dengan query yang error.

**Output:** kumpulan query CRUD yang dapat dijalankan ulang.

## Hari 7 — Ujian mingguan I

**Tugas tanpa mengikuti tutorial langkah demi langkah**
- Buat database dan schema baru.
- Buat tabel users dan posts.
- Pilih tipe data.
- Terapkan primary key, foreign key, unique, not null, dan check constraint.
- Masukkan data.
- Selesaikan operasi CRUD.
- Jelaskan bagaimana PostgreSQL menolak data yang tidak valid.

**Kriteria lulus**
- Struktur database bisa dibuat ulang dari file SQL.
- Query CRUD berjalan sesuai kebutuhan.
- Kamu dapat menjelaskan setiap constraint.
- Kamu dapat menjelaskan perbedaan `NULL`, string kosong, dan nilai default.

---

# Minggu 2 — SQL dari dasar sampai intermediate/advanced

**Tujuan:** mampu menerjemahkan kebutuhan aplikasi menjadi query dan memahami hasilnya.

## Hari 8 — Filtering dan operator

**Materi**
- `WHERE`.
- `AND`, `OR`, `NOT`.
- `IN`, `NOT IN`, `BETWEEN`.
- `LIKE` dan `ILIKE`.
- `IS NULL` dan `IS NOT NULL`.
- Operator perbandingan.

**Praktik**
- Cari user berdasarkan status.
- Cari post berdasarkan rentang tanggal.
- Cari username berdasarkan pola.
- Cari data yang memiliki kolom NULL.

**Eksperimen**
- Uji prioritas operator `AND` dan `OR`.
- Uji perilaku `NOT IN` ketika subquery mengandung NULL.
- Bandingkan `LIKE` dan `ILIKE`.

**Output:** 15 query filtering dengan hasil yang dapat dijelaskan.

## Hari 9 — Sorting dan pagination

**Materi**
- `ORDER BY`.
- `ASC` dan `DESC`.
- `LIMIT` dan `OFFSET`.
- Pagination berbasis offset.
- Keyset pagination secara konseptual dan praktik.

**Praktik**
- Ambil 10 post terbaru.
- Buat halaman kedua hasil query.
- Buat pagination dengan pasangan kolom yang stabil, misalnya `created_at` dan `id`.

**Eksperimen**
- Tambahkan data baru di antara dua permintaan halaman.
- Amati potensi data terlewat atau berulang pada offset pagination.
- Bandingkan query offset dengan keyset pagination.

**Output:** dua implementasi pagination dan penjelasan trade-off-nya.

## Hari 10 — JOIN

**Materi**
- `INNER JOIN`.
- `LEFT JOIN`.
- `RIGHT JOIN`.
- Self join.
- Join condition.
- Duplikasi baris akibat hubungan one-to-many.

**Praktik**
- Tampilkan post beserta username pemiliknya.
- Tampilkan seluruh user termasuk yang belum memiliki post.
- Tampilkan komentar beserta penulis dan post terkait.

**Eksperimen**
- Bandingkan `INNER JOIN` dan `LEFT JOIN`.
- Pindahkan kondisi antara `ON` dan `WHERE`, lalu amati perbedaan hasil.
- Temukan mengapa satu post dapat muncul beberapa kali setelah join ke comments.

**Output:** 10 query JOIN dengan penjelasan jumlah dan makna baris hasil.

## Hari 11 — Aggregation

**Materi**
- `COUNT`, `SUM`, `AVG`, `MIN`, `MAX`.
- `GROUP BY`.
- `HAVING`.
- Agregasi dengan JOIN.

**Praktik**
- Hitung jumlah post per user.
- Hitung komentar per post.
- Cari rata-rata post per user.
- Cari user yang memiliki lebih dari lima post.

**Eksperimen**
- Bandingkan `WHERE` dan `HAVING`.
- Bandingkan `COUNT(*)` dengan `COUNT(column)`.
- Amati perbedaan hasil agregasi pada LEFT JOIN.

**Output:** laporan statistik sederhana yang dibuat melalui SQL.

## Hari 12 — Subqueries dan CTE

**Materi**
- Scalar subquery.
- Subquery di `FROM` dan `WHERE`.
- `EXISTS` dan `NOT EXISTS`.
- Common Table Expressions (`WITH`).

**Praktik**
- Cari user yang memiliki post.
- Cari user yang tidak memiliki post.
- Cari post dengan jumlah komentar di atas rata-rata.
- Pecah query laporan kompleks menggunakan CTE.

**Eksperimen**
- Bandingkan JOIN dengan EXISTS untuk kebutuhan tertentu.
- Ubah query bertingkat menjadi CTE dan bandingkan keterbacaannya.

**Output:** lima query yang menggunakan subquery atau CTE.

## Hari 13 — Window functions

**Materi**
- `OVER`.
- `PARTITION BY`.
- `ORDER BY` di window.
- `ROW_NUMBER`.
- `RANK` dan `DENSE_RANK`.
- `LAG` dan `LEAD`.

**Praktik**
- Ranking user berdasarkan jumlah post.
- Cari post terbaru setiap user.
- Bandingkan aktivitas user antarperiode.
- Buat nomor urut post per user.

**Eksperimen**
- Bandingkan `GROUP BY` dengan window function.
- Amati perbedaan `ROW_NUMBER`, `RANK`, dan `DENSE_RANK` ketika terdapat nilai sama.

**Output:** lima query window function dan penjelasan kapan fitur tersebut berguna.

## Hari 14 — Ujian mingguan II

**Tugas**
Selesaikan sekurangnya 20 kebutuhan query baru dari schema social application, mencakup:
- Filtering.
- Sorting dan pagination.
- JOIN.
- Aggregation.
- Subquery atau CTE.
- Window function.

**Kriteria lulus**
- Hasil query benar, bukan hanya sintaksnya valid.
- Dapat menjelaskan mengapa suatu baris muncul atau tidak muncul.
- Dapat mengidentifikasi duplikasi akibat JOIN.
- Dapat memilih pendekatan query yang mudah dipelihara.

---

# Minggu 3 — Database design, transaksi, dan konsistensi

**Tujuan:** merancang schema dari kebutuhan bisnis dan memahami perilaku database ketika banyak transaksi berjalan.

## Hari 15 — ERD dan database design

**Materi**
- Entity, attribute, dan relationship.
- Cardinality.
- One-to-one.
- One-to-many.
- Many-to-many.
- ERD dan mapping ke tabel relasional.

**Praktik**
Rancang schema untuk:
- Users.
- Posts.
- Comments.
- Likes.
- Follows.
- Notifications.

**Eksperimen**
- Tentukan primary key dan foreign key.
- Identifikasi relasi opsional dan wajib.
- Tentukan data mana yang perlu disimpan dan mana yang dapat dihitung.

**Output:** ERD, daftar tabel, dan penjelasan relasi.

## Hari 16 — Normalization

**Materi**
- Data redundancy.
- Insert, update, dan delete anomalies.
- First Normal Form (1NF).
- Second Normal Form (2NF).
- Third Normal Form (3NF).
- Denormalization sebagai keputusan terukur.

**Praktik**
- Mulai dari tabel gabungan yang sengaja dibuat buruk.
- Identifikasi redundansi.
- Pecah tabel secara bertahap.
- Pastikan kebutuhan query tetap dapat dipenuhi.

**Eksperimen**
- Buat contoh update anomaly.
- Perbaiki desain dan bandingkan hasilnya.
- Diskusikan kapan denormalization mungkin diperlukan.

**Output:** dokumen sebelum/sesudah normalization beserta alasan perubahan.

## Hari 17 — Transactions dan ACID

**Materi**
- `BEGIN`.
- `COMMIT`.
- `ROLLBACK`.
- `SAVEPOINT`.
- Atomicity, Consistency, Isolation, Durability.

**Praktik**
- Buat transaksi multi-statement.
- Simulasikan transfer saldo antardua akun latihan.
- Buat operasi yang gagal di tengah transaksi.
- Amati hasil rollback.

**Eksperimen**
- Jalankan setiap statement secara terpisah dibanding dalam transaksi.
- Hentikan transaksi sebelum commit.
- Gunakan savepoint untuk rollback parsial.

**Output:** simulasi transaksi yang menjaga konsistensi data.

## Hari 18 — MVCC dan transaction isolation

**Materi**
- MVCC secara konseptual.
- Snapshot.
- Read Committed.
- Repeatable Read.
- Serializable.
- Dirty read, non-repeatable read, dan phantom secara konseptual.

**Praktik**
- Buka dua sesi `psql`.
- Jalankan transaksi secara berurutan dan bersamaan.
- Amati data yang terlihat pada tiap sesi.
- Bandingkan perilaku isolation level.

**Eksperimen**
- Baca row dari sesi pertama.
- Ubah row dan commit dari sesi kedua.
- Baca ulang dari sesi pertama sesuai isolation level.
- Catat hasil aktual dan jelaskan alasannya.

**Output:** catatan eksperimen dua sesi beserta timeline transaksi.

## Hari 19 — Locks dan concurrency

**Materi**
- Row-level locks.
- Table-level locks secara dasar.
- `SELECT ... FOR UPDATE`.
- Lock wait.
- Deadlock.
- Urutan pengambilan lock.

**Praktik**
- Buat dua sesi yang mengubah row yang sama.
- Gunakan `FOR UPDATE`.
- Amati proses menunggu lock.
- Buat simulasi deadlock di database lab.

**Eksperimen**
- Ambil lock pada dua row dengan urutan yang berlawanan di dua sesi.
- Periksa error deadlock.
- Ulangi dengan urutan lock konsisten.

**Output:** laporan singkat tentang lock wait dan deadlock.

## Hari 20 — Upsert, uniqueness, dan idempotency

**Materi**
- `INSERT ... ON CONFLICT`.
- Unique constraint dan unique index.
- Upsert.
- Idempotency secara konseptual.
- Race condition saat validasi dilakukan hanya di aplikasi.

**Praktik**
- Buat operasi like yang tidak boleh terduplikasi untuk kombinasi user dan post.
- Gunakan unique constraint.
- Gunakan `ON CONFLICT` untuk menangani percobaan duplikat.

**Eksperimen**
- Kirim dua operasi bersamaan untuk membuat data unik yang sama.
- Bandingkan validasi aplikasi saja dengan constraint database.
- Amati bagaimana database menjadi penjaga integritas terakhir.

**Output:** operasi upsert yang aman terhadap duplikasi.

## Hari 21 — Database migrations

**Materi**
- Migration versioning.
- Up migration dan down migration.
- Perubahan schema yang kompatibel.
- Additive migration.
- Risiko perubahan kolom pada aplikasi yang sedang berjalan.

**Praktik**
- Buat migration awal.
- Tambah kolom melalui migration baru.
- Jalankan migration dari database kosong.
- Jalankan migration pada database yang sudah memiliki data.
- Uji rollback di database lab.

**Eksperimen**
- Ubah kolom yang memiliki data.
- Simulasikan migration gagal.
- Diskusikan mengapa perubahan destructive perlu perencanaan.

**Output:** rangkaian migration yang bisa dijalankan ulang sesuai tool yang dipilih.

---

# Minggu 4 — Performance, Go integration, testing, security, dan operations

**Tujuan:** menerapkan PostgreSQL dalam backend dan memahami kebutuhan operasional dasar.

## Hari 22 — Indexing

**Materi**
- Tujuan index.
- B-Tree.
- Composite index.
- Unique index.
- Partial index.
- Trade-off index terhadap write dan storage.

**Praktik**
- Buat dataset yang cukup besar.
- Ukur query filtering dan sorting.
- Tambahkan index yang sesuai pola query.
- Bandingkan hasil sebelum dan sesudah.

**Eksperimen**
- Uji urutan kolom pada composite index.
- Uji partial index.
- Amati bahwa index tidak selalu dipilih planner.

**Output:** catatan alasan memilih index untuk beberapa query.

## Hari 23 — Query execution plan

**Materi**
- `EXPLAIN`.
- `EXPLAIN ANALYZE`.
- Sequential Scan.
- Index Scan dan Bitmap Index Scan.
- Nested Loop, Hash Join, dan Merge Join secara konseptual.
- Estimated rows dan actual rows.

**Praktik**
- Analisis beberapa query dari proyek latihan.
- Baca execution plan.
- Temukan estimasi row yang meleset.
- Bandingkan query sebelum dan sesudah index.

**Eksperimen**
- Ubah ukuran dataset.
- Jalankan `ANALYZE`.
- Bandingkan execution plan.
- Jangan menyimpulkan performa hanya dari satu angka atau satu kali pengukuran.

**Output:** laporan sederhana analisis tiga query.

## Hari 24 — PostgreSQL dari Go

**Materi**
- `database/sql`.
- Driver PostgreSQL.
- `sql.Open` dan verifikasi koneksi.
- `Query`, `QueryRow`, `Exec`.
- `Scan`.
- Parameterized query.

**Praktik**
- Buat program Go yang terhubung ke database lab.
- Buat user melalui Go.
- Ambil data user.
- Update dan delete data.
- Tangani `sql.ErrNoRows`.

**Eksperimen**
- Kirim input yang mengandung karakter SQL khusus.
- Pastikan query menggunakan parameter, bukan string concatenation.
- Uji data NULL dan tipe yang tidak cocok.

**Output:** aplikasi Go kecil dengan operasi database dasar.

## Hari 25 — Repository, connection pool, dan transaksi Go

**Materi**
- Tanggung jawab repository.
- Connection pool.
- `SetMaxOpenConns`, `SetMaxIdleConns`, dan connection lifetime.
- `context.Context` dan timeout.
- `BeginTx`, `Commit`, dan `Rollback`.
- Error propagation.

**Praktik**
- Pisahkan handler, service, dan repository.
- Buat repository untuk users dan posts.
- Tambahkan context ke operasi database.
- Implementasikan satu transaksi dari service.

**Eksperimen**
- Hentikan database ketika aplikasi berjalan.
- Gunakan context timeout.
- Simulasikan kegagalan pada langkah kedua transaksi.
- Periksa apakah rollback dilakukan.

**Output:** mini backend Go dengan repository PostgreSQL.

## Hari 26 — Database testing

**Materi**
- Unit test dan integration test.
- Test database yang terisolasi.
- Test fixtures.
- Cleanup.
- Test terhadap constraint dan transaksi.
- Menghindari ketergantungan urutan test.

**Praktik**
- Siapkan database khusus testing.
- Uji repository menggunakan PostgreSQL sungguhan.
- Uji data ditemukan dan tidak ditemukan.
- Uji duplicate key.
- Uji foreign key violation.
- Uji rollback.

**Eksperimen**
- Jalankan test berulang.
- Jalankan test secara paralel hanya setelah memahami isolasinya.
- Pastikan test tidak menyentuh database development atau production.

**Output:** kumpulan integration test repository.

## Hari 27 — Database security

**Materi**
- Role dan user.
- `GRANT` dan `REVOKE`.
- Least privilege.
- SQL injection.
- Parameterized query.
- Credential dan environment variables.
- Prinsip pemisahan akun aplikasi dan administrator.

**Praktik**
- Buat role aplikasi dengan privilege terbatas.
- Buat role read-only.
- Uji akses yang diizinkan dan ditolak.
- Periksa penggunaan parameterized query di Go.

**Eksperimen**
- Coba akses tabel yang tidak diberikan privilege.
- Uji input berbahaya pada query yang diparameterisasi.
- Periksa agar password tidak masuk ke source code atau log.

**Output:** konfigurasi role dan catatan security dasar.

## Hari 28 — Backup, restore, monitoring, dan maintenance

**Materi**
- `pg_dump` dan `pg_restore`.
- Backup logical secara dasar.
- Monitoring koneksi dan aktivitas query.
- `pg_stat_activity`.
- `VACUUM` dan autovacuum.
- `ANALYZE`.

**Praktik**
- Buat backup database lab.
- Restore ke database baru.
- Bandingkan isi database sebelum dan sesudah restore.
- Periksa aktivitas koneksi.
- Jalankan `ANALYZE` dan pahami kegunaannya.

**Eksperimen**
- Simulasikan salah konfigurasi koneksi.
- Periksa query yang berjalan.
- Amati statistik tabel secara dasar.

**Output:** prosedur backup/restore yang berhasil dibuktikan.

---

# Hari 29 — Capstone project: Mini Social Database

Bangun satu database untuk mini social application.

## Entitas utama

```text
users
  |--- posts
  |      |--- comments
  |      |--- likes
  |
  |--- follows
  |
  |--- notifications
```

## Kebutuhan implementasi

1. Rancang ERD dari requirement.
2. Buat seluruh tabel dan relasi.
3. Terapkan primary key, foreign key, unique, check, dan not-null constraints.
4. Buat migration.
5. Implementasikan CRUD.
6. Buat query multi-table dan agregasi.
7. Implementasikan transaksi untuk operasi multi-langkah.
8. Tangani data duplikat menggunakan constraints dan `ON CONFLICT`.
9. Tambahkan index berdasarkan query yang benar-benar digunakan.
10. Buat repository Go.
11. Tulis integration test menggunakan PostgreSQL.
12. Dokumentasikan cara menjalankan proyek.

**Batasan:** gunakan database lab terpisah. Jangan menggunakan database utama FIXBACK.

**Output:** repository proyek yang bisa dijalankan ulang oleh orang lain.

---

# Hari 30 — Final examination

Dapatkan requirement baru yang belum pernah dikerjakan sebelumnya. Kerjakan percobaan pertama tanpa AI.

## Tantangan

- Rancang struktur database dari kebutuhan bisnis.
- Buat tabel, relasi, dan constraints.
- Tulis query untuk beberapa kebutuhan laporan.
- Implementasikan transaksi multi-langkah.
- Tangani operasi duplikat.
- Uji dua transaksi yang berjalan bersamaan.
- Analisis satu query yang lambat.
- Hubungkan satu fitur dengan Go.
- Tulis integration test.
- Jelaskan alasan keputusan teknis.

## Rubrik penilaian

| Area | Bobot |
|---|---:|
| Database design dan data integrity | 20 |
| SQL dan query correctness | 20 |
| Transaction dan concurrency | 15 |
| Index dan query optimization | 15 |
| Go integration | 15 |
| Testing, security, dan operations | 15 |
| **Total** | **100** |

**Target kelulusan internal:** minimal 80/100 dan tidak ada area dengan nilai nol. Ini adalah standar latihan pribadi, bukan standar sertifikasi atau jaminan penerimaan perusahaan.

---

## 3. Aturan penggunaan AI

AI adalah alat bantu, bukan pengganti proses berpikir.

| Pola penggunaan | Penilaian pembelajaran |
|---|---|
| AI membuat seluruh implementasi dan kamu langsung menyalin | Rendah |
| AI menjelaskan konsep atau istilah | Baik |
| AI memberi petunjuk debugging | Sangat baik |
| AI membuat test dari requirement yang kamu susun | Baik |
| AI mereview implementasimu | Sangat baik |
| AI memperbaiki bug tanpa kamu memahami penyebabnya | Rendah |
| Kamu mengulang implementasi tanpa AI setelah review | Sangat baik |

### Prompt investigasi yang disarankan

```text
Saya sedang mempelajari PostgreSQL dan ingin memahami [TOPIK].

Jangan langsung memberikan solusi lengkap.

1. Jelaskan konsep dan masalah yang diselesaikan.
2. Jelaskan mekanisme kerjanya.
3. Tunjukkan contoh sederhana.
4. Berikan satu latihan yang harus saya kerjakan sendiri.
5. Berikan petunjuk bertahap jika saya buntu.
6. Setelah saya menjawab, evaluasi ketepatan konsep dan implementasi saya.
7. Jangan menganggap jawaban benar hanya karena query berhasil dijalankan.

Pisahkan fakta, asumsi, dan hal yang perlu diverifikasi.
```

---

## 4. Struktur repository pembelajaran

Simpan seluruh hasil belajar dalam satu repository agar perkembangan dan kesalahan dapat ditinjau kembali.

```text
postgres-engineering-lab/
|
+-- README.md
+-- day-01/
|   +-- notes.md
|   +-- practice.sql
|   +-- experiments.md
|   +-- result.md
+-- day-02/
|   +-- notes.md
|   +-- practice.sql
|   +-- experiments.md
|   +-- result.md
+-- ...
+-- day-30/
|   +-- notes.md
|   +-- practice.sql
|   +-- experiments.md
|   +-- result.md
+-- capstone/
    +-- migrations/
    +-- queries/
    +-- internal/
    +-- tests/
    +-- README.md
```

### Template catatan harian

```markdown
# Day XX — [Topic]

## Learning goals
- [ ] Goal 1
- [ ] Goal 2

## Concepts
- Concept:
- Problem it solves:
- How it works:

## Implementation
- What I built:
- Commands or queries:
- Result:

## Experiments
- Expected behavior:
- Actual behavior:
- Explanation:

## Bugs and mistakes
- Symptom:
- Root cause:
- Fix:

## What I can explain without AI
- ...

## Remaining gaps
- ...

## Self-assessment
- Implementation: 0 / 1 / 2
- Understanding: 0 / 1 / 2
- Debugging: 0 / 1 / 2
- Verification: 0 / 1 / 2
```

---

## 5. Cara mengukur penguasaan

Nilai setiap area dari 0 sampai 2:

- **0:** belum bisa melakukannya.
- **1:** bisa dengan bantuan atau arahan.
- **2:** bisa secara mandiri dan mampu menjelaskan hasilnya.

| Area | Nilai maksimal |
|---|---:|
| Data types dan schema | 2 |
| Constraints dan relasi | 2 |
| CRUD dan filtering | 2 |
| JOIN dan aggregation | 2 |
| Subquery dan window functions | 2 |
| Database design dan normalization | 2 |
| Transactions dan isolation | 2 |
| Concurrency dan locking | 2 |
| Migrations | 2 |
| Index dan EXPLAIN | 2 |
| Go integration | 2 |
| Testing | 2 |
| Security | 2 |
| Backup dan restore | 2 |
| Penjelasan teknis | 2 |
| **Total** | **30** |

Skor bukan pengganti ujian praktik. Gunakan skor untuk menemukan area yang perlu diulang, bukan untuk mengklaim level profesional.

---

## 6. Prioritas untuk target Backend Intern

Tidak semua topik harus mencapai kedalaman yang sama dalam bulan pertama.

| Materi | Prioritas |
|---|---|
| Fondasi PostgreSQL dan SQL | Wajib kuat |
| Data types, constraints, dan relationships | Wajib kuat |
| JOIN, aggregation, dan query umum | Wajib kuat |
| Database design dan normalization | Wajib dipraktikkan |
| Transactions dan concurrency dasar | Wajib dipraktikkan |
| Go integration dan repository | Wajib kuat |
| Integration testing | Wajib dipraktikkan |
| Index dan EXPLAIN | Dasar sampai menengah |
| Security, backup, dan monitoring | Dasar |
| Replication, sharding, high availability tingkat lanjut | Tunda |
| Internal WAL dan storage engine secara mendalam | Tunda |
| PostGIS tingkat lanjut | Tahap spesialisasi berikutnya |

Jangan menunggu menguasai seluruh operasi database tingkat lanjut sebelum mulai melamar magang. Setelah fondasi, integrasi Go, dan testing dasar sudah dapat dibuktikan, mulai kirim lamaran sambil melanjutkan pembelajaran.

---

## 7. Referensi utama

Utamakan dokumentasi resmi dan latihan langsung.

1. [PostgreSQL Official Tutorial](https://www.postgresql.org/docs/current/tutorial.html) — pengenalan dan latihan dasar.
2. [PostgreSQL SQL Commands](https://www.postgresql.org/docs/current/sql.html) — referensi perintah SQL.
3. [PostgreSQL Data Definition](https://www.postgresql.org/docs/current/ddl.html) — schema dan struktur data.
4. [PostgreSQL Constraints](https://www.postgresql.org/docs/current/ddl-constraints.html) — integritas data.
5. [PostgreSQL Transactions](https://www.postgresql.org/docs/current/tutorial-transactions.html) — transaksi.
6. [PostgreSQL Concurrency Control](https://www.postgresql.org/docs/current/mvcc.html) — MVCC dan concurrency.
7. [PostgreSQL Explicit Locking](https://www.postgresql.org/docs/current/explicit-locking.html) — locking.
8. [PostgreSQL EXPLAIN](https://www.postgresql.org/docs/current/using-explain.html) — analisis query plan.
9. [PostgreSQL Backup and Restore](https://www.postgresql.org/docs/current/backup.html) — backup dan pemulihan.
10. [Go: Accessing relational databases](https://go.dev/doc/database/) — integrasi database dengan Go.
11. [SQLBolt](https://sqlbolt.com/) — latihan SQL interaktif.
12. [PostgreSQL Exercises](https://pgexercises.com/) — latihan PostgreSQL.
13. [PostGIS Documentation](https://postgis.net/documentation/) — materi spesialisasi spasial setelah fondasi.

**Catatan versi:** gunakan major version PostgreSQL yang sesuai dengan lingkungan proyek. Dokumentasi resmi menyediakan pilihan versi; jangan mengasumsikan semua fitur tersedia di semua versi.

---

## 8. Definisi keberhasilan program

Pada akhir 30 hari, sasaran yang ingin dibuktikan adalah:

- Mampu merancang schema dari requirement baru.
- Mampu memilih data types dan constraints dengan alasan yang jelas.
- Mampu menulis query SQL dasar sampai menengah tanpa AI.
- Mampu menjelaskan JOIN, aggregation, subquery, dan window function.
- Memahami transaksi, isolation, locking, dan race condition dasar.
- Mampu membuat migration.
- Mampu mengintegrasikan PostgreSQL dengan Go melalui repository.
- Mampu menulis integration test menggunakan PostgreSQL.
- Mampu membaca execution plan dan memahami index dasar.
- Mampu melakukan backup dan restore pada database lab.
- Mampu menjelaskan keputusan teknis dan trade-off-nya.

**Prinsip akhir:** jangan menjadi orang yang mengetahui banyak fitur PostgreSQL tetapi tidak dapat menyelesaikan satu masalah database tanpa bantuan. Jadilah engineer yang memahami masalah, memilih pendekatan, mengimplementasikan, menguji kegagalannya, dan menjelaskan mengapa pendekatan tersebut bekerja.