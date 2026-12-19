# Batch 01 · Foundations & System Vocabulary

- **Rentang roadmap:** Day 01–07
- **Status:** Not started
- **Tema:** mengenali cara program, algoritma, database, middleware, dan protokol komunikasi bekerja pada tingkat fundamental.

## Tujuan batch

Pada akhir Batch 01, peserta diharapkan dapat menjelaskan alur dasar sebuah aplikasi backend tanpa menganggap komponen di dalamnya sebagai kotak hitam.

### Go

- Memahami fungsi Go dan peran toolchain.
- Menjalankan program Go pertama.
- Memahami struktur minimal package dan main function.
- Memahami variable dan constant dasar sesuai urutan integrasi.
- Menjelaskan input, proses, dan output sederhana.

### Data Structures & Algorithms

- Membedakan data type, data structure, dan abstract data type.
- Menjelaskan apa itu algoritma.
- Mengubah masalah sederhana menjadi langkah yang terurut.
- Menjelaskan correctness dan edge case.
- Memahami intuisi time dan space complexity pada level pengenalan.

### PostgreSQL

- Membedakan data, informasi, database, dan DBMS.
- Menjelaskan server PostgreSQL, database, connection, dan client.
- Menghubungkan ke database lab yang terisolasi.
- Mengenali schema, table, row, dan column.
- Menjalankan query pemeriksaan dasar tanpa mengubah database proyek.

### Middleware Engineering

- Menjelaskan masalah cross-cutting concerns.
- Membedakan router, handler, service, dan middleware.
- Memahami handler sebagai titik pemrosesan request.
- Memahami middleware sebagai wrapper yang dapat meneruskan atau menghentikan request.
- Mengamati urutan eksekusi secara konseptual.

### Communication Protocols

- Menjelaskan mengapa perangkat membutuhkan protokol.
- Membedakan client, server, dan API.
- Mengenali bagian dasar URL.
- Memahami secara konseptual DNS, IP, TCP, port, TLS, dan HTTPS.
- Menggambar perjalanan request dari client menuju server.

## Hasil akhir Batch 01

Satu penjelasan end-to-end menggunakan Name Card Generator sebagai contoh:

1. UI bertindak sebagai consumer dan mengirim permintaan.
2. Protokol menentukan aturan pertukaran pesan.
3. Router memilih handler.
4. Middleware dapat memproses concern lintas-request sebelum/atau sesudah handler.
5. Handler membaca request dan memetakan input.
6. Service menjalankan aturan aplikasi.
7. Repository berinteraksi dengan database.
8. Database menyimpan dan mengembalikan data.
9. Server membentuk response untuk consumer.

Penjelasan harus mengikuti codebase yang benar-benar ada. Jangan mengklaim suatu komponen atau middleware ada apabila belum diverifikasi.

## Batas scope

**Termasuk:**
- Pengenalan konsep dan istilah.
- Program Go minimal.
- Pseudocode dan tracing sederhana.
- PostgreSQL connection check pada database lab.
- Diagram client-server dan request-response.
- Trace baca-saja pada Name Card Generator.
- Identifikasi concern middleware.

**Belum termasuk:**
- REST API baru atau fitur aplikasi baru.
- Middleware production-ready.
- Authentication, authorization, rate limiting, atau distributed systems.
- Database schema baru pada database proyek.
- Query optimization, transaction isolation, atau indexing mendalam.
- Struktur data kompleks dan algoritma lanjutan.
- Refactor besar atau polish yang tidak berkaitan dengan acceptance criteria batch.

## Kriteria kelulusan

Batch dapat dievaluasi selesai ketika seluruh kompetensi inti memiliki bukti minimal Guided, dan peserta mampu menjelaskan diagram alur tanpa menyalin. Kompetensi yang belum terbukti harus ditandai Needs remediation, bukan diberi status selesai secara administratif.