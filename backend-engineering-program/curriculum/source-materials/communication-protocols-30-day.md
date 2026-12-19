# 30-Day Communication Protocol Engineering

**Fokus:** memahami protokol komunikasi antara UI sebagai API consumer dan API sebagai penyedia layanan.

Program ini tidak berfokus pada pembuatan frontend atau backend. Fokusnya adalah bagaimana keduanya bertukar informasi, mengikuti kontrak komunikasi, dan menangani kondisi normal maupun kegagalan.

## Target akhir

Setelah 30 hari, peserta diharapkan mampu:

1. Memahami perjalanan request dari perangkat pengguna menuju API.
2. Membaca dan membuat HTTP request serta response.
3. Memahami kontrak endpoint dan struktur pertukaran data.
4. Menganalisis komunikasi melalui Browser DevTools, Postman, dan `curl`.
5. Memahami dasar autentikasi, CORS, caching, timeout, retry, dan idempotency.
6. Melakukan investigasi awal ketika komunikasi UI–API gagal.

**Definisi kelulusan:** peserta mampu menjelaskan, mengamati, menguji, dan menganalisis komunikasi UI–API secara mandiri. Program ini membangun fondasi kuat, bukan menjanjikan keahlian seluruh protokol internet dalam 30 hari.

---

## Peta pembelajaran

| Tingkatan | Fokus | Pertanyaan utama |
|---|---|---|
| 1. Network Foundation | Internet dan transport | Bagaimana pesan bisa mencapai server? |
| 2. HTTP Protocol | Struktur dan aturan komunikasi | Bagaimana pesan dikirim dan diterima? |
| 3. API Contract | Bentuk pertukaran data | Bagaimana UI dan API menyepakati format data? |
| 4. Communication Reliability | Keamanan dan kegagalan komunikasi | Bagaimana komunikasi tetap benar ketika terjadi masalah? |

## Minggu 1: Network Communication Fundamentals

**Tujuan:** memahami perjalanan pesan sebelum sampai ke API.

| Hari | Materi | Target pemahaman |
|---|---|---|
| 01 | What is a Communication Protocol? | Mengapa perangkat membutuhkan aturan komunikasi |
| 02 | Client, Server, dan API | Memahami peran pengirim dan penerima |
| 03 | URL Anatomy | Scheme, domain, port, path, query parameters |
| 04 | DNS dan IP Address | Bagaimana domain ditemukan melalui alamat IP |
| 05 | TCP dan Port | Bagaimana koneksi antarperangkat dibangun |
| 06 | TLS dan HTTPS | Bagaimana komunikasi dilindungi melalui enkripsi |
| 07 | End-to-End Network Journey | Menelusuri perjalanan komunikasi dari UI menuju server |

### Praktik

- Menjalankan `nslookup`.
- Menggunakan `ping` untuk observasi konektivitas dasar.
- Menggunakan `curl` untuk mengirim request.
- Mengidentifikasi IP address dan port.
- Mengamati perbedaan HTTP dan HTTPS.
- Membaca informasi koneksi melalui Browser DevTools.
- Menggambar perjalanan komunikasi dari client ke server.

### Ujian mingguan

Jelaskan perjalanan sebuah request dari perangkat pengguna sampai mencapai server. Penjelasan harus menunjukkan hubungan sebab-akibat, bukan sekadar menyebut istilah.

---

## Minggu 2: HTTP Protocol Deep Dive

**Tujuan:** memahami struktur dan semantik komunikasi HTTP.

| Hari | Materi | Target pemahaman |
|---|---|---|
| 08 | HTTP Fundamentals | HTTP sebagai application-layer protocol |
| 09 | HTTP Request Structure | Request line, headers, body |
| 10 | HTTP Response Structure | Status line, headers, body |
| 11 | HTTP Methods | GET, POST, PUT, PATCH, DELETE, OPTIONS |
| 12 | HTTP Status Codes | 2xx, 3xx, 4xx, 5xx |
| 13 | HTTP Headers | Content-Type, Accept, Authorization, Cache-Control, Origin |
| 14 | HTTP Semantics | Safe methods, idempotency, content negotiation |

### Praktik

- Mengirim request menggunakan Postman.
- Membandingkan GET dan POST.
- Mengubah header dan mengamati respons.
- Membandingkan PUT dengan PATCH.
- Menguji method yang tidak didukung.
- Mengamati status code dan response headers.

### Ujian mingguan

Diberikan sejumlah kebutuhan endpoint. Tentukan method, header, request body, dan response yang sesuai dengan kebutuhan tersebut. Jelaskan alasan pemilihannya.

---

## Minggu 3: API Contract dan Data Exchange

**Tujuan:** memahami bagaimana UI dan API menyepakati bentuk komunikasi.

| Hari | Materi | Target pemahaman |
|---|---|---|
| 15 | What is an API Contract? | Endpoint, method, input, output, aturan komunikasi |
| 16 | Request Parameters | Path parameter dan query parameter |
| 17 | Request Body | JSON, form-urlencoded, multipart |
| 18 | JSON Serialization | Object, array, primitive, nested data |
| 19 | Data Types and Validation | String, number, boolean, null, format |
| 20 | Response Schema | Struktur response dan konsistensi kontrak |
| 21 | API Documentation | Memahami OpenAPI dan Swagger |

### Contoh API contract

```yaml
POST /api/v1/posts

Request:
  Content-Type: application/json

  {
    "content": "Road damage report"
  }

Response:
  Status: 201

  {
    "id": "uuid",
    "content": "Road damage report",
    "created_at": "2026-12-18T10:00:00Z"
  }
```

### Pertanyaan investigasi

- Bagaimana UI mengetahui endpoint yang harus dipanggil?
- Apa yang terjadi jika nama field berbeda?
- Apa perbedaan field yang tidak dikirim dengan field bernilai `null`?
- Mengapa `Content-Type` penting?
- Apa yang terjadi jika API mengembalikan struktur yang tidak sesuai kontrak?

### Praktik

- Membaca dokumentasi API.
- Membuat request berdasarkan kontrak.
- Menguji data valid dan tidak valid.
- Membandingkan response aktual dengan schema yang dijanjikan.
- Membaca dokumentasi Swagger/OpenAPI.

### Ujian mingguan

Baca dokumentasi API yang belum pernah digunakan, lalu buat kumpulan request yang sesuai dengan kontraknya.

---

## Minggu 4: Reliability, Security, dan Troubleshooting

**Tujuan:** memahami bagaimana komunikasi menghadapi kondisi nyata dan kegagalan.

| Hari | Materi | Target pemahaman |
|---|---|---|
| 22 | Authentication Protocol | Cookie, session, bearer token |
| 23 | Authorization | Perbedaan autentikasi dan otorisasi |
| 24 | CORS dan Origin | Same-Origin Policy dan preflight |
| 25 | HTTP Caching | Cache-Control, ETag, conditional request |
| 26 | Timeout, Retry, dan Idempotency | Menghadapi request gagal dan duplikasi |
| 27 | Rate Limiting dan Error Contract | HTTP 429, Retry-After, format error |
| 28 | File Transfer dan Streaming | Multipart upload, binary download, pengenalan SSE dan WebSocket |
| 29 | Network Troubleshooting | Menginvestigasi masalah komunikasi dari DevTools dan Postman |
| 30 | Final Communication Audit | Menelusuri dan mendiagnosis alur komunikasi secara mandiri |

### Praktik

- Mengirim request tanpa token.
- Mengirim token kedaluwarsa.
- Mengirim token yang tidak valid.
- Menguji CORS melalui browser.
- Membandingkan CORS browser dengan Postman dan `curl`.
- Mengirim request berulang.
- Menguji timeout.
- Menguji response 429.
- Memeriksa kegagalan komunikasi melalui Network tab.

### Ujian mingguan

Diberikan skenario komunikasi yang bermasalah. Temukan lapisan penyebabnya, kumpulkan bukti, dan jelaskan solusi yang sesuai.

---

## Metode praktik

Gunakan tiga alat utama:

| Alat | Peran |
|---|---|
| Browser DevTools | Mengamati komunikasi aktual UI ke API |
| Postman | Mengirim dan memanipulasi HTTP request secara independen |
| `curl` | Menguji komunikasi melalui terminal |

Setiap materi melewati empat tahap:

1. **Understand:** pahami konsep dan istilah.
2. **Observe:** amati komunikasi yang benar-benar terjadi.
3. **Experiment:** ubah parameter atau kondisi dan amati dampaknya.
4. **Explain:** jelaskan hasil eksperimen dengan kata-kata sendiri.

Contoh pada materi HTTP Headers:

1. Understand: pahami fungsi `Content-Type`.
2. Observe: lihat header melalui DevTools.
3. Experiment: hapus atau ubah header melalui Postman.
4. Explain: jelaskan mengapa perilaku API berubah.

Materi belum dianggap selesai hanya karena sudah dibaca.

---

## Batas materi dan materi lanjutan

| Teknologi | Keputusan |
|---|---|
| REST API | Wajib |
| HTTP/HTTPS | Wajib |
| DNS, TCP, TLS | Wajib pada tingkat fondasi |
| WebSocket | Pengenalan |
| Server-Sent Events | Pengenalan |
| GraphQL | Tahap lanjutan |
| gRPC | Tahap lanjutan |
| MQTT | Tahap lanjutan |
| WebRTC | Tahap lanjutan |
| HTTP/3 dan QUIC | Tahap lanjutan |

Fokus program adalah komunikasi UI–API berbasis HTTP. Tidak perlu mempelajari seluruh protokol internet untuk memahami kebutuhan tersebut.

---

## Kompetensi akhir

| Kompetensi | Bukti kemampuan |
|---|---|
| Network literacy | Menjelaskan perjalanan request melalui jaringan |
| HTTP literacy | Membaca dan membuat HTTP request/response |
| API literacy | Memahami kontrak endpoint |
| Data exchange | Memahami serialisasi dan struktur JSON |
| Security literacy | Memahami autentikasi, token, dan CORS |
| Troubleshooting | Menemukan penyebab komunikasi gagal |
| Independent investigation | Menginvestigasi API yang belum pernah digunakan |

Target evaluasi internal adalah **80/100**, dengan syarat tidak ada kompetensi inti yang mendapatkan nilai nol. Nilai ini adalah standar latihan, bukan sertifikasi industri.

## Final examination: Communication Audit

Pada hari ke-30, peserta menerima contoh komunikasi UI–API yang belum pernah diperiksa sebelumnya.

Peserta harus mampu:

1. Menjelaskan bagaimana UI dan API berkomunikasi.
2. Menemukan request melalui DevTools.
3. Mengirim request langsung menggunakan Postman.
4. Menemukan endpoint dan memahami response contract.
5. Menemukan penyebab request gagal.
6. Menjelaskan bukti yang mendukung diagnosis.

### Contoh transaksi untuk dianalisis

```text
UI
 |
 | POST /api/v1/posts
 | Authorization: Bearer ...
 | Content-Type: application/json
 |
 v
API
 |
 | HTTP 201 Created
 | Content-Type: application/json
 |
 v
UI
```

Pertanyaan audit:

1. Mengapa UI menggunakan POST?
2. Bagaimana domain dan endpoint ditemukan?
3. Apa fungsi Authorization?
4. Mengapa Content-Type diperlukan?
5. Bagaimana JSON dikirim?
6. Apa arti status 201?
7. Bagaimana UI mengetahui bahwa operasi berhasil?
8. Apa yang terjadi jika koneksi putus setelah request dikirim?
9. Apakah operasi mungkin sudah berhasil meskipun UI tidak menerima response?

Pertanyaan kesembilan memperkenalkan persoalan timeout, retry, dan idempotency yang penting dalam sistem nyata.

---

## Referensi utama

Gunakan dokumentasi primer untuk memperdalam materi:

1. [MDN: Overview of HTTP](https://developer.mozilla.org/en-US/docs/Web/HTTP/Overview)
2. [MDN: HTTP Messages](https://developer.mozilla.org/en-US/docs/Web/HTTP/Messages)
3. [MDN: HTTP Methods](https://developer.mozilla.org/en-US/docs/Web/HTTP/Methods)
4. [MDN: HTTP Response Status Codes](https://developer.mozilla.org/en-US/docs/Web/HTTP/Status)
5. [MDN: HTTP Headers](https://developer.mozilla.org/en-US/docs/Web/HTTP/Headers)
6. [MDN: CORS](https://developer.mozilla.org/en-US/docs/Web/HTTP/CORS)
7. [MDN: DNS](https://developer.mozilla.org/en-US/docs/Glossary/DNS)
8. [Cloudflare: What is TLS?](https://www.cloudflare.com/learning/ssl/what-is-tls/)
9. [OpenAPI Specification](https://spec.openapis.org/oas/latest.html)
10. [Postman Learning Center](https://learning.postman.com/)

---

## Prinsip pembelajaran

Jangan belajar teknologi hanya untuk mengetahui cara menggunakannya. Pelajari:

- Mengapa teknologi itu ada.
- Masalah apa yang diselesaikannya.
- Bagaimana cara kerjanya.
- Bagaimana mengetahui ketika teknologi itu gagal.

Target akhir bukan menghafal seluruh status code atau header. Targetnya adalah memahami pesan yang dipertukarkan, aturan yang mengaturnya, dan cara menyelidiki ketika komunikasi tidak berjalan sesuai harapan.

Peserta diharapkan tidak lagi memandang UI dan API sebagai dua kotak hitam yang terhubung secara ajaib. Peserta harus memahami pesan yang dipertukarkan, kontraknya, serta cara menginvestigasi kegagalan komunikasi.