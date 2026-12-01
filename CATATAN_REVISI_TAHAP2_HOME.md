# Catatan Revisi Tahap 2 — Percepatan Status Ruangan Real-Time di Homepage

## Diagnosis

Pada `web/index.jsp`, seluruh konten kedua tab sebelumnya dirender sekaligus ketika request homepage diproses. Walaupun `content-realtime` disembunyikan dengan CSS, JSP tetap menjalankan query untuk agenda real-time sebelum browser menerima halaman.

Untuk tiga ruangan (`LAB-KOMP`, `RUANG-17`, `RUANG-19`), proses lama menjalankan dua query per ruangan:
- satu query jadwal kuliah tetap;
- satu query pengajuan/peminjaman ruangan.

Jadi, sampai enam query real-time dikerjakan pada setiap pemuatan homepage, bahkan ketika pengguna hanya membuka tab jadwal mingguan.

## Perubahan yang diterapkan

### 1. Pemuatan real-time secara lazy/AJAX

- `web/index.jsp` tidak lagi mengambil data agenda real-time saat render awal.
- Saat pengguna membuka tab **Status Ruangan Real-Time (Per Hari)**, JavaScript memanggil endpoint `RealtimeAgendaServlet`.
- Loading indicator ditampilkan selama permintaan berjalan.
- Endpoint menggunakan `Cache-Control: no-store`, agar data yang diminta tidak tertahan cache browser.
- Saat homepage dibuka langsung dengan `active_tab=realtime`, agenda otomatis dimuat setelah halaman siap.

### 2. Pengurangan query database

- Ditambahkan `src/java/servlet/RealtimeAgendaServlet.java`.
- Jadwal kuliah tiga ruangan diambil bersama-sama dalam satu query.
- Peminjaman tiga ruangan pada tanggal terpilih diambil bersama-sama dalam satu query.
- Query hanya memilih kolom yang diperlukan dan memakai `PreparedStatement`.
- Kondisi `LOWER(j.hari)` dihindari; kolom enum hari dibandingkan langsung.
- Koneksi, statement, dan result set ditutup menggunakan try-with-resources.

Dengan demikian, pemuatan agenda real-time menggunakan maksimal dua query SELECT untuk ketiga ruangan (atau tidak menjalankan query untuk tanggal lampau), bukan enam query per pemuatan homepage.

### 3. Perilaku yang dipertahankan

- Tiga ruangan yang ditampilkan tetap `LAB-KOMP`, `RUANG-17`, dan `RUANG-19`.
- Filter tanggal dan sesi `AM`, `PM`, `ALL` tetap berlaku.
- Jadwal kuliah yang sudah berakhir tidak ditampilkan untuk hari ini.
- Peminjaman yang jam selesai sudah lewat tidak ditampilkan untuk hari ini.
- Agenda tanggal mendatang tetap ditampilkan.
- Status `Pending`, `Approved`, `Rejected`, dan `Selesai` tetap ditampilkan dengan label yang sama.
- Urutan isi per ruangan tetap menampilkan kuliah tetap terlebih dahulu, kemudian peminjaman.
- `StatusPeminjamanUpdater` pada homepage tidak dihapus; otomatisasi `Approved` menjadi `Selesai` tetap dipertahankan.
- Tidak ada perubahan pada alur approval, penolakan, deteksi bentrok, atau algoritma Greedy/Brute Force.

### 4. Keamanan output

Teks mata kuliah, keperluan, dan nama mahasiswa yang ditampilkan endpoint di-escape sebagai HTML agar isi database tidak diperlakukan sebagai markup.

## File yang diubah

- `web/index.jsp`
- `src/java/servlet/RealtimeAgendaServlet.java` (file baru)

File lain tidak diubah pada tahap ini.

## Validasi yang telah dijalankan

- Seluruh source Java pada `src/java` berhasil dikompilasi menggunakan JDK 21 dengan source/target 17 dan Servlet API 3.1.
- JavaScript inline pada `index.jsp` lolos pemeriksaan sintaks `node --check`.
- Pemeriksaan statis memastikan dua query lama per ruangan sudah tidak berada di `index.jsp`.
- Pemeriksaan statis memastikan pemanggilan `StatusPeminjamanUpdater` tetap ada.
- Tidak ada perubahan skema database atau indeks.

## Pengujian yang masih harus dilakukan pada komputer pengguna

1. Deploy ZIP ini ke Tomcat/NetBeans dan jalankan homepage.
2. Buka tab Jadwal Perkuliahan Tetap. Pastikan tab mingguan tetap tampil seperti sebelumnya.
3. Klik Status Ruangan Real-Time. Pastikan spinner tampil singkat lalu tabel tiga ruangan terisi.
4. Ulangi dengan filter AM, PM, ALL, tanggal hari ini, tanggal mendatang, dan tanggal lampau.
5. Verifikasi isi setiap kolom terhadap jadwal serta peminjaman pada database.
6. Buka Developer Tools > Network. Pastikan klik tab memanggil satu request `RealtimeAgendaServlet`; request ini mengeksekusi maksimal dua SELECT untuk seluruh ruangan.
7. Pantau durasi request pada data produksi/besar. Lingkungan ini tidak tersambung ke MySQL/Tomcat lokal pengguna, sehingga durasi aktual belum dapat diukur.

## Catatan performa lanjutan

Tahap 0 menunjukkan indeks `jadwal_kuliah` masih terpisah pada `id_ruangan` dan `id_kelas`. Kandidat `(id_ruangan, hari, jam_mulai)` dapat diuji dengan `EXPLAIN ANALYZE` setelah query endpoint ini dijalankan pada database pengguna.

Untuk peminjaman, query baru memfilter `tanggal` dan `id_ruangan`. Kandidat indeks gabungan perlu dievaluasi menggunakan `EXPLAIN ANALYZE` pada query endpoint dengan data representatif. Tidak ada indeks yang dibuat pada tahap ini karena skema lokal pengguna tidak diakses dan benchmark satu juta transaksi belum dilakukan.
