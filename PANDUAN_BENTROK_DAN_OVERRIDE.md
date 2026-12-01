# Tambahan perbaikan: detail bentrok dan konfirmasi mendahului prioritas

## 1. Detail bentrok jadwal kuliah tetap di dashboard admin
- Daftar pengajuan memuat peringatan hanya jika tanggal pengajuan jatuh pada hari yang memiliki jadwal tetap di ruangan yang sama dan waktu pengajuan tumpang tindih dengan waktu kuliah tetap.
- Detail yang ditampilkan: mata kuliah/kegiatan kuliah, kelas, hari, jam, dan ruangan.
- Jika nama kegiatan memuat `Pengganti` atau `Kelas Diliburkan`, dashboard menandai bahwa penanda pengecualian ada dan tetap meminta admin memverifikasi keterangannya.
- Slot yang hanya bersentuhan pada batas waktu (misalnya kelas berakhir 09.15 dan pengajuan mulai 09.15) tidak dianggap bentrok.
- Jadwal tetap dibaca sekali per permintaan halaman; setiap baris diperiksa menggunakan daftar yang sudah dibaca.

## 2. Konfirmasi dua langkah untuk keputusan admin
- Tombol Setujui/Tolak membuka modal `Apakah Anda yakin?` sebelum mengirim keputusan.
- Pengajuan prioritas teratas: checkbox konfirmasi wajib; catatan keputusan tetap opsional.
- Pengajuan bukan prioritas teratas: modal memperingatkan bahwa tindakan mendahului antrean; checkbox konfirmasi dan alasan wajib.
- Antrean global dihitung ulang di backend di bawah lock, sehingga status/urutan terbaru yang dipakai, bukan sekadar badge dari browser.
- Backend menolak POST tanpa konfirmasi, dan menolak override tanpa flag override serta alasan yang tidak kosong.
- Alasan disimpan pada `catatan_admin`, tampil sebagai catatan pada daftar admin, dan pesan hasil menyebutkan bahwa keputusan menggunakan pengecualian prioritas.
- Pengecualian prioritas tidak melewati pemeriksaan bentrok dengan peminjaman lain yang sudah disetujui.

## 3. Pengujian
- Java source dikompilasi dengan JDK 21 menggunakan target source/bytecode 17.
- Tes unit sederhana untuk `JadwalBentrok`: bentrok slot penuh menghasilkan satu hasil; waktu mulai tepat di saat kelas berakhir tidak dianggap bentrok.
- Build Ant penuh belum dapat dijalankan pada lingkungan pengujian ini karena properti NetBeans `libs.CopyLibs.classpath` belum dikonfigurasi. Buka project di NetBeans, lalu Clean and Build di lingkungan pengguna.
- Uji akhir tetap perlu dilakukan pada Tomcat dan database MySQL milik pengguna.
