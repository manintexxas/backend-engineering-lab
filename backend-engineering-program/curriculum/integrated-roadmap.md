# Integrated Roadmap · 30 Days

## Model integrasi

Roadmap ini menghubungkan lima kurikulum sumber berdasarkan dependensi konsep. Setiap bidang tetap mempertahankan urutan internalnya. Satu topik tidak dianggap selesai hanya karena sudah dibaca.

Lima jalur:

1. Go Language
2. Data Structures & Algorithms
3. PostgreSQL Engineering
4. Middleware Engineering
5. Communication Protocols

**Aturan kalender:** Day 01 sampai Day 30 adalah indeks urutan belajar. Tidak ada kewajiban menuntaskan satu indeks dalam satu hari kalender.

## Batch map

| Batch | Hari | Tema | Hasil integrasi |
|---|---:|---|---|
| 01 | 01–07 | Foundations & System Vocabulary | Memahami program, data, algoritma, database, middleware, dan komunikasi client-server |
| 02 | 08–14 | Data Structures & HTTP Fundamentals | Memahami data dalam Go, struktur data linear, query SQL, HTTP semantics, dan middleware flow |
| 03 | 15–21 | Application Logic & Data Integrity | Menghubungkan struktur program, struktur data, database design/transaction, middleware umum, dan API contract |
| 04 | 22–24 | Reliability & Engineering Tools | Memahami search/sort, Go tooling, index/query plans, security middleware, dan network reliability |
| 05 | 25–30 | Verification & Integration | Membangun bukti melalui testing, debugging, security review, capstone, dan assessment |

## Day-by-day roadmap

### Batch 01 · Foundations & System Vocabulary

| Day | Go | DSA | PostgreSQL | Middleware | Communication Protocols |
|---:|---|---|---|---|---|
| 01 | Apa itu Go, toolchain, program pertama | Data, data structure, algorithm, data type vs ADT | Database vs DBMS, server, database, connection, client | Middleware, cross-cutting concerns, alasan penggunaannya | Apa itu communication protocol dan mengapa aturan diperlukan |
| 02 | Variables dan constants | Input/output, decomposition, pseudocode, dry run | Relational model, schema, table, row, column | Request dan response lifecycle | Client, server, dan API |
| 03 | Basic types dan konversi | Correctness, precondition, postcondition, edge cases | Data types dan NULL | Router, handler, service, middleware responsibility | Anatomi URL |
| 04 | If, else, scope | Time complexity secara intuitif | DDL dan pengelolaan schema | Go HTTP handler | DNS dan IP address |
| 05 | For, range, switch | Space complexity dan trade-off | Constraints dan integritas data | Middleware function signature | TCP dan port |
| 06 | Functions dan return values | Penerapan algoritma sederhana | DML dan CRUD | Middleware pertama dan next handler | TLS dan HTTPS |
| 07 | Consolidation I | Checkpoint computational thinking | Ujian database dasar | Assessment middleware pertama | End-to-end network journey |

### Batch 02 · Data Structures & HTTP Fundamentals

| Day | Go | DSA | PostgreSQL | Middleware | Communication Protocols |
|---:|---|---|---|---|---|
| 08 | Arrays | Array fundamentals | Filtering dan operator | Before/after execution | HTTP fundamentals |
| 09 | Slices I | Array operations | Sorting dan pagination | Short-circuiting | HTTP request structure |
| 10 | Slices II, append, copy | Linear search dan array problems | JOIN | HTTP headers dan middleware | HTTP response structure |
| 11 | Maps | Hash table fundamentals | Aggregation | Status code dan response handling | HTTP methods |
| 12 | Strings, bytes, runes | Hash map implementation | Subqueries dan CTE | Middleware chain | HTTP status codes |
| 13 | Pointers | Array + hash map | Window functions | Middleware ordering | HTTP headers |
| 14 | Consolidation II | Array/hash assessment | Ujian SQL intermediate | Assessment composition | HTTP semantics |

### Batch 03 · Application Logic & Data Integrity

| Day | Go | DSA | PostgreSQL | Middleware | Communication Protocols |
|---:|---|---|---|---|---|
| 15 | Structs | Linked list fundamentals | ERD dan database design | Request ID middleware | API contract |
| 16 | Methods | Linked list operations | Normalization | Logging middleware | Path dan query parameters |
| 17 | Pointer vs value receiver | Stack | Transactions dan ACID | Recovery middleware | Request body dan format |
| 18 | Type system | Queue | MVCC dan isolation | Timeout middleware | JSON serialization |
| 19 | Error handling | Memilih struktur data | Locks dan concurrency | Authentication middleware | Data types dan validation |
| 20 | Defer, panic, recover | Assessment struktur data linear | Upsert, uniqueness, idempotency | Authorization | Response schema |
| 21 | Interfaces | Review dan remedial | Database migrations | Assessment middleware | API documentation dan OpenAPI |

### Batch 04 · Reliability & Engineering Tools

| Day | Go | DSA | PostgreSQL | Middleware | Communication Protocols |
|---:|---|---|---|---|---|
| 22 | Project and file structure | Two Pointers | Indexing | CORS | Authentication protocol |
| 23 | Function and package design | Sliding Window | Query execution plan | Rate limiting | Authorization |
| 24 | Formatting and tooling | Fast & Slow Pointers | PostgreSQL from Go | Request validation dan body limits | CORS dan Origin |

### Batch 05 · Verification & Integration

| Day | Go | DSA | PostgreSQL | Middleware | Communication Protocols |
|---:|---|---|---|---|---|
| 25 | Go testing foundations | Binary Search | Repository, connection pool, transaction Go | Middleware unit testing | HTTP caching |
| 26 | Table-driven tests | Searching dan sorting | Database testing | Middleware integration testing | Timeout, retry, idempotency |
| 27 | Debugging Go programs | Recursion dan divide and conquer | Database security | Middleware security audit | Rate limiting dan error contract |
| 28 | Codebase exploration | Tree fundamentals | Backup, restore, monitoring, maintenance | Framework comparison | File transfer dan streaming |
| 29 | Independent implementation | BST, heap, dan graph review | Mini Social Database capstone | Middleware capstone | Network troubleshooting |
| 30 | Final assessment | Final DSA assessment | Final database examination | Final middleware examination | Final communication audit |

## Cara memakai roadmap

- Mulai dari objectives dan checklist batch aktif.
- Buka dokumen sumber bidang terkait ketika mempelajari materi.
- Jangan menyalin seluruh materi sumber ke daily log. Catat pemahaman, eksperimen, hasil, dan gap.
- Jika satu bidang tertinggal, tandai sebagai gap. Jangan berpura-pura seluruh batch selesai.
- Integrasi hanya dilakukan saat konsep prasyarat cukup.

## Catatan sinkronisasi

Urutan beberapa topik memang berbeda antar-sumber. Roadmap mengatur urutan praktis lintas bidang, tetapi isi kurikulum sumber tidak diubah. Jika terjadi konflik urutan, gunakan source material untuk detail kompetensi bidang tersebut dan catat keputusan integrasi di docs/decisions.

## Checkpoint mingguan

- **Batch 01:** dapat menjelaskan data dan gambaran arsitektur sederhana, serta membuat program Go pertama.
- **Batch 02:** dapat menelusuri struktur data linear dan membaca request/response HTTP, serta membuat query SQL dasar sampai menengah.
- **Batch 03:** dapat membedakan tanggung jawab komponen, memilih struktur data, dan menjelaskan integritas serta transaksi database.
- **Batch 04:** dapat menggunakan tooling, membaca query plan dasar, dan memahami reliability/security concern.
- **Batch 05:** dapat menguji, men-debug, mengaudit, dan mengintegrasikan hasil belajar menjadi solusi yang dapat dijelaskan.

