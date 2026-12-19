# 30-Day DSA Foundation Mastery

**Program:** Data Structures & Algorithms dari Level 1  
**Bahasa implementasi:** Go  
**Durasi:** 30 hari pembelajaran berurutan  
**Alokasi yang disarankan:** sekitar 2 jam per hari  
**Fokus:** membangun pemahaman dan kemampuan problem solving, bukan mengejar jumlah soal.

> Catatan tentang target “top 1%”: tidak ada dasar untuk menjamin seseorang menjadi top 1% secara statistik hanya melalui kurikulum 30 hari. Program ini menafsirkan target tersebut sebagai penguasaan yang sangat kuat dibandingkan pembelajar DSA pemula: memahami konsep, mengimplementasikan struktur data dasar, menganalisis kompleksitas, dan menyelesaikan masalah yang belum pernah dilihat.

---

## 1. Tujuan pembelajaran

Pada akhir program, murid diharapkan mampu:

1. Memahami masalah sebelum menulis kode.
2. Menentukan struktur data yang sesuai untuk suatu kebutuhan.
3. Menjelaskan cara kerja algoritma langkah demi langkah.
4. Menganalisis kompleksitas waktu dan ruang.
5. Mengimplementasikan struktur data dasar tanpa menyalin tutorial.
6. Menyelesaikan masalah baru dengan pendekatan yang masuk akal.
7. Menemukan dan memperbaiki kesalahan pada implementasinya sendiri.
8. Menjelaskan mengapa solusi benar serta trade-off yang dimilikinya.

Prinsip utama: lebih baik memahami 30 masalah secara mendalam daripada menyelesaikan 300 soal melalui hafalan pola.

## 2. Peta kurikulum

| Fase | Hari | Fokus |
|---|---:|---|
| I | 1–5 | Computational thinking dan complexity |
| II | 6–12 | Array dan Hash Table |
| III | 13–18 | Linked List, Stack, dan Queue |
| IV | 19–25 | Problem-solving patterns, Searching, dan Sorting |
| V | 26–30 | Trees, Heap, Graph, dan integrasi pemahaman |

---

# Fase I: Computational Thinking

## Hari 1 — What Is DSA?

**Materi**
- Mengapa Data Structures & Algorithms dibutuhkan.
- Apa itu data.
- Apa itu data structure.
- Apa itu algorithm.
- Perbedaan data type, data structure, dan abstract data type.

**Praktik**
- Bandingkan cara menyimpan 1.000 nama menggunakan array dan map.
- Bayangkan kebutuhan untuk mencari sebuah nama.
- Jelaskan mengapa struktur penyimpanan memengaruhi proses pencarian.

**Target:** memahami bahwa algoritma dan struktur data saling berhubungan.

## Hari 2 — Thinking Like a Programmer

**Materi**
- Input dan output.
- Problem decomposition.
- Pseudocode.
- Flowchart.
- Dry run.
- Edge cases.

**Praktik**
Ambil masalah mencari angka terbesar dalam kumpulan angka. Selesaikan melalui:
1. Penjelasan dengan bahasa manusia.
2. Pseudocode.
3. Trace setiap langkah.
4. Implementasi Go.

**Target:** tidak langsung mengetik kode ketika melihat masalah.

## Hari 3 — What Makes an Algorithm Correct?

**Materi**
- Correctness.
- Loop invariant sebagai pengenalan.
- Preconditions dan postconditions.
- Boundary conditions.

**Praktik**
- Mencari nilai terbesar.
- Menghitung jumlah elemen.
- Mencari elemen yang tidak ditemukan.
- Memproses array kosong.

**Target:** membedakan algoritma yang berhasil pada satu contoh dengan algoritma yang benar untuk seluruh input valid.

## Hari 4 — Time Complexity

**Materi**
- Operation counting.
- O(1), O(n), O(n²), O(log n), O(n log n).
- Best, average, dan worst case.

**Praktik**
Bandingkan beberapa implementasi pencarian dan perulangan. Hitung pertumbuhan operasi ketika ukuran input meningkat.

**Target:** mampu memperkirakan pertumbuhan jumlah operasi tanpa harus menjalankan benchmark.

## Hari 5 — Space Complexity

**Materi**
- Auxiliary space.
- Input space.
- Extra memory.
- Time-space trade-off.
- Big O, Big Omega, dan Big Theta sebagai pengenalan.

**Praktik**
Bandingkan dua algoritma yang menghasilkan output sama tetapi menggunakan memori berbeda.

**Target:** memahami bahwa efisiensi bukan hanya tentang kecepatan.

### Checkpoint Fase I

Diberikan satu masalah baru, murid harus mampu:
- Memahami input dan output.
- Menyusun pseudocode.
- Mengidentifikasi edge cases.
- Memperkirakan kompleksitas waktu dan ruang.

Belum perlu menggunakan struktur data yang kompleks.

---

# Fase II: Linear Data Structures

## Hari 6 — Arrays

**Materi**
- Konsep array.
- Indexing.
- Representasi memori.
- Traversal.
- Kompleksitas akses.

**Praktik**
Implementasikan traversal, pencarian, dan pembaruan elemen.

## Hari 7 — Array Operations

**Materi**
- Insert.
- Delete.
- Update.
- Search.
- Traversal.
- Dynamic array dan perbedaan array dengan slice di Go.

**Praktik**
Buat operasi array sederhana tanpa menggunakan library yang menyembunyikan seluruh proses.

## Hari 8 — Linear Search dan Array Problems

**Materi**
- Linear search.
- Min/max.
- Frequency counting.
- Duplicate detection.

**Praktik**
Selesaikan beberapa masalah menggunakan array saja.

## Hari 9 — Hash Table Fundamentals

**Materi**
- Key-value concept.
- Hash function.
- Hashing.
- Collision.
- Bucket.
- Average-case dan worst-case lookup.

**Praktik**
Ilustrasikan bagaimana sebuah key dipetakan menuju lokasi penyimpanan.

## Hari 10 — Hash Map Implementation

**Materi**
- Hash map operations.
- Insert.
- Lookup.
- Delete.
- Collision handling.

**Praktik**
- Buat implementasi sederhana untuk memahami mekanismenya.
- Gunakan `map` di Go untuk pemecahan masalah nyata.

Tidak perlu membuat implementasi hash table produksi sendiri.

## Hari 11 — Array + Hash Map

**Materi**
- Frequency map.
- Membership checking.
- Complement lookup.
- Deduplication.

**Praktik**
- Two Sum.
- First non-repeating element.
- Find duplicates.
- Character frequency.

**Target:** memahami kapan menggunakan array dan kapan menggunakan hash map.

## Hari 12 — Assessment

Diberikan beberapa masalah baru. Untuk setiap masalah, murid harus menentukan:
- Struktur data yang dipilih.
- Alasan pemilihan.
- Kompleksitas.
- Edge cases.
- Implementasi.

---

# Fase III: Linked List, Stack, dan Queue

## Hari 13 — Linked List Fundamentals

**Materi**
- Node.
- Pointer/reference.
- Head dan tail.
- Singly linked list.
- Hubungan antar-node.

**Praktik**
Buat linked list sederhana menggunakan Go.

## Hari 14 — Linked List Operations

**Materi**
- Traversal.
- Insertion.
- Deletion.
- Search.
- Reversal.

**Praktik**
Implementasikan operasi utama dan telusuri perubahan pointer secara manual.

## Hari 15 — Stack

**Materi**
- LIFO.
- Push.
- Pop.
- Peek.
- Overflow dan underflow sebagai konsep.
- Aplikasi Stack.

**Praktik**
- Balanced parentheses.
- Reverse string.
- Simulasi undo.

## Hari 16 — Queue

**Materi**
- FIFO.
- Enqueue.
- Dequeue.
- Front dan rear.
- Circular queue.
- Deque.

**Praktik**
Buat antrean sederhana dan pahami bagaimana elemen diproses.

## Hari 17 — Memilih Data Structure

**Materi**
- Array vs Linked List.
- Stack vs Queue.
- Array vs Hash Map.
- Trade-off memori dan kompleksitas operasi.

**Praktik**
Diberikan lima skenario berbeda. Pilih struktur data dan jelaskan alasannya.

## Hari 18 — Assessment

Selesaikan masalah baru dengan kombinasi array, linked list, stack, dan queue.

**Fokus evaluasi**
- Ketepatan struktur data.
- Kebenaran implementasi.
- Kompleksitas.
- Kemampuan menjelaskan.

---

# Fase IV: Problem-Solving Patterns, Searching, dan Sorting

## Hari 19 — Two Pointers

**Materi**
- Left dan right pointers.
- Same-direction pointers.
- Opposite-direction pointers.

**Praktik**
- Pair sum pada array terurut.
- Reverse array.
- Remove duplicates.
- Palindrome checking.

## Hari 20 — Sliding Window

**Materi**
- Fixed window.
- Variable window.
- Window expansion.
- Window contraction.

**Praktik**
- Maximum sum subarray of size K.
- Longest substring tanpa karakter berulang.
- Minimum-size subarray.

## Hari 21 — Fast & Slow Pointers

**Materi**
- Pointer movement.
- Cycle detection.
- Middle node detection.

**Praktik**
- Detect cycle pada linked list.
- Find middle node.
- Floyd's tortoise and hare.

## Hari 22 — Binary Search

**Materi**
- Linear vs binary search.
- Sorted data.
- Search space.
- Midpoint calculation.
- Search invariants.

**Praktik**
Implementasikan binary search secara mandiri.

## Hari 23 — Searching dan Sorting

**Materi**
- Bubble Sort.
- Selection Sort.
- Insertion Sort.
- Sorting complexity.
- Stability.
- In-place algorithms.

**Praktik**
Implementasikan ketiganya dan bandingkan perilaku serta kompleksitasnya.

## Hari 24 — Recursion dan Divide and Conquer

**Materi**
- Base case.
- Recursive case.
- Call stack.
- Divide and conquer.
- Merge Sort.
- Quick Sort.

**Praktik**
Trace pemanggilan rekursif, kemudian implementasikan Merge Sort. Quicksort dipelajari melalui konsep partition terlebih dahulu; tidak perlu mengejar seluruh variasi implementasinya.

## Hari 25 — Problem-Solving Integration

Diberikan campuran soal yang membutuhkan:
- Array.
- Hash Map.
- Two Pointers.
- Sliding Window.
- Binary Search.
- Sorting.

Murid harus memilih pendekatannya sendiri tanpa diberi tahu pola yang harus digunakan.

---

# Fase V: Nonlinear Data Structures

Fokus fase ini bukan menguasai setiap struktur tingkat lanjut, melainkan membangun peta mental mengenai struktur data bercabang dan saling terhubung.

## Hari 26 — Tree Fundamentals

**Materi**
- Node.
- Root.
- Parent.
- Child.
- Leaf.
- Height dan depth.
- Binary Tree.
- Tree Traversal.

**Praktik**
- Preorder.
- Inorder.
- Postorder.
- Level-order sebagai pengenalan.

## Hari 27 — Binary Search Tree

**Materi**
- BST property.
- Search.
- Insertion.
- Deletion secara konsep.
- Balanced dan skewed tree.

**Praktik**
Buat BST sederhana dan telusuri operasi pencarian.

AVL dan Red-Black Tree ditunda. Keduanya bukan fondasi yang harus dikuasai pemula dalam program ini.

## Hari 28 — Heap dan Priority Queue

**Materi**
- Min Heap.
- Max Heap.
- Heap property.
- Insert.
- Extract.
- Priority Queue.

**Praktik**
Simulasikan heap menggunakan array dan pahami hubungan antara parent dan child.

Fibonacci Heap tidak menjadi target implementasi.

## Hari 29 — Graph Fundamentals

**Materi**
- Vertex dan edge.
- Directed dan undirected graph.
- Weighted dan unweighted graph.
- Adjacency Matrix.
- Adjacency List.
- BFS dan DFS.

**Praktik**
Buat graph sederhana, lalu telusuri node dengan BFS dan DFS.

## Hari 30 — Final Assessment dan Knowledge Integration

Murid mendapatkan masalah yang belum pernah dikerjakan.

**Tahap pengerjaan**
1. Memahami requirement.
2. Mengidentifikasi jenis data.
3. Memilih struktur data.
4. Merancang algoritma.
5. Menghitung kompleksitas.
6. Mengimplementasikan solusi.
7. Menguji edge cases.
8. Menjelaskan trade-off.

Targetnya bukan menyelesaikan satu soal sulit. Targetnya memperlihatkan bahwa fondasi yang telah dipelajari bisa digunakan bersama.

---

## 3. Materi yang ditunda ke Level 2

Materi berikut tetap penting, tetapi bukan prioritas untuk fondasi 30 hari.

| Materi | Keputusan |
|---|---|
| Arrays, Hash Table | Prioritas utama |
| Linked List, Stack, Queue | Prioritas utama |
| Two Pointers, Sliding Window | Prioritas utama |
| Linear dan Binary Search | Prioritas utama |
| Sorting dasar | Prioritas utama |
| Merge Sort dan Quick Sort | Pengenalan dan praktik |
| Binary Tree dan BST | Fundamental |
| Heap dan Priority Queue | Fundamental |
| Graph, BFS, DFS | Pengenalan dan praktik |
| Master Theorem | Tahap berikutnya |
| Bit Manipulation | Tahap berikutnya |
| Monotonic Stack dan Queue | Tahap berikutnya |
| AVL dan Red-Black Tree | Tahap berikutnya |
| B-Tree dan B+ Tree | Tahap berikutnya |
| Fibonacci Heap | Tahap berikutnya |
| SCC, Prim, Kruskal, Dijkstra | Tahap berikutnya |
| Backtracking dan Dynamic Programming | Tahap berikutnya |
| Ford-Fulkerson dan Floyd-Warshall | Tahap berikutnya |

Penundaan bukan berarti materi tersebut tidak penting. Urutannya disesuaikan agar pemahaman struktur data dasar terbentuk terlebih dahulu.

## 4. Metode belajar setiap topik

Setiap topik melewati enam tahap.

| Tahap | Aktivitas |
|---|---|
| 1. Concept | Memahami apa, mengapa, dan kapan digunakan |
| 2. Visualization | Melihat bagaimana data disimpan dan berubah |
| 3. Tracing | Menelusuri algoritma langkah demi langkah |
| 4. Implementation | Mengimplementasikan menggunakan Go |
| 5. Experiment | Menguji input normal, ekstrem, dan gagal |
| 6. Explanation | Menjelaskan solusi dan kompleksitas tanpa bantuan |

**Contoh: mempelajari Stack**

Jangan langsung menghafal LIFO. Pahami bagaimana tumpukan bekerja, visualisasikan `push` dan `pop`, implementasikan, gunakan untuk memeriksa tanda kurung yang seimbang, lalu jelaskan mengapa Stack cocok untuk masalah tersebut.

## 5. Alokasi waktu harian

Alokasi yang disarankan sekitar dua jam sehari.

| Kegiatan | Durasi |
|---|---:|
| Recall materi sebelumnya | 10 menit |
| Konsep baru | 25 menit |
| Visualisasi dan tracing | 20 menit |
| Implementasi | 35 menit |
| Problem solving | 20 menit |
| Evaluasi dan penjelasan | 10 menit |
| **Total** | **120 menit** |

Satu sesi boleh diulang jika belum mencapai pemahaman yang cukup. Nomor hari menunjukkan urutan materi, bukan kewajiban berpindah topik meskipun belum mengerti.

## 6. Aturan penggunaan AI

AI boleh digunakan sebagai evaluator dan alat bantu, tetapi tidak boleh menggantikan proses berpikir.

1. Coba implementasi sendiri terlebih dahulu.
2. Ketika buntu, minta petunjuk, bukan jawaban lengkap.
3. Tunjukkan pendekatan yang sudah dicoba.
4. Minta AI mengkritik logika dan edge cases.
5. Verifikasi kompleksitas dan kebenaran solusi.
6. Implementasikan ulang tanpa melihat solusi AI.

## 7. Standar penilaian akhir

| Dimensi | Bobot |
|---|---:|
| Problem understanding | 15% |
| Data structure selection | 20% |
| Algorithm correctness | 20% |
| Complexity analysis | 15% |
| Edge case handling | 15% |
| Technical explanation | 15% |
| **Total** | **100%** |

Target internal: minimal 85/100. Nilai tinggi tidak cukup apabila murid tidak dapat menjelaskan kode yang dibuatnya. Ujian akhir harus mencakup masalah yang belum pernah dijumpai agar yang diukur adalah kemampuan menerapkan pengetahuan, bukan mengingat soal latihan.

## 8. Tiga lapisan penguasaan DSA

### Lapisan 1: Knowledge

Mengetahui array, hash map, linked list, stack, queue, tree, heap, dan graph.

### Lapisan 2: Understanding

Memahami bagaimana data disimpan, bagaimana operasi bekerja, serta mengapa kompleksitasnya berbeda.

### Lapisan 3: Judgment

Mampu melihat sebuah masalah lalu menentukan struktur data dan algoritma yang paling masuk akal.

Lapisan ketiga adalah tujuan terpenting. Dua orang mungkin sama-sama mengetahui Hash Map, tetapi hanya orang yang memahami trade-off-nya yang dapat menilai kapan Hash Map lebih tepat daripada pencarian berulang menggunakan array.

## 9. Kesimpulan program

Program 30 hari ini memprioritaskan:
- Array.
- Hash Map.
- Linked List.
- Stack.
- Queue.
- Complexity Analysis.
- Problem-Solving Patterns.

Tree, Heap, dan Graph menjadi pengenalan terarah. Materi lanjutan disimpan sebagai kurikulum Level 2.

**Ukuran keberhasilan:** murid mampu memahami masalah, memilih struktur data, merancang algoritma, mengimplementasikan solusi, menguji edge cases, menganalisis kompleksitas, dan menjelaskan alasan di balik pendekatannya.