# Penyelarasan Model Java dengan Diagram Objek UML

Perubahan ini hanya melengkapi lapisan model Java. Alur JSP/Servlet, aturan prioritas persetujuan, pengecekan bentrok, proses login, dan skema/data database tidak diubah.

## Model yang tersedia

- `KelasMahasiswa`: `idKelas`, `namaKelas`.
- `Ruangan`: `idRuangan`, `namaRuangan`, `kapasitas`.
- `Mahasiswa`: `idMahasiswa`, `nim`, `nama` (diwarisi dari `Pengguna`), `password`, `idKelas`.
- `Admin`: `idAdmin`, `username`, `password`.
- `JadwalKuliah`: `idJadwal`, `idKelas`, `idRuangan`, `mataKuliah`, `hari`, `jamMulai`, `jamSelesai`.
- `PeminjamanRuangan`: `idPeminjaman`, `idMahasiswa`, `idRuangan`, `idAdmin`, `tanggal`, `jamMulai`, `jamSelesai`, `keperluan`, `butuhKomputer`, `status`, `createdAt`, `alasanPenolakan`.

`Admin` dan `Mahasiswa` tetap mewarisi `Pengguna`. Konstruktor yang sebelumnya dipakai aplikasi tetap tersedia untuk menjaga kompatibilitas.

## Contoh objek diagram

Jalankan `model.UjiKesesuaianObjekUML` untuk membuat contoh `kelasA`, `labKom`, `mhs1`, `admin1`, `jadwalPBO`, `peminjaman1`, dan `peminjaman2`. Kelas uji ini hanya demonstrasi dan tidak dipanggil oleh aplikasi web.

## Catatan keamanan dan nilai data

- Password pada model bersifat opsional. Password tidak disalin ke objek session setelah autentikasi agar tidak disimpan lebih lama dari yang diperlukan.
- ID `0` pada `idPeminjaman` berarti transaksi belum memiliki ID database; ID `0` pada `idAdmin` berarti admin belum dipetakan ke objek.
- Status `DISETUJUI` dan `DITOLAK` dari notasi diagram diterima sebagai alias, lalu dinormalisasi ke nilai status aplikasi `Approved` dan `Rejected`. Status aplikasi yang sudah ada tetap dipertahankan.
- `createdAt` menggunakan `LocalDateTime`; tanggal dan jam peminjaman tetap menggunakan `LocalDate` dan `LocalTime`.
