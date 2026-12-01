# SiPinjamRuang — Revisi Tahap 4.1: Filter Histori Selesai

Tanggal: 15 November 2026

## Latar belakang

Pengukuran browser menunjukkan pemilihan filter `Selesai` membutuhkan sekitar 149,9 detik (TTFB sekitar 149,8 detik), padahal pemuatan awal dashboard dilaporkan sekitar 62 ms. Dataset benchmark memiliki sekitar 1.000.000 baris berstatus `Selesai`, dan indeks `idx_pr_status_queue(status,butuh_komputer,created_at,id_peminjaman)` sudah tersedia.

Karena indeks status sudah ada, dugaan "tidak ada indeks status" tidak sesuai dengan struktur database. Salah satu masalah di query lama adalah urutan prioritas memakai ekspresi `CASE` dan `created_at IS NULL`, yang berpotensi memaksa MySQL melakukan filesort pada seluruh histori yang cocok. Query COUNT sebelumnya juga melakukan JOIN ke tabel `ruangan` dan `mahasiswa`, padahal kedua relasi tersebut dijamin foreign key dan tidak diperlukan untuk menghitung jumlah baris transaksi.

## Perubahan

### `web/dashboard-admin.jsp`

1. Query COUNT sekarang hanya membaca `peminjaman_ruangan` dengan filter yang sama. JOIN dimensi tidak dilakukan pada query hitung.
2. Untuk permintaan khusus `statusFilter=Selesai`, `sortBy=priority_created_asc`, tanpa filter tanggal/ruangan, JSP memeriksa keberadaan `created_at IS NULL` memakai dua probe yang mengisi prefix indeks `(status,butuh_komputer,created_at)`.
3. Bila tidak ada `created_at NULL` pada histori `Selesai`, urutan ditulis sebagai:

   ```sql
   ORDER BY p.butuh_komputer ASC, p.created_at ASC, p.id_peminjaman ASC
   ```

   Kolom `butuh_komputer` bertipe `ENUM('Ya','Tidak')`; urutan enum menaik mengikuti deklarasinya, sehingga `Ya` tetap di depan `Tidak`. Bentuk order ini selaras dengan indeks gabungan yang sudah tersedia.
4. Bila ditemukan `created_at NULL`, aplikasi tetap menggunakan urutan lama `PrioritasPeminjaman.ORDER_BY_SQL`, sehingga aturan NULL tetap berada di prioritas paling rendah.
5. Menambahkan pencatatan durasi tahap dashboard ke log Tomcat dengan prefix `[SiPinjamRuang][ADMIN_PERF]`: updater status, lookup antrean prioritas, COUNT, pengecekan NULL, query halaman, batch bentrok, dan total.

### Database

Tidak ada DDL, penambahan/penghapusan indeks, atau perubahan data.

## Mengapa ini aman untuk aturan bisnis

- Urutan `Ya` sebelum `Tidak` dipertahankan.
- `created_at` terlama tetap lebih dahulu.
- ID terkecil tetap menjadi tie-break.
- Jika ada `created_at NULL`, cabang query lama tetap digunakan sehingga NULL tidak bisa mendahului timestamp yang valid.
- Filter tanggal/ruangan dan pilihan sorting lain tetap memakai query sebelumnya.
- Approval, override prioritas, Greedy, dan Brute Force tidak diubah.

## Validasi yang harus dijalankan di lingkungan pengguna

1. Deploy salinan proyek ini ke Tomcat dan buka dashboard dengan `statusFilter=Selesai`.
2. Periksa log Tomcat untuk baris `[SiPinjamRuang][ADMIN_PERF]`.
3. Cocokkan apakah waktu dominan terdapat pada `count`, `pageQuery`, `conflictBatch`, atau `updater`.
4. Jalankan `sql/validasi_filter_selesai_tahap4_1.sql` pada `sipinjamruang_benchmark` untuk membandingkan execution plan lama dan baru.
5. Uji filter Selesai dengan dan tanpa data `created_at NULL` di database uji; jangan mengubah data produksi untuk pengujian.
6. Pastikan pagination, sorting, informasi bentrok, dan seluruh tombol keputusan tetap berfungsi.

## Batasan

Kompilasi source Java berhasil dengan JDK 17 dan Servlet API. Lingkungan ini tidak terhubung ke MySQL lokal pengguna dan tidak menjalankan runtime JSP/Tomcat, sehingga penurunan TTFB belum dapat diklaim sebelum pengukuran lokal selesai.
