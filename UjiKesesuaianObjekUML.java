package model;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;

/**
 * Contoh uji objek untuk mencocokkan instance yang ditampilkan pada diagram UML.
 * Kelas ini hanya untuk pengujian/demonstrasi dan tidak dipanggil oleh alur web.
 */
public class UjiKesesuaianObjekUML {
    public static void main(String[] args) {
        KelasMahasiswa kelasA = new KelasMahasiswa(2, "A Informatika - 2025");
        Ruangan labKom = new Ruangan("R01", "LAB KOMPUTER", 40);
        Mahasiswa mhs1 = new Mahasiswa(1, "L0325XXX", "Nama Mahasiswa", null, 2);
        Admin admin1 = new Admin(1, "admin1", null);

        JadwalKuliah jadwalPBO = new JadwalKuliah(
                101, 2, "R01", "Pemrograman Berorientasi Objek", "Kamis",
                LocalTime.of(9, 0), LocalTime.of(11, 30));

        PeminjamanRuangan peminjaman1 = new PeminjamanRuangan(
                5001, 1, "R01", 1, LocalDate.of(2026, 10, 1),
                LocalTime.of(9, 0), LocalTime.of(11, 30),
                "Perkuliahan PBO", "Ya", "DISETUJUI",
                LocalDateTime.of(2026, 9, 30, 21, 6, 44), null);

        PeminjamanRuangan peminjaman2 = new PeminjamanRuangan(
                5002, 1, "R01", 1, LocalDate.of(2026, 10, 1),
                LocalTime.of(7, 45), LocalTime.of(10, 0),
                "Pengganti Metode Numerik", "Tidak", "DITOLAK",
                LocalDateTime.of(2026, 9, 30, 21, 8, 5),
                "Contoh alasan penolakan");

        System.out.println("Objek UML berhasil dibuat:");
        System.out.println(kelasA.getNamaKelas());
        System.out.println(labKom.getNamaRuangan() + " - kapasitas " + labKom.getKapasitas());
        System.out.println(mhs1.getNim() + " - kelas " + mhs1.getIdKelas());
        System.out.println(admin1.getUsername() + " - ID " + admin1.getIdAdmin());
        System.out.println(jadwalPBO.getMataKuliah() + " - " + jadwalPBO.getHari());
        System.out.println("Transaksi " + peminjaman1.getIdPeminjaman()
                + " - " + peminjaman1.getStatus());
        System.out.println("Transaksi " + peminjaman2.getIdPeminjaman()
                + " - " + peminjaman2.getStatus());
    }
}
