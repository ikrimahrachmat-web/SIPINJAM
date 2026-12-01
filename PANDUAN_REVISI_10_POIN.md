# Panduan Revisi 10 Poin SiPinjamRuang

## Memasang
1. Ekstrak ZIP ke folder baru.
2. NetBeans → File → Open Project → pilih folder `SiPinjamRuang` yang berisi `build.xml`.
3. Pastikan Tomcat 9 telah ditambahkan ke NetBeans. Jika diminta memilih server, pilih Tomcat 9.
4. Periksa `src/java/config/Koneksi.java`: URL yang dipertahankan adalah `jdbc:mysql://localhost:3306/sipinjamruangpsdku...`. Sesuaikan hanya jika database berisi data aktif kamu memang bernama lain. Jangan impor ulang schema/data SQL di atas database yang sudah terisi.
5. Klik kanan project → Clean and Build → Run.

## Fitur yang direvisi
- Filter admin tetap berdasarkan status, ruangan, waktu pengajuan, dan tanggal penggunaan.
- Prioritas keputusan global: `butuh_komputer = 'Ya'` → `created_at` paling awal → `id_peminjaman` terkecil.
- Persetujuan dan penolakan hanya dapat diproses untuk pengajuan Pending di posisi prioritas teratas. Backend memvalidasi ulang prioritas, mengunci antrean ketika memproses, dan menolak persetujuan yang bentrok dengan peminjaman Approved lain.
- Homepage menampilkan jadwal kuliah tetap bersama semua pengajuan pada tanggal yang dipilih, termasuk status masing-masing.
- Mahasiswa mengetik jam mulai dan selesai sendiri dengan format 24 jam `HH:mm` (misalnya `07:30`); backend memeriksa jam selesai harus lebih akhir dan melakukan pengecekan konflik.
- Pesan bentrok jadwal tetap dipertahankan. Nama kegiatan harus memuat `Kelas Diliburkan` atau `Pengganti` untuk melewati konflik jadwal kuliah tetap. Konflik dengan booking Approved tetap tidak bisa dilewati.
- Refresh daftar mahasiswa memuat ulang dari database tanpa cache.
- Mahasiswa dapat memilih daftar pengajuan sendiri atau semua pengajuan, kemudian memfilter status, ruangan, tanggal dibuat, tanggal penggunaan, dan mengurutkan data.
- Mahasiswa tidak memiliki fungsi menyetujui atau menolak. Ia hanya bisa membatalkan pengajuan miliknya sendiri jika status masih Pending.
- Admin dapat menulis catatan opsional saat menyetujui/menolak. Catatan disimpan dan terlihat pada daftar admin dan mahasiswa.
- `web/WEB-INF/web.xml` disertakan untuk menghindari error deployment descriptor hilang.

## Kolom catatan admin
`Koneksi.java` mencoba menambahkan `catatan_admin VARCHAR(1000) NULL` secara otomatis ketika koneksi pertama berhasil. Jika MySQL menolak izin DDL, pilih database yang digunakan aplikasi di HeidiSQL, lalu jalankan `sql/upgrade_catatan_admin.sql` satu kali.

## Catatan penting
- Jangan jalankan `DummyDataGenerator.java` lagi; revisi tidak membutuhkan pembuatan ulang 1.000 transaksi.
- Jangan mengganti database atau menjalankan ulang file SQL schema/data sebelum mencadangkan database.
- Build source Java dan pengecekan sintaks JSP berhasil pada lingkungan pemeriksaan. Deployment langsung ke Tomcat/MySQL lokal tetap perlu diuji di NetBeans komputer kamu.

## Status otomatis selesai dan Refresh
- Booking `Approved` diubah menjadi `Selesai` setelah tanggal/jam akhir lewat berdasarkan zona `Asia/Jakarta`; pemeriksaan berjalan saat homepage/dashboard dibuka dan sebelum pengajuan atau keputusan diproses. Ini request-driven, bukan scheduler background.
- Tombol Refresh mahasiswa melakukan GET baru yang mempertahankan filter terpilih dan menambahkan cache-buster unik.
