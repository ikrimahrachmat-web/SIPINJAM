# Catatan Revisi Tahap 1 — Dashboard Mahasiswa

## Ruang lingkup

Perubahan pada tahap ini dibatasi pada `web/dashboard-mahasiswa.jsp`. Tidak ada perubahan pada skema database, prioritas persetujuan, servlet pengajuan/pembatalan, Greedy/Brute Force, dashboard admin, maupun homepage.

## Perubahan

1. **Pagination server-side 20 data per halaman**
   - Parameter halaman `myPage` divalidasi sebagai bilangan bulat positif.
   - Jumlah hasil dihitung dengan `SELECT COUNT(*)`.
   - Data yang dikirim ke browser dibatasi dengan `LIMIT ? OFFSET ?`.
   - Jika nomor halaman melebihi jumlah halaman, halaman otomatis diarahkan ke halaman terakhir yang valid.
   - Navigasi sebelumnya/berikutnya mempertahankan seluruh filter dan urutan yang dipilih.

2. **Pembatasan akses berdasarkan akun yang login**
   - Kondisi `p.id_mahasiswa = ?` selalu dipakai dan nilainya berasal dari `session.id_mahasiswa`.
   - Parameter lama `myScope=all` tidak lagi memengaruhi query.
   - Pilihan UI untuk menampilkan pengajuan mahasiswa lain dihapus.
   - Endpoint pembatalan tetap memverifikasi kepemilikan dan status `Pending` di `PeminjamanServlet`.

3. **Filter dan proyeksi SQL**
   - Filter status, ruangan, tanggal pengajuan, dan tanggal penggunaan tetap tersedia di SQL.
   - Filter `created_at` menggunakan batas bawah inklusif dan batas atas eksklusif hari berikutnya; kolom tidak lagi dibungkus fungsi `DATE()`.
   - Query daftar memilih kolom yang dipakai tampilan, bukan `SELECT p.*`.
   - Query COUNT menggunakan tabel transaksi saja karena seluruh filter berasal dari `peminjaman_ruangan`.

4. **Resource management**
   - `Connection`, `PreparedStatement`, dan `ResultSet` tetap dikelola dengan try-with-resources.
   - Kegagalan pemuatan dicatat ke log aplikasi dan pesan umum ditampilkan ke pengguna.

## Konsep Java/OOP yang digunakan

- **Collection Framework:** `List<String>` menyimpan parameter filter dinamis.
- **StringBuilder:** merangkai klausa `WHERE` dan query secara bertahap.
- **Exception Handling:** menangani parameter halaman/tanggal tidak valid dan kegagalan database.
- **Try-with-Resources:** menutup koneksi, statement, dan result set secara otomatis.
- **Encapsulation:** helper privat di JSP untuk validasi tanggal dan pembuatan URL pagination.

Tahap ini tidak menambahkan inheritance, interface, polymorphism, atau multithreading karena tidak memberikan manfaat langsung untuk perubahan pagination ini.

## Pengujian yang perlu dilakukan pada lingkungan Tomcat/MySQL

1. Login sebagai mahasiswa A dan pastikan daftar hanya berisi transaksi dengan `id_mahasiswa` milik A.
2. Coba URL dengan `myScope=all`; hasil tetap hanya transaksi milik A.
3. Uji pagination dengan akun uji yang memiliki lebih dari 20 pengajuan. Halaman pertama menampilkan maksimal 20 baris; halaman berikutnya menampilkan sisanya.
4. Uji `myPage=0`, `myPage=-5`, teks nonangka, dan nomor halaman yang melebihi jumlah halaman.
5. Uji seluruh filter status, ruangan, tanggal dibuat, tanggal penggunaan, serta lima pilihan sorting yang tersedia.
6. Pastikan filter tetap terpasang ketika menekan Sebelumnya/Berikutnya dan Reset filter mengembalikan halaman pertama.
7. Pastikan tombol Batal hanya muncul untuk pengajuan milik akun aktif yang masih `Pending`; verifikasi juga bahwa `PeminjamanServlet` tetap menolak pembatalan transaksi milik mahasiswa lain.
8. Uji Refresh dan mekanisme perubahan status `Approved` menjadi `Selesai` seperti sebelumnya.

## Catatan hasil validasi

- Semua source Java pada `src/java` berhasil dikompilasi menggunakan JDK 21 dengan source/target 17.
- Blok Java JSP diterjemahkan untuk pemeriksaan sintaks dan berhasil dikompilasi terhadap Servlet/JSP API yang tersedia.
- Build Ant NetBeans penuh belum dapat dijalankan di lingkungan ini karena properti `libs.CopyLibs.classpath` dari instalasi NetBeans tidak tersedia. Pengujian runtime Tomcat dan query terhadap database MySQL lokal pengguna belum dilakukan.
- Tidak ada perubahan database atau indeks yang diterapkan.
