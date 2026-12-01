# Catatan Revisi Tahap 3 — Query Bentrok dan Antrean Prioritas

## Ruang lingkup

Perubahan dibatasi pada jalur dashboard admin dan persetujuan produksi. Tidak ada perubahan skema database, UI, algoritma akademik, atau aturan prioritas.

## Perubahan

1. `dashboard-admin.jsp` tidak lagi memanggil `JadwalBentrok.ambilSemua(conn)`. Setiap pengajuan pada halaman (maksimal 50 baris sesuai pagination) meminta kandidat bentrok menggunakan `JadwalBentrok.cariBentrokTerbatas(...)`. Query menyaring ruangan, hari, dan irisan waktu di MySQL, serta membatasi hasil contoh hingga 50 baris per pengajuan.
2. `PrioritasPeminjamanService.cariIdTeratasProduksi(Connection)` menambahkan jalur produksi berbasis SQL. Empat pencarian bertingkat memilih kandidat terbaik berdasarkan urutan: komputer Ya/non-NULL, Ya/NULL, Tidak/non-NULL, Tidak/NULL. Setiap pencarian menggunakan `LIMIT 1` dan berhenti setelah menemukan kandidat, sehingga tidak membuat `ArrayList` berisi seluruh antrean.
3. `ApprovalServlet` dan badge prioritas dashboard menggunakan method produksi yang sama.
4. `ambilAntrean`, `cariTeratas`, `pilihTeratas`, Greedy, dan Brute Force tetap dipertahankan untuk pembelajaran dan benchmark.

## Dampak OOP dan performa

- **Encapsulation:** detail SQL produksi dipusatkan di `PrioritasPeminjamanService`.
- **Collection Framework:** koleksi penuh tetap ada pada jalur algoritma akademik, tetapi tidak dipakai untuk memilih satu kandidat pada jalur approval produksi.
- **Try-with-Resources:** statement dan result set query baru ditutup otomatis.
- **Indeks:** empat query terarah dirancang agar dapat menggunakan `idx_pr_status_queue(status, butuh_komputer, created_at, id_peminjaman)`. Umumnya hanya query tingkat pertama yang dibutuhkan; seluruh empat query hanya dijalankan bila tiap tingkat sebelumnya kosong. Penggunaan indeks aktual tetap harus dikonfirmasi dengan `EXPLAIN ANALYZE` pada data Pending yang nyata.
- **Bentrok:** dashboard memproses kandidat interval dari SQL dan tidak lagi memuat tabel jadwal penuh ke heap. Hasil bentrok pada satu pengajuan dibatasi maksimal 50 contoh.

## Yang belum dapat diklaim

Belum ada benchmark aktual di MySQL pengguna setelah perubahan. Snapshot yang terakhir dikirim memperlihatkan nol baris berstatus Pending, sehingga belum dapat membuktikan kinerja query antrean saat satu juta baris Pending. Pengujian runtime Tomcat juga belum dilakukan di lingkungan pengguna.

## Pengujian setelah ZIP dipasang

1. Jalankan Clean and Build di NetBeans.
2. Pada dashboard admin, buka pengajuan yang memiliki bentrok jadwal. Pastikan nama mata kuliah, kelas, hari, jam, dan ruangan tetap muncul.
3. Pastikan tidak ada lagi pemanggilan `JadwalBentrok.ambilSemua(conn)` pada `dashboard-admin.jsp`.
4. Uji persetujuan dan penolakan pengajuan teratas maupun bukan teratas; konfirmasi dan alasan override harus tetap mengikuti perilaku UI sebelumnya.
5. Uji prioritas dengan data yang mengandung keempat kategori timestamp, termasuk `created_at IS NULL`, dan bandingkan ID terpilih dengan Greedy/Brute Force pada dataset uji yang sama.
6. Gunakan `EXPLAIN ANALYZE` untuk query produksi pada database dengan baris Pending.

## Database

Tidak ada `CREATE INDEX`, `ALTER TABLE`, `UPDATE`, atau `DELETE` yang dijalankan maupun ditambahkan pada revisi ini. Indeks yang diperiksa sudah tersedia di database benchmark.
