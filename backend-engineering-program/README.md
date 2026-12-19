# 30-Day Backend Engineering Program

Program pembelajaran terintegrasi untuk membangun fondasi backend engineering melalui lima jalur: **Go, Data Structures & Algorithms (DSA), PostgreSQL, Middleware Engineering, dan Communication Protocols**.

Folder ini adalah ruang belajar dan dokumentasi. Aplikasi praktik yang sudah ada tetap berada di folder proyek masing-masing. Eksperimen untuk Name Card Generator ditempatkan di 01-NameCardGenerator/experiments, bukan di dalam folder kurikulum.

## Tujuan

Pada akhir program, targetnya adalah mampu:

1. Menulis dan memahami program Go yang terstruktur, dapat diuji, dan dapat di-debug.
2. Memilih struktur data dan algoritma berdasarkan kebutuhan serta kompleksitasnya.
3. Merancang database relasional, menulis SQL, menjaga integritas data, dan menghubungkannya dengan Go.
4. Memahami lifecycle HTTP handler dan membangun middleware yang bertanggung jawab dengan benar.
5. Membaca, menguji, dan mendiagnosis komunikasi client-server serta kontrak API.
6. Menjelaskan alasan, batasan, trade-off, dan bukti di balik keputusan teknis.

Program ini membangun fondasi yang dapat dipraktikkan. Program 30 hari bukan jaminan menjadi ahli profesional dalam semua bidang.

## Cara membaca struktur

    backend-engineering-program/
    ├── README.md
    ├── curriculum/
    │   ├── source-materials/
    │   └── integrated-roadmap.md
    ├── daily-logs/
    ├── batches/
    │   └── batch-XX/
    ├── projects/
    └── docs/
        ├── decisions/
        └── reports/

Eksperimen kode yang berkaitan langsung dengan aplikasi Name Card Generator tetap berada di:

    01-NameCardGenerator/experiments/

Tidak dibuat folder notes terpisah. Pengetahuan yang sudah dipahami dicatat pada daily log, batch evaluation, atau dokumentasi eksperimen yang relevan. Hindari membuat catatan duplikat.

## Lima learning tracks

| Bidang | Fokus | Pertanyaan utama |
|---|---|---|
| Go | Bahasa, tipe data, control flow, struktur program, error handling, testing | Bagaimana program dibangun dan dijalankan? |
| DSA | Problem solving, struktur data, algoritma, kompleksitas | Bagaimana data diproses secara benar dan efisien? |
| PostgreSQL | Model relasional, SQL, constraints, transaction, indexing, integration | Bagaimana data disimpan dan dijaga konsistensinya? |
| Middleware | Request lifecycle, wrapper, composition, security, testing | Bagaimana concern lintas-request ditangani tanpa mencampur business logic? |
| Communication Protocols | Network foundation, TCP/TLS, HTTP, API contract, reliability | Bagaimana client dan server bertukar pesan dan menangani kegagalan? |

Kelima bidang memiliki urutan belajar masing-masing. Integrated roadmap menghubungkan materi yang saling mendukung, bukan memaksa semua bidang mempelajari konsep yang identik pada setiap hari.

## Urutan mulai belajar

1. Baca curriculum/integrated-roadmap.md.
2. Baca objectives.md dan checklist.md di batches/batch-01.
3. Kerjakan satu target pada satu waktu.
4. Simpan bukti aktual pada daily-logs/2026-12-19-day-01.md.
5. Untuk praktik yang menyentuh Name Card Generator, ikuti batasan di 01-NameCardGenerator/experiments/README.md.
6. Setelah sesi selesai, isi batches/batch-01/evaluation.md berdasarkan bukti, bukan asumsi.

## Prinsip belajar

### Bukti kompetensi

Kemampuan dinilai melalui tiga aspek:

- **Describe:** dapat menjelaskan konsep dengan kata-kata sendiri.
- **Implement:** dapat menerapkan konsep dalam kode, query, test, atau eksperimen.
- **Reason:** dapat menjelaskan alasan, trade-off, batasan, dan konsekuensi pilihan.

Membaca materi hanya menunjukkan exposure. Materi belum dianggap dikuasai sebelum ada bukti yang dapat diperiksa.

### Tahapan belajar

Untuk setiap konsep atau implementasi, gunakan alur yang proporsional:

1. Understand: apa konsepnya dan masalah apa yang diselesaikan?
2. Observe: lihat contoh atau sistem yang sudah ada.
3. Trace: ikuti alur dan perubahan data.
4. Implement: coba sendiri setelah requirement jelas.
5. Experiment: ubah input dan uji kondisi normal maupun gagal.
6. Explain: jelaskan kembali tanpa menyalin jawaban.

### Penggunaan AI

AI berperan sebagai pengajar, evaluator, examiner, dan code reviewer. AI tidak boleh menggantikan proses berpikir.

- Coba sendiri sebelum meminta implementasi.
- Saat buntu, minta petunjuk bertahap.
- Minta alasan dan mekanisme, bukan hanya potongan kode.
- Prediksi hasil sebelum menjalankan eksperimen.
- Ulangi implementasi setelah review tanpa menyalin jawaban.
- Catat bagian yang dibantu AI agar tingkat kemandirian tidak salah dinilai.

### Scope protection

- **Warning 1, Scope Drift:** pekerjaan mulai keluar dari objective atau acceptance criteria. Catat sebagai ide lanjutan dan kembali ke scope.
- **Warning 2, Diminishing Returns / Regression Risk:** polish berulang hanya memberi manfaat kecil atau meningkatkan kompleksitas. Bekukan bagian yang sudah memenuhi kriteria kecuali ada defect nyata.
- **Warning 3, Stabilization Lock:** hentikan penambahan fitur dan desain pada scope tersebut. Fokus hanya pada diagnosis, perbaikan, regression test, dan dokumentasi stabilisasi.

Peringatan tidak boleh digunakan untuk mengabaikan bug, masalah keamanan, aksesibilitas, atau acceptance criteria yang belum terpenuhi. Warning di-reset ketika scope diterima dan stabil atau ketika scope baru yang benar-benar berbeda dimulai.

## Pola sesi

- **Active Study:** materi baru, implementasi, eksperimen, testing, dan review.
- **RESDAY:** retrieval practice saja. Tidak ada materi baru atau implementasi project baru.
- **Weekly Integration:** menghubungkan materi yang sudah dipelajari ketika prasyaratnya cukup.
- **Final Integration:** evaluasi gabungan atas kompetensi yang relevan.

Hari pada roadmap adalah urutan belajar, bukan deadline kalender. Jika bukti pemahaman belum cukup, ulangi bagian yang bermasalah. Jangan mengejar tanggal dengan mengorbankan pemahaman.

## Status kompetensi

| Status | Arti |
|---|---|
| Not assessed | Belum diperiksa |
| Exposed | Pernah melihat atau mendapat penjelasan |
| Guided | Dapat mengerjakan dengan petunjuk atau bantuan |
| Independent | Dapat mengerjakan sendiri pada konteks yang sesuai |
| Explainable / Reasoned | Dapat menjelaskan mekanisme, batasan, trade-off, dan alasan keputusan |

## Dokumen utama

- [Integrated roadmap](curriculum/integrated-roadmap.md)
- [Lima kurikulum sumber](curriculum/source-materials/README.md)
- [Batch 01 objectives](batches/batch-01/objectives.md)
- [Batch 01 checklist](batches/batch-01/checklist.md)
- [Batch 01 evaluation](batches/batch-01/evaluation.md)
- [Day 01 log](daily-logs/2026-12-19-day-01.md)
- [Project index](projects/README.md)
- [Decision records](docs/decisions/)
- [Reports](docs/reports/)

**Prinsip utama:** Learn deliberately. Build incrementally. Verify with evidence. Explain your decisions.