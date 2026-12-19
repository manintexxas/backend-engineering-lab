# 30-Day Middleware Engineering Mastery

**From zero to independent middleware understanding and implementation**

## Tujuan program

Program ini dirancang untuk pembelajar Level 1 yang ingin memahami middleware secara mendalam, khususnya dalam backend engineering menggunakan Go.

Lingkungan praktik utama adalah Go `net/http`. Framework seperti Gin, Echo, dan Chi baru dibandingkan setelah mekanisme dasarnya dipahami.

**Target akhir:** mampu menjelaskan mekanisme middleware, membuat middleware sendiri, memahami urutan eksekusi, menggabungkan beberapa middleware, menguji kondisi normal dan gagal, serta menemukan kesalahan implementasi.

Istilah **"top 1%"** dalam dokumen ini adalah sasaran aspiratif untuk mencapai pemahaman yang jauh lebih kuat daripada pemula biasa, bukan klaim persentil statistik atau jaminan keahlian profesional dalam 30 hari.

---

## 1. Apa yang harus dikuasai?

Middleware adalah komponen yang membungkus proses penanganan HTTP request dan response untuk menjalankan pemeriksaan atau tindakan tambahan sebelum dan/atau sesudah handler utama.

Contoh tugas middleware:

- Logging.
- Request ID.
- Authentication.
- Authorization pada level tertentu.
- Rate limiting.
- CORS.
- Recovery.
- Request timeout.
- Validasi karakteristik request.

Middleware bukan tempat untuk menaruh seluruh business logic aplikasi.

### Peta kompetensi

| Kompetensi | Target |
|---|---|
| Conceptual understanding | Memahami alasan middleware dibutuhkan |
| Execution flow | Memahami bagaimana middleware membungkus handler |
| Implementation | Bisa membuat middleware dari nol |
| Composition | Bisa menggabungkan beberapa middleware |
| HTTP lifecycle | Memahami request dan response |
| Security | Memahami batas tanggung jawab middleware |
| Testing | Bisa menguji perilaku normal dan gagal |
| Debugging | Bisa menemukan kesalahan urutan dan implementasi |

## 2. Laboratorium selama 30 hari

Gunakan satu proyek kecil bernama `middleware-lab`. Jangan membuat banyak proyek terpisah. Kembangkan proyek yang sama sepanjang program.

Endpoint latihan:

| Endpoint | Kebutuhan |
|---|---|
| `GET /health` | Pemeriksaan sederhana |
| `GET /profile` | Membaca profil |
| `POST /posts` | Membuat post |
| `GET /admin` | Endpoint terbatas |
| `GET /protected` | Endpoint membutuhkan autentikasi |

Gunakan data dummy atau penyimpanan di memory. Database belum diperlukan karena fokus awal adalah memahami middleware dan HTTP request lifecycle.

Alur dasar:

```text
HTTP REQUEST
     |
     v
   ROUTER
     |
     v
 MIDDLEWARE
     |
     v
  HANDLER
     |
     v
HTTP RESPONSE
```

Contoh chain:

```text
HTTP REQUEST
     |
     v
  RECOVERY
     |
     v
 REQUEST ID
     |
     v
  LOGGING
     |
     v
AUTHENTICATION
     |
     v
  HANDLER
     |
     v
HTTP RESPONSE
```

Urutan di atas hanya contoh. Salah satu sasaran pembelajaran adalah memahami mengapa urutan middleware dapat mengubah perilaku aplikasi.

---

# 3. Kurikulum 30 hari

## Fase I: Middleware Fundamentals

### Hari 1: What is Middleware?

**Materi:**
- Pengertian middleware.
- Masalah yang diselesaikan middleware.
- Cross-cutting concerns.
- Middleware dalam arsitektur backend.

**Praktik:**
- Identifikasi masalah yang membutuhkan middleware.
- Bandingkan handler biasa dengan handler yang dibungkus middleware.

**Target:** mampu menjelaskan mengapa middleware dibutuhkan.

### Hari 2: HTTP Request Lifecycle

**Materi:**
- Request lifecycle.
- Response lifecycle.
- Request processing.
- Handler execution.

**Praktik:**
- Telusuri perjalanan satu HTTP request.
- Identifikasi titik sebelum dan sesudah handler dijalankan.

**Target:** memahami kapan middleware dieksekusi.

### Hari 3: Handler, Router, Service, dan Middleware

**Materi:**
- Tanggung jawab router.
- Tanggung jawab handler.
- Tanggung jawab service.
- Tanggung jawab middleware.
- Perbedaan middleware dengan business logic.

**Praktik:**
- Diberikan beberapa kebutuhan aplikasi, tentukan komponen yang bertanggung jawab.

**Target:** tidak mencampur tanggung jawab antarkomponen.

### Hari 4: Go HTTP Handler

**Materi:**
- `http.Handler`.
- `http.HandlerFunc`.
- `ServeHTTP`.
- `http.ResponseWriter` dan `*http.Request`.

**Praktik:**
- Membuat handler sederhana.
- Menerima request.
- Menghasilkan response.

**Target:** memahami antarmuka yang digunakan middleware untuk membungkus handler.

### Hari 5: Middleware Function Signature

**Materi:**
- Function sebagai parameter.
- Function composition.
- Higher-order functions.
- Middleware type.

Contoh:

```go
type Middleware func(http.Handler) http.Handler
```

**Praktik:**
- Memecah signature tersebut.
- Memahami input dan output.
- Menjelaskan mengapa handler dibungkus handler lain.

**Target:** mampu menjelaskan signature middleware tanpa sekadar menghafalnya.

### Hari 6: First Middleware Implementation

**Materi:**
- Wrapper function.
- `next.ServeHTTP`.
- Request forwarding.

**Praktik:**
- Membuat middleware sederhana.
- Meneruskan request menuju handler berikutnya.
- Membuktikan request tetap memperoleh response.

**Target:** membuat middleware pass-through.

### Hari 7: Weekly Assessment I

**Tantangan:**
- Buat middleware dari nol.
- Catat urutan eksekusinya.
- Jelaskan apa yang terjadi jika `next.ServeHTTP` tidak dipanggil.

**Kriteria kelulusan:**
- Memahami middleware signature.
- Memahami wrapper.
- Memahami peran `next`.
- Mampu menjelaskan aliran request.

## Fase II: Execution Flow dan Middleware Composition

### Hari 8: Before dan After Execution

**Materi:**
- Pre-processing.
- Post-processing.
- Execution lifecycle.

**Praktik:**
- Menambahkan log sebelum handler.
- Menambahkan log sesudah handler.
- Mengamati urutan eksekusi.

### Hari 9: Short-circuiting

**Materi:**
- Request termination.
- Middleware rejection.
- Early response.

**Praktik:**
- Membuat middleware yang menolak request.
- Memastikan handler tidak dieksekusi.

### Hari 10: HTTP Headers dan Middleware

**Materi:**
- Request headers.
- Response headers.
- Header modification.
- `Header().Set()`.

**Praktik:**
- Menambahkan request ID ke response.
- Menambahkan security header sederhana.
- Membandingkan request sebelum dan sesudah middleware.

### Hari 11: Status Code dan Response Handling

**Materi:**
- `WriteHeader`.
- `Write`.
- ResponseWriter lifecycle.
- Response commitment.

**Praktik:**
- Membuat middleware yang memengaruhi response.
- Mengamati kapan status dan header harus ditetapkan.

### Hari 12: Middleware Chain

**Materi:**
- Multiple middleware.
- Nesting.
- Composition.
- Execution order.

Contoh:

```go
func Chain(
    h http.Handler,
    middlewares ...Middleware,
) http.Handler {
    for i := len(middlewares) - 1; i >= 0; i-- {
        h = middlewares[i](h)
    }

    return h
}
```

**Praktik:**
- Membuat tiga middleware.
- Menggabungkan ketiganya.
- Mencatat urutan request dan response.

### Hari 13: Middleware Ordering

**Materi:**
- Outer dan inner middleware.
- Dependency antarmiddleware.
- Ordering bugs.

**Praktik:**
- Menukar urutan dua middleware.
- Mengamati perubahan hasil.
- Menjelaskan mengapa urutan penting.

### Hari 14: Weekly Assessment II

**Tantangan:** buat chain yang terdiri dari:
- Request ID.
- Logging.
- Middleware penolakan request.
- Handler.

Buktikan urutan eksekusinya melalui log.

## Fase III: Implementasi Middleware yang Umum

### Hari 15: Request ID Middleware

**Materi:**
- Request correlation.
- Context propagation.
- Context key.
- Identitas request.

**Praktik:**
- Membuat ID untuk setiap request.
- Menyimpan ID di request context.
- Menggunakan ID tersebut dalam logging.

### Hari 16: Logging Middleware

**Materi:**
- Structured logging.
- Request metadata.
- Duration measurement.
- Response status logging.

**Praktik:**
- Mencatat method, path, status, dan duration.
- Membuat log untuk request sukses dan gagal.

### Hari 17: Recovery Middleware

**Materi:**
- Panic dan recover.
- HTTP request panic handling.
- Error isolation.

**Praktik:**
- Membuat handler yang sengaja panic.
- Menggunakan recovery middleware.
- Memastikan request berikutnya tetap dapat dilayani.

### Hari 18: Timeout Middleware

**Materi:**
- Context cancellation.
- Request deadline.
- Timeout handling.
- Cooperative cancellation.

**Praktik:**
- Membuat handler yang membutuhkan waktu.
- Mengatur timeout.
- Menguji context cancellation.

### Hari 19: Authentication Middleware

**Materi:**
- Authentication.
- Konsep token verification.
- Bearer token.
- Credential validation.

**Praktik:**
- Membuat middleware untuk memeriksa token dummy.
- Menguji request tanpa token.
- Menguji token salah.
- Menguji token valid.

### Hari 20: Authorization

**Materi:**
- Authentication vs authorization.
- Konsep role-based access.
- Permission checking.
- Batas resource-level authorization.

**Praktik:**
- Membatasi endpoint admin.
- Menguji akses pengguna biasa.
- Memahami kapan pemeriksaan kepemilikan resource harus tetap dilakukan dalam business logic.

### Hari 21: Weekly Assessment III

Buat sistem middleware sederhana yang terdiri dari:
- Request ID.
- Logging.
- Recovery.
- Authentication.
- Authorization.

Uji kondisi valid, tidak valid, dan gagal.

## Fase IV: Security, Reliability, dan Testing

### Hari 22: CORS Middleware

**Materi:**
- Origin.
- Same-Origin Policy.
- Preflight.
- OPTIONS.
- `Access-Control-Allow-Origin`.
- `Access-Control-Allow-Headers`.

**Praktik:**
- Mengizinkan origin tertentu.
- Menolak origin yang tidak diizinkan.
- Menguji preflight request.

### Hari 23: Rate Limiting Middleware

**Materi:**
- Rate limit.
- Request quota.
- IP-based limiting.
- Konsep token bucket.

**Praktik:**
- Membuat rate limiter sederhana.
- Menguji batas request.
- Mengamati response 429.

**Catatan:** implementasi awal menggunakan memory dan mutex hanya untuk laboratorium. Implementasi tersebut belum cukup untuk rate limiting terdistribusi pada produksi.

### Hari 24: Request Validation dan Body Limits

**Materi:**
- Request size.
- Content-Type.
- Method restriction.
- `http.MaxBytesReader`.

**Praktik:**
- Membatasi ukuran body.
- Menolak Content-Type yang tidak sesuai.
- Menangani request yang tidak memenuhi ketentuan.

### Hari 25: Middleware Unit Testing

**Materi:**
- `httptest`.
- Mock handler.
- Request construction.
- Response verification.

**Praktik:**
- Menguji middleware tanpa server sungguhan.
- Memeriksa status code.
- Memeriksa headers.
- Memastikan handler dipanggil atau tidak dipanggil.

### Hari 26: Middleware Integration Testing

**Materi:**
- Testing middleware chain.
- Request lifecycle testing.
- Positive dan negative testing.
- Test isolation.

**Praktik:**
- Menguji gabungan beberapa middleware.
- Menguji urutan eksekusi.
- Menguji kegagalan kombinasi.

## Fase V: Independent Engineering

### Hari 27: Middleware Security Audit

**Materi:**
- Jangan mencatat password atau token dalam log.
- Jangan mempercayai header identitas dari client.
- Konfigurasi trusted proxy.
- Authentication boundary.
- Error information disclosure.

**Praktik:**
- Audit middleware yang telah dibuat.
- Cari kebocoran informasi.
- Cari kemungkinan bypass.
- Perbaiki kelemahan.

### Hari 28: Framework Comparison

**Materi:**
- Go `net/http`.
- Chi middleware.
- Gin middleware.
- Echo middleware.
- Standard middleware interface vs framework-specific abstractions.

**Praktik:**
- Bandingkan satu middleware sederhana.
- Identifikasi perbedaan signature dan lifecycle.
- Tidak perlu mempelajari semua framework secara mendalam.

### Hari 29: Capstone Project

Bangun satu middleware stack yang terdiri dari:

- Recovery.
- Request ID.
- Logging.
- Timeout.
- CORS.
- Authentication.
- Rate limiting.
- Handler.

**Persyaratan:**
- Bisa dijalankan.
- Memiliki konfigurasi.
- Memiliki pengujian.
- Memiliki dokumentasi.
- Memiliki skenario kegagalan.

### Hari 30: Final Examination

Diberikan sebuah middleware implementation yang belum pernah dilihat.

Murid harus:

1. Menjelaskan fungsi dan tanggung jawabnya.
2. Menelusuri alur request.
3. Menelusuri alur response.
4. Mengidentifikasi posisi middleware dalam chain.
5. Menemukan minimal satu bug.
6. Memperbaiki implementasi.
7. Menulis test.
8. Menjelaskan trade-off keputusan.

---

## 4. Metode belajar setiap materi

Setiap sesi menggunakan enam tahap:

| Tahap | Kegiatan |
|---|---|
| 1. Understand | Memahami definisi dan masalah yang diselesaikan |
| 2. Visualize | Menggambar alur eksekusi |
| 3. Observe | Membaca contoh implementasi |
| 4. Implement | Menulis middleware sendiri |
| 5. Experiment | Menguji kondisi normal dan kegagalan |
| 6. Explain | Menjelaskan kembali tanpa AI |

Contoh ketika belajar Authentication Middleware: jangan langsung menyalin middleware token verification. Pahami dahulu masalah autentikasi, bagaimana request membawa credential, bagaimana middleware memeriksanya, bagaimana request dihentikan jika credential tidak valid, dan bagaimana identitas diteruskan melalui context. Setelah itu baru implementasikan.

## 5. Sistem penilaian

| Kompetensi | Bobot |
|---|---:|
| Conceptual understanding | 15% |
| Execution flow | 20% |
| Independent implementation | 20% |
| Composition dan ordering | 15% |
| Testing dan debugging | 15% |
| Security dan judgment | 15% |
| **Total** | **100%** |

Target kelulusan internal: **85/100**. Tidak boleh mendapatkan nilai nol pada execution flow, implementation, maupun testing.

## 6. Materi lanjutan yang sengaja ditunda

| Materi | Prioritas |
|---|---|
| Basic middleware | Wajib |
| Middleware chain | Wajib |
| Request context | Wajib |
| Authentication | Wajib |
| Authorization | Wajib |
| Logging dan recovery | Wajib |
| CORS | Wajib |
| Rate limiting | Wajib pada level dasar |
| Testing | Wajib |
| Distributed rate limiting | Lanjutan |
| Advanced observability | Lanjutan |
| Custom ResponseWriter wrappers untuk streaming | Lanjutan |
| Distributed tracing | Lanjutan |
| Advanced proxy middleware | Lanjutan |

## 7. Aturan penggunaan AI

1. Coba implementasi sendiri.
2. Jika buntu, minta petunjuk.
3. Minta AI menjelaskan mekanisme, bukan hanya sintaks.
4. Bandingkan implementasi dengan dokumentasi Go.
5. Ulangi implementasi tanpa melihat kode AI.
6. Buat skenario kegagalan sendiri.

AI boleh membantu demonstrasi dan review, tetapi tidak boleh mengambil alih proses berpikir.

## 8. Referensi utama

- [Go net/http Documentation](https://pkg.go.dev/net/http): dasar HTTP handler dan middleware.
- [Go Blog: Context](https://go.dev/blog/context): pemahaman context dan cancellation.
- [Effective Go](https://go.dev/doc/effective_go): praktik bahasa Go.
- [Go httptest](https://pkg.go.dev/net/http/httptest): pengujian HTTP.
- [MDN HTTP Guide](https://developer.mozilla.org/en-US/docs/Web/HTTP): HTTP, headers, status, dan CORS.
- [RFC 9110: HTTP Semantics](https://datatracker.ietf.org/doc/html/rfc9110): spesifikasi semantik HTTP.

## 9. Definisi keberhasilan

Pada akhir program, murid harus dapat melihat middleware yang belum pernah dipelajari, kemudian menjawab:

- Apa masalah yang diselesaikannya?
- Bagaimana ia membungkus handler?
- Apa yang dilakukan sebelum `next`?
- Apa yang dilakukan setelah `next`?
- Kapan request dihentikan?
- Apa yang terjadi pada response?
- Apa yang terjadi ketika terjadi panic?
- Apa dampak jika urutannya diubah?
- Bagaimana membuktikan implementasinya benar?

**Filosofi akhir:** jangan menjadi orang yang hanya mampu memasang middleware dari library. Jadilah orang yang memahami mengapa middleware bekerja, bagaimana ia memengaruhi seluruh request lifecycle, dan bagaimana membuktikan bahwa implementasinya aman serta benar.