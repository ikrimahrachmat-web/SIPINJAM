
package model;

import java.time.LocalDate;
import java.time.LocalTime;

public class UjiModelModul6 {
    public static void main(String[] args) {
        System.out.println("=== PENGUJIAN MODUL 6 ===");

        // 1. Tes inheritance dan super
        Pengguna admin = new Admin("admin_psdku");
        Pengguna mahasiswa =
                new Mahasiswa(1, "L0325001", "Mahasiswa Demo");

        System.out.println("Jenis: " + admin.getJenisPengguna());
        System.out.println("Nama: " + admin.getNama());

        System.out.println("Jenis: " + mahasiswa.getJenisPengguna());
        System.out.println("Nama: " + mahasiswa.getNama());

        // 2. Tes pembuatan objek peminjaman yang valid
        PeminjamanRuangan pinjaman = new PeminjamanRuangan(
                1,
                "RUANG-17",
                "Kegiatan organisasi",
                "Tidak",
                LocalDate.of(2026, 10, 27),
                LocalTime.of(9, 0),
                LocalTime.of(10, 0)
        );

        System.out.println("Keperluan: " + pinjaman.getKeperluan());
        System.out.println("Status: " + pinjaman.getStatus());

        // 3. Tes penolakan jam yang tidak valid
        try {
            new PeminjamanRuangan(
                    1,
                    "RUANG-17",
                    "Tes validasi",
                    "Tidak",
                    LocalDate.of(2026, 10, 27),
                    LocalTime.of(16, 25),
                    LocalTime.of(9, 15)
            );

            System.out.println("GAGAL: jam tidak valid diterima.");
        } catch (IllegalArgumentException e) {
            System.out.println("Validasi berhasil: " + e.getMessage());
        }
    }
}
