# Day 01 Experiment · Trace Name Card Data Flow

- **Program:** Backend Engineering Program
- **Batch:** 01 · Foundations & System Vocabulary
- **Mode:** Read-only source tracing
- **Status:** Planned / not executed

## Tujuan

Menggunakan aplikasi yang sudah ada untuk memahami bagaimana satu data melewati lapisan client/server, protocol, router, handler, service, repository, dan PostgreSQL.

Eksperimen ini tidak meminta penambahan fitur, perubahan database, atau refactor aplikasi.

## Jalur source yang akan ditelusuri

1. Router: internal/handler/http/router.go
   - Temukan route POST /name-cards.
2. Handler: internal/handler/http/nameCardHandler.go
   - Temukan NameCardHandler.Create.
   - Periksa nameCardRequest dan fungsi toNameCard.
   - Identifikasi bagaimana JSON request dibaca dan response dibentuk.
3. Service: internal/service/newCardService.go
   - Temukan NameCardService.Create.
   - Identifikasi validasi dan pemanggilan repository.
4. Model/domain: internal/service/nameCard.go
   - Identifikasi fields yang merepresentasikan NameCard.
   - Temukan validasi domain yang relevan.
5. Repository: internal/repository/postgres/name_card.go
   - Temukan Repository.Create.
   - Periksa INSERT dan parameter query.
6. Server wiring: cmd/api/main.go
   - Telusuri konstruksi repository, service, handler, router, dan server.
   - Periksa apakah DevelopmentCORS membungkus router pada APP_ENV development.
7. Middleware example: internal/handler/http/cors.go
   - Identifikasi pekerjaan yang dilakukan sebelum request diteruskan.
   - Identifikasi kondisi preflight OPTIONS dan short-circuit response.

## Diagram yang harus diisi setelah tracing

    Browser / UI
        |
        | HTTP request
        v
    DevelopmentCORS (hanya saat APP_ENV development)
        |
        | next.ServeHTTP untuk request yang diteruskan
        v
    ServeMux Router
        |
        | POST /name-cards
        v
    NameCardHandler.Create
        |
        v
    NameCardService.Create
        |
        v
    PostgreSQL Repository.Create
        |
        v
    name_cards table

    Catatan: OPTIONS preflight yang diizinkan dapat dijawab langsung
    oleh DevelopmentCORS dan tidak diteruskan ke router/handler.

Periksa urutan aktual dari wiring di cmd/api/main.go sebelum mengisi diagram. Jangan mengandalkan diagram ini sebagai bukti tanpa membuka file.

## Pertanyaan eksperimen

### Communication Protocols

- Siapa client dan siapa server?
- Endpoint apa yang dipanggil?
- Data apa yang dibawa request?
- Di mana response status dan body ditentukan?
- Apa yang bisa diamati oleh client?

### Go

- Tipe apa yang digunakan untuk merepresentasikan request?
- Bagaimana handler menerima *http.Request dan mengirim http.ResponseWriter?
- Apa peran context pada pemanggilan service?
- Bagaimana error diterjemahkan menjadi HTTP response?

### DSA

- Data apa yang menjadi input?
- Transformasi apa yang terjadi sebelum data disimpan?
- Struktur data apa yang tampak digunakan pada tahap ini?
- Jangan mengklaim ada kebutuhan algoritma khusus bila hanya ada pemetaan dan validasi sederhana.

### PostgreSQL

- Apa nama tabel yang dituju?
- Kolom apa yang diisi?
- Bagaimana parameter query diberikan?
- Mengapa query parameterized penting?

### Middleware

- Apa concern yang ditangani DevelopmentCORS?
- Apa yang terjadi saat OPTIONS preflight?
- Kapan request diteruskan ke next handler?
- Apakah CORS sama dengan autentikasi? Jelaskan perbedaannya.

## Tabel hasil pengamatan

| Lapisan | File / fungsi | Tanggung jawab yang ditemukan | Bukti aktual |
|---|---|---|---|
| Router | | | |
| Middleware / wrapper | | | |
| Handler | | | |
| Service | | | |
| Domain model | | | |
| Repository | | | |
| PostgreSQL | | | |

## Hasil eksperimen

- **Expected flow:**
- **Actual flow:**
- **Perbedaan yang ditemukan:**
- **Hal yang dapat dijelaskan mandiri:**
- **Hal yang masih perlu dipelajari:**

## Batas keselamatan

- Jangan mengubah atau menghapus data.
- Jangan menjalankan migration.
- Jangan melakukan request POST ke database aplikasi hanya untuk eksperimen tanpa membuat data uji yang disetujui secara eksplisit.
- Jangan menyalin secrets atau environment values ke dokumentasi.
- Source tracing saja sudah cukup sebagai hasil awal Day 01.