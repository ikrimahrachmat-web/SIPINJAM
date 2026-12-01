# Panduan Perbandingan Brute Force dan Greedy

## 1. Cakupan implementasi

Project ini belum memiliki package `service` sebelumnya. Dua proses bisnis yang memang melakukan pencarian/seleksi algoritmik dipindahkan ke package `src/java/service`:

1. **Deteksi bentrok ruangan** — `KonflikRuanganService` dipakai saat mahasiswa mengirim pengajuan, saat admin melihat bentrok jadwal kuliah, dan saat admin menyetujui peminjaman.
2. **Pemilihan prioritas antrean** — `PrioritasPeminjamanService` dipakai untuk menentukan pengajuan Pending yang berada di urutan teratas pada dashboard dan endpoint persetujuan.

Operasi login, CRUD, pembatalan, dan pembaruan status selesai tetap menggunakan mekanisme yang sesuai. Memaksakan Brute Force dan Greedy pada operasi tersebut tidak menghasilkan perbandingan algoritma yang bermakna.

## 2. Cara memilih algoritma

Algoritma aktif dibaca dari system property JVM:

- `-Dsipinjamruang.algorithm=BRUTE_FORCE`
- `-Dsipinjamruang.algorithm=GREEDY`

Nilai default adalah `GREEDY`. Nilai yang tidak dikenal juga kembali ke `GREEDY`.

Pasang argumen tersebut pada JVM yang menjalankan Tomcat, bukan hanya pada JVM NetBeans. Untuk pengujian, jalankan ulang Tomcat setelah mengganti argumen. Gunakan dataset dan kondisi database yang sama ketika membandingkan kedua mode.

## 3. Perilaku algoritma

### A. Deteksi bentrok ruangan

Kedua algoritma menggunakan interval setengah terbuka `[jam_mulai, jam_selesai)`. Artinya, peminjaman yang dimulai tepat saat jadwal sebelumnya berakhir tidak dianggap bentrok.

- **Brute Force:** memeriksa setiap interval pada ruang dan hari/tanggal yang sama. Kompleksitas pencarian `O(n)`.
- **Greedy:** memeriksa interval menurut `jam_mulai` paling awal. Pencarian dihentikan saat `jam_mulai` kandidat sudah sama dengan atau melewati `jam_selesai` permintaan, sebab semua interval berikutnya tidak mungkin beririsan. Kompleksitas terburuk `O(n)`, tetapi jumlah interval yang diperiksa dapat lebih kecil.

Prasyarat Greedy: daftar interval harus terurut menaik menurut `jam_mulai`. Query pada service sudah menggunakan `ORDER BY jam_mulai`; `JadwalBentrok.ambilSemua()` juga menyediakan urutan yang diperlukan.

### B. Pemilihan prioritas antrean

Aturan prioritas dipertahankan sama dengan versi sebelumnya:

1. `butuh_komputer = 'Ya'` lebih dahulu.
2. `created_at` paling awal lebih dahulu; nilai `NULL` diletakkan terakhir.
3. Jika masih sama, `id_peminjaman` terkecil lebih dahulu.

- **Brute Force:** membandingkan kandidat dengan kandidat lain untuk menemukan kandidat yang tidak dikalahkan oleh kandidat mana pun. Kompleksitas terburuk `O(n²)`.
- **Greedy:** membaca antrean sekali dan menyimpan kandidat terbaik sementara. Kompleksitas `O(n)`.

Kedua algoritma seharusnya menghasilkan ID pengajuan teratas yang sama karena menggunakan urutan prioritas total dan tie-break ID.

## 4. Membaca metrik

`HasilPencarian` menyediakan:

- `getJumlahData()` — jumlah interval masukan.
- `getJumlahDiperiksa()` — jumlah interval yang benar-benar diperiksa.
- `getDurasiNanos()` / `getDurasiMillis()` — waktu komputasi algoritma.
- `getAlgoritma()` — mode yang digunakan.

`PrioritasPeminjamanService.HasilPrioritas` menyediakan jumlah pengajuan, jumlah perbandingan, durasi komputasi, algoritma, dan ID terpilih.

Durasi yang dicatat adalah durasi komputasi di sisi Java setelah data tersedia di memori; waktu query dan jaringan database tidak termasuk. Untuk laporan performa, jalankan tiap algoritma berulang kali, gunakan jumlah data yang identik, dan bandingkan median durasi serta jumlah operasi. Jangan menarik kesimpulan dari satu kali pengukuran karena noise JVM dan sistem operasi.

## 5. Uji mandiri

Buka class `service.UjiPerbandinganAlgoritma` di NetBeans, lalu pilih **Run File**. Uji ini menggunakan data sintetis, tidak mengubah database, dan memeriksa bahwa kedua algoritma memberikan hasil yang sama untuk deteksi bentrok serta prioritas antrean.
