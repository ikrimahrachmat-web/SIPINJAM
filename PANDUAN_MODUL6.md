# Implementasi Modul 6 PBO pada SiPinjamRuang

Implementasi ini menerapkan enkapsulasi, getter/setter dengan validasi, inheritance, dan `super` di dalam aplikasi SiPinjamRuang. Perubahan khusus Modul 6 tidak menambah tabel; fitur revisi terkini menambahkan kolom opsional `catatan_admin` jika belum tersedia.

## Perubahan kode

- `src/java/model/Pengguna.java`: kelas induk abstrak dengan atribut `nama` bersifat `private`, getter/setter tervalidasi, dan metode abstrak `getJenisPengguna()`.
- `src/java/model/Mahasiswa.java`: kelas turunan `Pengguna` yang menyimpan ID dan NIM secara `private`; konstruktor menggunakan `super(nama)`.
- `src/java/model/Admin.java`: kelas turunan `Pengguna` untuk akun admin; konstruktor memanggil `super(username)`.
- `src/java/model/PeminjamanRuangan.java`: model peminjaman dengan semua atribut `private`, getter/setter, dan validasi untuk mahasiswa, ruangan, keperluan, kebutuhan komputer, tanggal, rentang jam, dan status.
- `src/java/servlet/LoginServlet.java`: ketika login berhasil, membuat objek `Admin` atau `Mahasiswa` dan menyimpannya di session. Atribut session lama tetap disediakan agar JSP yang sudah ada tetap kompatibel.
- `src/java/servlet/PeminjamanServlet.java`: data formulir divalidasi melalui `PeminjamanRuangan` sebelum pengecekan bentrok dan penyimpanan ke database.
- `src/java/config/Koneksi.java`: JDBC URL tetap mengikuti konfigurasi database aktif dari project asal (`sipinjamruangpsdku`). Pastikan nama ini sesuai database yang berisi tabel dan transaksi kamu.

## Cara membuka dan menguji

1. Ekstrak ZIP, lalu buka folder proyek `SiPinjamRuang` di NetBeans melalui **File > Open Project**.
2. Pastikan MySQL berjalan dan database `sipinjam` yang berisi data sebelumnya masih tersedia. Proyek ini tidak menjalankan perintah untuk menghapus atau mengosongkan tabel.
3. Pastikan server Tomcat 9 sudah terdaftar di NetBeans. Jika belum, tambahkan server melalui **Tools > Servers**.
4. Klik kanan proyek, pilih **Clean and Build**. Jika sukses, pilih **Run**.
5. Uji login mahasiswa/admin dan ajukan peminjaman dengan jam selesai setelah jam mulai. Coba masukkan data kosong atau jam selesai sebelum/sama dengan jam mulai untuk menguji validasi.
6. Tidak perlu menjalankan `DummyDataGenerator.java` lagi. File itu menambahkan 1.000 transaksi setiap kali berhasil dijalankan.

## Catatan dependensi

MySQL Connector/J disertakan di `lib/mysql-connector-j-26.10.0.jar` dan referensi library dibuat relatif terhadap folder proyek. Project properties menggunakan source/target Java 17 agar kompatibel dengan Tomcat 9 dan JDK modern. Panduan fitur terbaru ada di `PANDUAN_REVISI_10_POIN.md`.
