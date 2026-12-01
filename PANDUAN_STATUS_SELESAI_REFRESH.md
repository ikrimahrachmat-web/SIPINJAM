# Status otomatis Selesai dan perbaikan Refresh

## Mekanisme status otomatis

- Booking yang berstatus `Approved` akan diubah menjadi `Selesai` setelah tanggal dan waktu akhir terlewati.
- Pemeriksaan waktu memakai zona `Asia/Jakarta` (WIB).
- Pembaruan dijalankan ketika homepage, dashboard admin, atau dashboard mahasiswa dibuka, dan sebelum pengajuan/cancel mahasiswa atau keputusan admin diproses.
- Status `Selesai` tidak lagi dianggap sebagai booking aktif pada pengecekan bentrok dengan peminjaman mahasiswa lain.
- Tidak ada migrasi tabel baru yang diperlukan; kolom status pada skema project sudah mengenal `Selesai`.

### Batasan mekanisme

Pembaruan bersifat request-driven, bukan scheduler background. Jika aplikasi tidak menerima request sama sekali ketika waktu penggunaan berakhir, nilai database akan diperbarui ketika request berikutnya masuk (misalnya refresh halaman, pengajuan baru, atau tindakan admin).

## Tombol Refresh mahasiswa

Tombol Refresh kini melakukan navigasi GET baru ke `dashboard-mahasiswa.jsp`, membawa nilai filter yang sedang dipilih dan parameter `_refresh` unik. Halaman memasang header anti-cache dan menjalankan query database kembali.

## Cara memasang

1. Cadangkan project lama.
2. Ekstrak ZIP ke folder baru.
3. Buka di NetBeans folder yang berisi `build.xml` dan `nbproject`.
4. Pastikan `src/java/config/Koneksi.java` mengarah ke database aktif yang benar.
5. Jalankan Clean and Build, lalu Run.
6. Jangan impor ulang SQL atau menjalankan `DummyDataGenerator.java`.

## Uji

Setelah aplikasi dibuka, periksa pengajuan Approved yang waktu akhirnya telah lewat. Jalankan query:

```sql
SELECT id_peminjaman, tanggal, jam_selesai, status
FROM peminjaman_ruangan
WHERE status IN ('Approved', 'Selesai')
ORDER BY tanggal DESC, jam_selesai DESC;
```

Booking yang tanggal/jam akhirnya telah lewat seharusnya berstatus `Selesai`. Buat juga satu pengajuan baru di browser, klik Refresh pada dashboard mahasiswa, lalu pastikan daftar membaca nilai terbaru.
