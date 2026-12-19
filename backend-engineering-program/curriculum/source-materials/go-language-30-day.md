# 30-Day Go Language Mastery

**Rancangan pembelajaran Go dari Level 1 menuju penguasaan fundamental yang sangat kuat.**

## Filosofi program

Program ini dirancang untuk membangun programmer yang memahami Go, bukan sekadar orang yang bisa menulis sintaks Go.

Target "top 1%" digunakan sebagai aspirasi kualitas di antara pembelajar Level 1, bukan klaim persentil statistik. Tidak ada dasar untuk menjamin seseorang masuk 1% programmer hanya dalam 30 hari. Sasaran realistisnya adalah membangun fondasi yang jauh lebih kuat daripada pembelajaran pemula biasa.

Prinsip utama:

- Mengutamakan pemahaman dibanding kecepatan menyelesaikan materi.
- Menggunakan implementasi, eksperimen, debugging, dan penjelasan ulang.
- Mengulang materi yang belum dipahami, bukan memaksakan pindah topik.
- Menggunakan AI sebagai alat bantu, bukan pengganti proses berpikir.
- Menunda concurrency, database, web services, dan production engineering sampai fondasi bahasa cukup kuat.

## 1. Batas Level 1

| Kelompok | Materi | Keputusan |
|---|---|---|
| Beginner | Variabel, tipe data, control flow, fungsi, array, slice, map, string, pointer, struct, method | Wajib dikuasai |
| Intermediate | Project structure, type system, interface, error handling, defer, panic, recover | Dipelajari bertahap |
| Advanced | Generics, concurrency, testing lanjutan, HTTP server, middleware, database, memory internals, production | Belum menjadi target utama |

Beberapa materi intermediate tetap dimasukkan dalam bentuk dasar karena penting untuk menulis program yang bisa dipelihara: interfaces sederhana, error handling, debugging, dan testing dasar.

Generics, reflection, garbage collector internals, goroutines, distributed systems, dan Kubernetes tidak dikejar dalam 30 hari ini.

## 2. Hasil akhir yang ingin dicapai

Pada akhir program, murid diharapkan mampu:

1. Menulis program Go sederhana dari halaman kosong.
2. Memahami bagaimana variabel, tipe data, dan nilai bekerja.
3. Menggunakan fungsi dan struktur kontrol dengan benar.
4. Memahami perbedaan array, slice, map, dan struct.
5. Memahami pointer dan bagaimana perubahan nilai terjadi.
6. Membuat tipe sendiri serta menggunakan method dan interface sederhana.
7. Menulis error handling yang idiomatis.
8. Mengorganisasi program dalam package dan module.
9. Membaca, menelusuri, dan memperbaiki kode yang belum pernah dibuat sendiri.
10. Membuat unit test dan melakukan debugging secara mandiri.

**Standar akhir:** ketika diberikan requirement kecil yang baru, murid dapat merancang, mengimplementasikan, menguji, dan menjelaskan solusinya tanpa membutuhkan AI untuk menulis keseluruhan kode.

## 3. Kurikulum 30 hari

Kurikulum dibagi menjadi lima fase. Hari adalah urutan materi, bukan deadline yang memaksa murid berpindah topik sebelum memahami materi sebelumnya.

### Fase I: Learn the Language Foundations

**Hari 1–7: membangun pemahaman bahasa Go dari dasar.**

Tujuan: memahami bagaimana program Go ditulis dan dijalankan.

| Hari | Materi | Fokus pembelajaran |
|---|---|---|
| 01 | Introduction to Go | Apa itu Go, instalasi, Go compiler, menjalankan program |
| 02 | Variables and Constants | Deklarasi, assignment, zero values, `var`, `const`, `:=` |
| 03 | Basic Types | Integer, float, boolean, string, type conversion, operators |
| 04 | Control Flow I | `if`, `else`, scope dan kondisi |
| 05 | Control Flow II | `for`, `range`, `switch`, `break`, `continue` |
| 06 | Functions | Parameter, return values, multiple returns, function composition dasar |
| 07 | Consolidation I | Menggabungkan seluruh konsep tanpa materi baru |

**Praktik utama:** membuat program kalkulator sederhana dan program analisis angka.

Murid harus mampu:

- Menerima input.
- Memproses kondisi.
- Menggunakan fungsi.
- Menghasilkan output.
- Menangani input yang tidak sesuai.

Hari 7 digunakan untuk masalah baru yang menggabungkan materi sebelumnya, bukan ujian hafalan.

**Checkpoint fase I:**

- Dapat menjelaskan alur program.
- Dapat membuat fungsi sendiri.
- Dapat melacak perubahan nilai.
- Dapat memperbaiki kesalahan sintaks dan logika dasar.

### Fase II: Understand Data in Go

**Hari 8–14: memahami bagaimana Go merepresentasikan dan mengelola data.**

Ini fase penting karena kesulitan membaca codebase sering berasal dari pemahaman yang belum kuat terhadap cara data disimpan dan diteruskan.

| Hari | Materi | Fokus pembelajaran |
|---|---|---|
| 08 | Arrays | Indexing, length, traversal, value semantics |
| 09 | Slices I | Slice, length, capacity, underlying array |
| 10 | Slices II | `append`, `copy`, slicing, aliasing, nil dan empty slice |
| 11 | Maps | Key-value, insert, lookup, delete, existence checking |
| 12 | Strings, Bytes, and Runes | UTF-8, byte, rune, string iteration |
| 13 | Pointers | Address, dereferencing, nil pointer, pointer parameters |
| 14 | Consolidation II | Memilih dan menggabungkan struktur data |

**Praktik utama:** membuat program analisis teks.

Input berupa sekumpulan kalimat. Program harus:

- Menghitung jumlah kata.
- Menghitung frekuensi kata.
- Menghitung karakter.
- Menemukan kata yang paling sering muncul.
- Menghasilkan statistik berdasarkan data.

Latihan ini memaksa murid menggunakan slice, map, string, rune, dan fungsi secara bersamaan.

**Konsep yang harus benar-benar dipahami:**

- Slice bukan array. Slice merupakan descriptor yang merujuk pada underlying array. Dua slice dapat berbagi penyimpanan yang sama, sehingga perubahan melalui satu slice dapat terlihat melalui slice lainnya.
- Go menggunakan pass-by-value. Ketika pointer diberikan ke fungsi, nilai pointer tersebut yang disalin, bukan objek yang ditunjuk.
- String, byte, dan rune tidak identik. Satu karakter Unicode dapat direpresentasikan oleh lebih dari satu byte.

**Checkpoint fase II:**

- Bisa menjelaskan perubahan slice setelah `append`.
- Bisa membedakan nil map dan initialized map.
- Bisa menjelaskan pointer tanpa sekadar menghafal simbol `&` dan `*`.
- Bisa menyelesaikan masalah menggunakan kombinasi array, slice, dan map.

### Fase III: Build Idiomatic Go

**Hari 15–21: mulai menulis kode yang terstruktur dan dapat dipelihara.**

| Hari | Materi | Fokus pembelajaran |
|---|---|---|
| 15 | Structs | Fields, struct literals, zero values |
| 16 | Methods | Method declaration, receiver |
| 17 | Pointer vs Value Receiver | Perubahan nilai, method sets dasar |
| 18 | Type System | Named types, type definitions, conversions, composition sederhana |
| 19 | Error Handling | `error`, `errors.New`, `fmt.Errorf`, error wrapping |
| 20 | Defer, Panic, Recover | Defer execution, panic propagation, recovery |
| 21 | Interfaces | Implicit implementation, small interfaces, interface usage |

**Praktik utama:** membuat sistem manajemen tugas sederhana.

Struktur data:

```go
type Task struct {
    ID          int
    Title       string
    Description string
    Completed   bool
}
```

Operasi:

- Membuat task.
- Mengambil task.
- Menyelesaikan task.
- Menghapus task.
- Memvalidasi input.

Pertanyaan yang harus bisa dijawab:

- Mengapa task direpresentasikan menggunakan struct?
- Kapan method menggunakan pointer receiver?
- Kapan function mengembalikan error?
- Bagaimana error diteruskan ke pemanggil?
- Mengapa interface tidak perlu dibuat untuk setiap struct?
- Kapan `defer` tepat digunakan?

**Catatan:** interface di Go bersifat implicit. Sebuah tipe memenuhi interface ketika method set-nya sesuai. Pelajari interface kecil terlebih dahulu, bukan membuat abstraksi yang tidak dibutuhkan.

**Checkpoint fase III:** mampu membuat struktur data sendiri, menambahkan method, menangani error, serta menjelaskan hubungan antarbagian program.

### Fase IV: Project Structure, Tooling, dan Testing

**Hari 22–27: membentuk kebiasaan engineering.**

| Hari | Materi | Fokus pembelajaran |
|---|---|---|
| 22 | Project and File Structure | Package, import, visibility, Go module |
| 23 | Function and Package Design | Pemisahan tanggung jawab dan dependency sederhana |
| 24 | Formatting and Tooling | `gofmt`, `go vet`, `go run`, `go build` |
| 25 | Go Testing Foundations | `testing`, `_test.go`, assertions sederhana |
| 26 | Table-Driven Tests | Banyak skenario input dan expected output |
| 27 | Debugging Go Programs | Breakpoints, stack trace, error inspection, reproduksi bug |

**Praktik utama:** ambil program task manager dari fase sebelumnya, kemudian:

1. Pisahkan kode menjadi beberapa package yang masuk akal.
2. Pastikan setiap package memiliki tanggung jawab yang jelas.
3. Tambahkan test untuk fungsi-fungsi penting.
4. Buat skenario input valid dan tidak valid.
5. Cari serta perbaiki bug.
6. Jalankan formatting, vetting, build, dan test.

Contoh pola table-driven testing:

```go
func TestAdd(t *testing.T) {
    tests := []struct {
        name string
        a    int
        b    int
        want int
    }{
        {"positive", 2, 3, 5},
        {"negative", -2, 3, 1},
        {"zero", 0, 5, 5},
    }

    for _, tt := range tests {
        t.Run(tt.name, func(t *testing.T) {
            got := Add(tt.a, tt.b)

            if got != tt.want {
                t.Fatalf("got %d, want %d", got, tt.want)
            }
        })
    }
}
```

Go menyediakan testing package bawaan dan perintah `go test`. Gunakan keduanya sejak program memiliki perilaku yang perlu diverifikasi.

**Checkpoint fase IV:** mampu memisahkan kode, menjalankan test, membaca kegagalan test, dan menemukan sumber masalah.

### Fase V: Consolidation and Independent Programming

**Hari 28–30: mengintegrasikan semua kemampuan.**

Tidak ada sintaks baru pada fase ini.

| Hari | Aktivitas | Target |
|---|---|---|
| 28 | Codebase Exploration | Membaca program Go yang belum pernah dilihat |
| 29 | Independent Implementation | Menyelesaikan proyek tanpa bantuan implementasi AI |
| 30 | Final Assessment | Membuktikan pemahaman dan kemampuan debugging |

**Proyek akhir: Personal Task Manager CLI**

Fitur:

- Create task.
- List tasks.
- Update task.
- Complete task.
- Delete task.
- Search task.
- Validate input.

Persyaratan:

- Menggunakan struct, method, slice, dan map secara tepat.
- Menggunakan fungsi dengan tanggung jawab jelas.
- Menerapkan error handling.
- Menggunakan package dan module.
- Memiliki unit test.
- Memiliki dokumentasi cara menjalankan.

Belum perlu PostgreSQL, REST API, middleware, Docker, atau concurrency. Tujuannya memastikan murid menguasai bahasa Go sebelum mencampurkan banyak konsep sistem lainnya.

## 4. Metode belajar setiap sesi

Setiap konsep harus melewati enam tahap.

| Tahap | Kegiatan | Pertanyaan |
|---|---|---|
| 1. Understand | Memahami konsep | Apa dan mengapa? |
| 2. Visualize | Menggambarkan mekanisme | Bagaimana cara kerjanya? |
| 3. Trace | Mengikuti eksekusi kode | Apa yang berubah pada setiap langkah? |
| 4. Implement | Menulis kode | Bisakah membuatnya sendiri? |
| 5. Experiment | Mengubah input dan kondisi | Bagaimana ketika terjadi kegagalan? |
| 6. Explain | Menjelaskan kembali | Bisakah menjelaskan tanpa AI? |

### Contoh: belajar slice

Jangan berhenti pada kemampuan menggunakan `append()`.

Buat eksperimen:

- Apa perbedaan length dan capacity?
- Apa yang terjadi ketika capacity masih cukup?
- Apa yang terjadi ketika capacity tidak cukup?
- Apakah dua slice dapat berbagi underlying array?
- Apa dampak perubahan elemen melalui salah satu slice?
- Apa perbedaan nil slice dan empty slice?

Dari sini, murid mulai memahami mekanisme, bukan menghafal sintaks.

## 5. Alokasi waktu belajar

Target belajar sekitar 2–3 jam per sesi. Waktu dapat diperpanjang ketika ada konsep yang belum dipahami.

| Aktivitas | Alokasi |
|---|---:|
| Retrieval practice materi sebelumnya | 15 menit |
| Memahami konsep | 30 menit |
| Visualisasi dan code tracing | 20 menit |
| Implementasi | 45 menit |
| Eksperimen dan debugging | 25 menit |
| Penjelasan ulang | 15 menit |
| **Total** | **150 menit** |

Prinsip penting: hari dalam kurikulum adalah urutan materi, bukan deadline yang harus dipaksakan. Jika materi hari ini belum dipahami, ulangi sebelum melanjutkan.

### Sistem pengulangan

Setiap konsep penting harus dipanggil kembali:

- Satu sesi setelah pertama kali dipelajari.
- Sekitar tiga sesi setelahnya.
- Sekitar tujuh sesi setelahnya.

Pengulangan dilakukan melalui implementasi atau pertanyaan baru, bukan sekadar membaca catatan.

## 6. Aturan penggunaan AI

AI tidak dilarang, tetapi penggunaannya harus berubah mengikuti tingkat kemampuan murid.

| Situasi | Cara menggunakan AI |
|---|---|
| Belajar konsep baru | Meminta penjelasan dan analogi |
| Mengamati implementasi | Meminta code tracing |
| Mulai implementasi | Mencoba sendiri dahulu |
| Mengalami kesulitan | Meminta petunjuk bertahap |
| Selesai implementasi | Meminta code review |
| Menemukan bug | Mencoba investigasi sendiri |
| Final assessment | Tanpa AI pada percobaan pertama |

Aturan utama: murid tidak boleh mengirimkan kode yang tidak bisa dijelaskan.

Setelah menggunakan AI:

1. Tutup jawaban AI.
2. Jelaskan kembali kode menggunakan bahasa sendiri.
3. Buat perubahan kecil.
4. Prediksi hasil sebelum menjalankan program.
5. Jalankan dan cocokkan hasilnya.

Apabila prediksi salah, berarti masih ada mekanisme yang belum dipahami.

## 7. Penilaian kompetensi

| Kompetensi | Bobot |
|---|---:|
| Fundamental language understanding | 20% |
| Data representation and manipulation | 20% |
| Independent implementation | 20% |
| Code tracing and debugging | 15% |
| Idiomatic Go and error handling | 15% |
| Testing and technical explanation | 10% |
| **Total** | **100%** |

Target internal adalah minimal 85/100, dengan syarat tidak boleh mendapatkan nilai nol dalam pemahaman bahasa, implementasi mandiri, dan debugging.

### Level kompetensi akhir

| Level | Kemampuan |
|---|---|
| L1-A | Memahami sintaks dan mampu membuat program kecil |
| L1-B | Mampu menggunakan struktur data dan mengelola program |
| L1-C | Mampu menulis Go yang idiomatis, melakukan testing dan debugging |
| L1-Advanced | Mampu menghadapi requirement baru dan mengimplementasikannya secara mandiri |

Sasaran 30 hari adalah mencapai L1-Advanced. Ini klasifikasi internal kurikulum, bukan standar resmi industri.

## 8. Materi yang sengaja tidak dimasukkan

Materi berikut tetap penting untuk pengembangan Go, tetapi bukan target utama 30 hari.

| Materi | Keputusan |
|---|---|
| Generics and constraints | Level berikutnya |
| Dependency injection mendalam | Level berikutnya |
| Memory allocation dan escape analysis | Level berikutnya |
| Reflection | Level berikutnya |
| Runtime dan garbage collector | Level berikutnya |
| Goroutines dan channels | Level berikutnya |
| Select dan WaitGroup | Level berikutnya |
| Mutex dan shared state | Level berikutnya |
| Context dan cancellation | Level berikutnya |
| Race detection | Level berikutnya |
| HTTP server dan client | Level berikutnya |
| Middleware | Level berikutnya |
| REST API | Level berikutnya |
| PostgreSQL dan database/sql | Level berikutnya |
| Benchmarks dan fuzz testing | Level berikutnya |
| Docker dan CI/CD | Level berikutnya |

Materi tersebut ditunda karena memiliki prasyarat tersendiri. Memasukkannya hanya untuk memperbanyak daftar pembelajaran berisiko menghasilkan pengetahuan dangkal.

## 9. Referensi resmi

- [A Tour of Go](https://go.dev/tour/) — pembelajaran interaktif bahasa Go.
- [Effective Go](https://go.dev/doc/effective_go) — gaya penulisan Go yang idiomatis.
- [Go Language Specification](https://go.dev/ref/spec) — aturan resmi bahasa Go.
- [Go Tutorials](https://go.dev/doc/tutorial/) — tutorial berdasarkan topik.
- [Add a Test](https://go.dev/doc/tutorial/add-a-test) — dasar pengujian.
- [Table-Driven Tests](https://go.dev/wiki/TableDrivenTests) — pola testing Go.

Gunakan versi Go yang sama dengan environment latihan agar tidak mencampur perilaku versi.

## 10. Peran pembimbing

Pembimbing menjalankan tiga peran:

**Teacher:** menjelaskan konsep dari dasar menggunakan ilustrasi, contoh, dan demonstrasi.

**Examiner:** memberikan masalah baru untuk menguji apakah murid benar-benar memahami materi.

**Code reviewer:** memeriksa implementasi, mencari kelemahan logika, menilai readability, dan memastikan kode mengikuti kebiasaan Go yang baik.

Setiap kali satu topik selesai, murid harus menunjukkan hasil implementasinya. Jika masih ada kesalahpahaman, pembelajaran kembali ke bagian yang bermasalah. Pembimbing tidak langsung memperbaiki semua kode yang salah; murid harus belajar menemukan sumber kesalahannya.

## 11. Peta perjalanan setelah 30 hari

```text
LEVEL 1
Go Language Foundations
       |
       v
LEVEL 2
Idiomatic Go
Interfaces, Error Design,
Composition, Generics
       |
       v
LEVEL 3
Testing and Concurrency
Goroutines, Channels, Mutex,
Race Detection, Benchmarking
       |
       v
LEVEL 4
Web Services and APIs
HTTP, Middleware, REST,
Authentication, Authorization
       |
       v
LEVEL 5
Database Engineering
PostgreSQL, Transactions,
Migrations, Connection Pools
       |
       v
LEVEL 6
Production Engineering
Logging, Metrics, Tracing,
Deployment, Security, CI/CD
       |
       v
SPECIALIZATION
Distributed Systems,
AI Integration, Security,
Cloud Native, Open Source
```

Tidak semua level harus ditempuh dengan durasi yang sama. Setiap level memiliki tujuan dan prasyarat sendiri.

## Kesimpulan

Pada akhir 30 hari, murid diharapkan mampu:

- Membuka editor dan menulis program dari awal.
- Memahami struktur data yang digunakan.
- Menjelaskan setiap fungsi dan perubahan nilai.
- Menemukan kesalahan implementasi.
- Mengubah requirement menjadi kode.
- Menulis test untuk membuktikan kebenaran program.
- Membaca kode orang lain tanpa harus meminta AI menjelaskan setiap baris.

**Prinsip yang dipertahankan sepanjang pembelajaran: jangan mempercepat perpindahan materi dengan mengorbankan kedalaman pemahaman.**

Lebih baik menguasai sedikit konsep sampai benar-benar bisa digunakan daripada mengenal seluruh fitur Go tetapi masih tidak memahami program yang sedang dijalankan.