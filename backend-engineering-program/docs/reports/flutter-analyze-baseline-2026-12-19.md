# Flutter Analyze · NameCardGenerator Baseline

- **Tanggal laporan:** 2026-12-19
- **Target:** 01-NameCardGenerator/utopia_web
- **Perintah yang dijalankan:** flutter analyze
- **Hasil yang dilaporkan:** 19 issues
  - 18 info
  - 1 warning

## Temuan yang terkait unused code

1. name_card_form_controls.dart: import dart:typed_data dinilai unnecessary karena elemen yang digunakan juga tersedia melalui package:flutter/services.dart.
2. name_card_form_controls.dart: local variable theme pada NameCardChoiceGroup tidak digunakan.

## Perbaikan source

- Import dart:typed_data dihapus.
- Local variable theme yang tidak digunakan dihapus.
- Tidak ada perubahan perilaku widget yang dimaksudkan.

## Temuan lain yang belum disentuh

Analyzer juga melaporkan style suggestions seperti constructor argument ordering, interpolation, unnecessary underscores, null-aware collection elements, dan unnecessary import dart:ui. Selain itu, dart:html dilaporkan deprecated dan web-only.

Temuan lain tersebut tidak termasuk unused content yang diminta pada perubahan ini. Migrasi dart:html ke package:web dan dart:js_interop memerlukan perubahan API dan verifikasi khusus, sehingga tidak dilakukan sebagai bagian dari cleanup sempit ini.

## Status verifikasi

Perubahan source sudah dikirim ke main. Flutter analyze perlu dijalankan ulang pada mesin pengembang setelah git pull untuk memastikan hasil aktual.

Jangan menganggap jumlah issue sudah turun sebelum output analyzer terbaru diperiksa.

## Batas klaim

Laporan ini hanya merekam output yang diberikan dan dua cleanup source. Ini bukan bukti bahwa aplikasi telah menjalani browser test atau full regression test.