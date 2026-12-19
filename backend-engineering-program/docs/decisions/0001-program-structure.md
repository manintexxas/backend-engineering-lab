# ADR 0001 · Struktur Program Pembelajaran

- **Status:** Accepted
- **Tanggal:** 2026-12-19
- **Konteks:** repository sudah memiliki aplikasi 01-NameCardGenerator dan UDS. Program belajar lima bidang perlu ditambahkan tanpa mencampur dokumentasi pembelajaran dengan source aplikasi.

## Keputusan

1. Semua kurikulum, roadmap, daily log, batch objectives, checklist, evaluation, project index, dan laporan program disimpan di backend-engineering-program.
2. Lima source curricula disalin sebagai referensi yang dipertahankan. Perubahan urutan integrasi ditulis pada integrated-roadmap, bukan dengan mengedit dokumen sumber.
3. Folder notes terpisah tidak dibuat. Catatan konsep yang relevan dimasukkan ke daily log, evaluation, atau dokumentasi eksperimen.
4. Folder experiments tidak dibuat pada root program. Eksperimen untuk Name Card Generator ditempatkan di 01-NameCardGenerator/experiments.
5. Day 01 menggunakan aplikasi Name Card Generator sebagai codebase nyata untuk trace baca-saja.
6. Root README repository yang sudah ada tidak ditimpa. Folder program memiliki README tersendiri.

## Alasan

- Menjaga batas antara source aplikasi dan artefak pembelajaran.
- Menghindari duplikasi catatan dan eksperimen.
- Memudahkan peninjauan progres berdasarkan bukti.
- Mempertahankan materi sumber agar dapat dibandingkan dengan roadmap integrasi.

## Konsekuensi

- Setiap eksperimen yang berkaitan langsung dengan Name Card Generator disimpan di dalam folder aplikasi.
- Eksperimen lintas-program yang tidak terkait aplikasi dapat ditambahkan pada struktur proyek hanya jika ada kebutuhan nyata.
- Status penyelesaian tidak boleh diasumsikan dari keberadaan file dokumentasi.