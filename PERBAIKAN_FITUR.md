# Ringkasan perbaikan SiPinjamRuang

## Daftar perilaku
1. Filter admin (status, ruangan, tanggal pengajuan, tanggal penggunaan) membatasi data melalui query SQL. Pilihan urutan terbaru/terlama/waktu penggunaan diterapkan di SQL; default mengacu pada prioritas.
2. Sumber urutan default disatukan di `config.PrioritasPeminjaman`: `butuh_komputer = 'Ya'` lebih dahulu, `created_at` non-null paling awal, lalu `id_peminjaman` terkecil.
3. Admin hanya dapat menyetujui atau menolak pengajuan Pending yang saat itu berada di urutan prioritas global teratas. Tombol pada baris lain dinonaktifkan dan backend tetap memeriksa ulang. Filter tampilan tidak mengubah antrean keputusan.
4. Lock bernama MySQL `GET_LOCK` digunakan saat pengajuan dimasukkan, dibatalkan, atau diproses oleh admin untuk menghindari perubahan antrean serentak dari endpoint aplikasi.
5. Homepage menampilkan jadwal kuliah tetap dan seluruh pengajuan mahasiswa pada tanggal yang dipilih. Jadwal kuliah tetap tidak disembunyikan apabila jamnya bertumpuk dengan permintaan yang disetujui.
6. Jam mulai dan selesai di formulir berupa input `type=time`, bukan daftar pilihan yang hanya berasal dari jadwal kuliah.
7. Konflik jadwal kuliah tetap menampilkan pesan yang diminta. Kegiatan hanya dapat melewati pemeriksaan jadwal tetap apabila nama kegiatan memuat `Kelas Diliburkan` atau `Pengganti`; konflik dengan peminjaman Approved lain tetap ditolak.
8. Dashboard mahasiswa memakai header no-cache dan refresh dengan cache-buster. Pengajuan baru disimpan Pending dan daftar dibaca ulang dari database.
9. Daftar mahasiswa memiliki cakupan `Pengajuan saya` atau `Semua pengajuan mahasiswa`, filter status/ruangan/rentang tanggal serta pengurutan. Tidak ada tombol persetujuan/penolakan pada halaman mahasiswa; pembatalan hanya untuk pengajuan milik sendiri yang Pending.
10. Kolom `catatan_admin` menyimpan keterangan opsional atas keputusan admin. Kolom ditambahkan otomatis oleh `Koneksi` jika belum ada; SQL fallback ada di `sql/upgrade_catatan_admin.sql`.

## Catatan pengujian
- Seluruh source Java dikompilasi manual dengan JDK 21 dan Servlet API 4.0.1.
- JSP diperiksa dengan menerjemahkan scriptlet/ekspresi ke kelas Java pengecekan; semua halaman JSP lolos kompilasi sintaks tersebut.
- `ant clean dist` pada lingkungan kerja ini belum dapat selesai karena pustaka task CopyLibs khusus instalasi NetBeans tidak tersedia di sini. Jalankan Clean and Build di NetBeans yang kamu gunakan.
- Integrasi Tomcat + MySQL belum diuji langsung pada komputer pengguna. Jangan menghapus database atau menjalankan generator dummy ulang.
