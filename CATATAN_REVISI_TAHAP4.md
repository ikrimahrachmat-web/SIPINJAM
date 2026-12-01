# SiPinjamRuang — Catatan Revisi Tahap 4

Tanggal paket: 15 November 2026

## Tujuan

Mencegah halaman homepage dan dashboard admin memindahkan ribuan/ratusan ribu detail ke Java/HTML sekaligus. Perubahan dibatasi pada data loading dan pemeriksaan bentrok; skema database dan indeks tidak diubah.

## Perubahan file

### 1. `web/index.jsp`

- Menghapus query matrix jadwal mingguan yang sebelumnya dijalankan sinkron saat JSP dirender.
- Menyediakan kontainer jadwal mingguan dan memuat halaman pertama melalui AJAX ketika tab mingguan aktif.
- Menjaga filter hari dan sesi yang sudah ada.
- Tab Real-Time tetap lazy-loaded.
- Menambahkan handler tombol “Muat 50 ... berikutnya” untuk kedua daftar.

Dampak: permintaan dokumen `index.jsp` tidak lagi mengambil satu juta jadwal tetap sebelum HTML halaman dikirim.

### 2. `src/java/servlet/JadwalMingguanServlet.java` (baru)

- Mengambil paling banyak 50 jadwal per kombinasi hari/ruangan pada satu request, ditambah satu baris look-ahead untuk mengetahui apakah masih ada data.
- Menggunakan keyset pagination berdasarkan `(jam_mulai, id_jadwal)`, bukan `OFFSET` yang semakin mahal pada halaman jauh.
- Mempertahankan filter AM, PM, ALL dan perilaku Auto Hide untuk tampilan yang mengikuti hari ini.
- Nilai `mata_kuliah` di-escape sebelum dimasukkan ke HTML.

Untuk pilihan “Semua Hari”, UI lama menampilkan hari Senin–Jumat; daftar tersebut tetap dipertahankan. Hari Sabtu tetap dapat diminta lewat parameter hari yang valid karena kolom ENUM database mendukungnya.

### 3. `src/java/servlet/RealtimeAgendaServlet.java`

- Mengambil paling banyak 50 jadwal tetap dan 50 pengajuan per ruangan per jenis agenda untuk respons awal.
- Menerapkan keyset cursor `(jam_mulai, id_jadwal)` atau `(jam_mulai, id_peminjaman)`.
- Tombol pemuatan lanjutan hanya meminta satu ruangan dan satu jenis agenda sehingga halaman awal tidak mengirim ratusan ribu baris.
- Filter tanggal, sesi, status tampilan, dan aturan menyembunyikan agenda yang telah lewat pada tanggal hari ini tetap dipertahankan.
- Query tetap menggunakan PreparedStatement dan try-with-resources.

### 4. `src/java/config/JadwalBentrok.java`

- Menambahkan struktur `PermintaanBentrok` dan `HasilBentrokTerbatas`.
- Menambahkan `cariBentrokTerbatasBatch()`: setiap pengajuan mengambil maksimal enam kandidat (lima untuk ditampilkan dan satu untuk mendeteksi hasil tambahan) melalui cabang SELECT ber-LIMIT dalam satu statement UNION ALL.
- Kandidat dikelompokkan per ID pengajuan dan diurutkan kembali menurut jam mulai sebelum diberikan ke algoritma konflik.
- API lama tetap tersedia untuk kompatibilitas.

### 5. `web/dashboard-admin.jsp`

- Mengambil interval dari maksimal 50 pengajuan pada halaman aktif.
- Menjalankan pemeriksaan bentrok batch sekali untuk halaman tersebut, bukan menjalankan satu query jadwal terpisah untuk setiap baris.
- Menampilkan maksimal lima contoh bentrok per pengajuan dan pesan ketika masih terdapat bentrok lain.
- Filter, sorting, pagination, penanda pengecualian, dan form keputusan admin dipertahankan.

## Database

Tidak ada `CREATE INDEX`, `ALTER TABLE`, `UPDATE`, `DELETE`, atau perubahan skema pada revisi ini. Indeks yang sudah tersedia tetap digunakan.

## Batasan dan hal yang belum dapat dibuktikan di lingkungan pengembangan

- Kompilasi semua source Java berhasil dengan JDK 17 dan Servlet API 3.1.
- JavaScript di `index.jsp` lulus pemeriksaan sintaks Node.js.
- Runtime JSP/Tomcat dan statement batch UNION ALL belum dapat dijalankan terhadap MySQL lokal pengguna dari lingkungan ini.
- Dampak nyata terhadap latency dan ukuran payload harus diukur ulang di NetBeans/Tomcat pada database `sipinjamruang_benchmark`.

## Cara validasi

1. Backup proyek, ekstrak ZIP ke folder baru, lalu buka folder proyek yang berisi `build.xml` di NetBeans.
2. Periksa konfigurasi database di `src/java/config/Koneksi.java`. Jangan mengubah konfigurasi proyek produksi hanya untuk pengujian benchmark.
3. Clean and Build; pastikan servlet baru ikut terkompilasi.
4. Buka `index.jsp` dengan `hari_jadwal=Senin&sesi_jadwal=AM`; respons dokumen seharusnya tidak memuat semua jadwal.
5. Pada Network, periksa `JadwalMingguanServlet`; respons awal per ruangan maksimal 50 kartu dan tersedia tombol lanjut jika ada lebih banyak.
6. Buka `index.jsp?active_tab=realtime&tgl_filter=2026-11-16&sesi_realtime=AM`; periksa `RealtimeAgendaServlet` dan pastikan respons awal terbatas.
7. Uji tombol “Muat 50 agenda berikutnya” berulang kali; pastikan tidak ada baris terlewat/duplikat pada jam yang sama.
8. Buka dashboard admin dengan dataset benchmark; cek maksimal lima contoh bentrok per pengajuan serta pesan bentrok tambahan.
9. Uji kembali konfirmasi konflik dan approval, termasuk kasus prioritas teratas dan override dengan alasan.
10. Jalankan SQL pada `sql/validasi_performa_tahap4.sql` dan simpan hasil EXPLAIN ANALYZE serta durasi Network.
