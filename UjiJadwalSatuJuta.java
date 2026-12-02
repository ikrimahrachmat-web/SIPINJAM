package service;

import config.Koneksi;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.time.LocalTime;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

/**
 * Benchmark pembacaan 1 juta baris dan pencarian bentrok Brute Force vs Greedy.
 * Jalankan setelah Koneksi.java diarahkan ke database sipinjamruang_benchmark.
 */
public final class UjiJadwalSatuJuta {
    private static final String RUANGAN_UJI = "LAB-KOMP";
    private static final int JUMLAH_TARGET = 1_000_000;
    private static final int JUMLAH_PEMANASAN = 2;
    private static final int JUMLAH_ULANG = 5;

    private UjiJadwalSatuJuta() { }

    public static void main(String[] args) {
        System.out.println("=== BENCHMARK SIPINJAMRUANG: 1 JUTA DATA ===");
        System.out.println("Java                  : " + System.getProperty("java.version"));
        System.out.println("Heap maksimum         : "
                + (Runtime.getRuntime().maxMemory() / (1024 * 1024)) + " MB");

        try (Connection conn = Koneksi.getConnection()) {
            if (conn == null) {
                System.err.println("Koneksi gagal. Periksa URL, USER, PASS di Koneksi.java dan MySQL.");
                return;
            }
            System.out.println("Database              : " + conn.getCatalog());
            System.out.println("MySQL                 : " + conn.getMetaData().getDatabaseProductVersion());

            if (!"sipinjamruang_benchmark".equalsIgnoreCase(conn.getCatalog())) {
                System.err.println("DIBATALKAN: koneksi bukan ke sipinjamruang_benchmark. "
                        + "Jangan jalankan benchmark pada database operasional.");
                return;
            }

            Date tanggalUji = ambilTanggalUji(conn);
            if (tanggalUji == null) {
                System.err.println("Data peminjaman kosong. Jalankan 01_seed_1_juta.sql terlebih dahulu.");
                return;
            }
            if (!"Senin".equalsIgnoreCase(config.JadwalBentrok.namaHari(
                    tanggalUji.toLocalDate().getDayOfWeek()))) {
                System.err.println("Tanggal uji bukan Senin: " + tanggalUji);
                return;
            }

            System.out.println("Tanggal real-time uji : " + tanggalUji);
            System.out.println("Ruangan               : " + RUANGAN_UJI);
            System.out.println("Pengulangan terukur   : " + JUMLAH_ULANG + " (setelah "
                    + JUMLAH_PEMANASAN + " pemanasan)");
            System.out.println();

            long mulaiAmbil = System.nanoTime();
            List<KonflikRuanganService.SlotWaktu> tetap =
                    KonflikRuanganService.ambilJadwalTetap(conn, RUANGAN_UJI, "Senin");
            long waktuAmbilTetap = (System.nanoTime() - mulaiAmbil) / 1_000_000L;
            tampilkanDataset("JADWAL TETAP", tetap.size(), waktuAmbilTetap);
            if (tetap.size() != JUMLAH_TARGET) {
                System.err.println("Jumlah jadwal tidak sama dengan target 1.000.000. Periksa hasil seed.");
                return;
            }

            jalankanSkenario("JADWAL TETAP", tetap);
            tetap = null;
            System.gc();

            mulaiAmbil = System.nanoTime();
            List<KonflikRuanganService.SlotWaktu> realtime =
                    KonflikRuanganService.ambilPeminjamanDisetujui(
                            conn, RUANGAN_UJI, tanggalUji, -1);
            long waktuAmbilRealtime = (System.nanoTime() - mulaiAmbil) / 1_000_000L;
            tampilkanDataset("PEMINJAMAN REAL-TIME APPROVED", realtime.size(), waktuAmbilRealtime);
            if (realtime.size() != JUMLAH_TARGET) {
                System.err.println("Jumlah peminjaman Approved tidak sama dengan target 1.000.000. "
                        + "Periksa hasil seed.");
                return;
            }

            jalankanSkenario("PEMINJAMAN REAL-TIME", realtime);
            System.out.println("=== BENCHMARK SELESAI ===");

        } catch (Exception ex) {
            System.err.println("Benchmark gagal: " + ex.getMessage());
            ex.printStackTrace();
        }
    }

    private static Date ambilTanggalUji(Connection conn) throws Exception {
        try (PreparedStatement ps = conn.prepareStatement(
                "SELECT MIN(tanggal) AS tanggal_uji FROM peminjaman_ruangan");
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getDate("tanggal_uji") : null;
        }
    }

    private static void tampilkanDataset(String nama, int jumlah, long fetchMs) {
        System.out.println("=== " + nama + " ===");
        System.out.println("Baris cocok terbaca   : " + jumlah);
        System.out.println("Waktu query + load   : " + fetchMs + " ms");
    }

    private static void jalankanSkenario(String label,
            List<KonflikRuanganService.SlotWaktu> data) {
        ujiKasus(label, "TANPA BENTROK (SEBELUM DATA)", data,
                LocalTime.of(5, 0), LocalTime.of(5, 30));
        ujiKasus(label, "BENTROK AWAL", data,
                LocalTime.of(6, 0), LocalTime.of(6, 30));
        ujiKasus(label, "BENTROK MENDEKATI AKHIR", data,
                LocalTime.of(20, 58), LocalTime.of(21, 15));
    }

    private static void ujiKasus(String label, String namaKasus,
            List<KonflikRuanganService.SlotWaktu> data,
            LocalTime mulai, LocalTime selesai) {
        System.out.println("\n-- " + label + " | " + namaKasus + " | " + mulai + "-" + selesai + " --");
        List<Integer> idsBruteForce = null;
        List<Integer> idsGreedy = null;

        for (Algoritma mode : new Algoritma[]{Algoritma.BRUTE_FORCE, Algoritma.GREEDY}) {
            for (int i = 0; i < JUMLAH_PEMANASAN; i++) {
                KonflikRuanganService.cariBentrok(data, mulai, selesai,
                        KonflikRuanganService.SlotWaktu::getJamMulai,
                        KonflikRuanganService.SlotWaktu::getJamSelesai, mode);
            }

            List<Double> durasiMs = new ArrayList<>();
            int diperiksa = 0;
            List<Integer> idsTerakhir = Collections.emptyList();
            for (int i = 0; i < JUMLAH_ULANG; i++) {
                HasilPencarian<List<KonflikRuanganService.SlotWaktu>> hasil =
                        KonflikRuanganService.cariBentrok(data, mulai, selesai,
                                KonflikRuanganService.SlotWaktu::getJamMulai,
                                KonflikRuanganService.SlotWaktu::getJamSelesai, mode);
                durasiMs.add(hasil.getDurasiMillis());
                diperiksa = hasil.getJumlahDiperiksa();
                idsTerakhir = ambilId(hasil.getHasil());
            }
            Collections.sort(durasiMs);
            double medianMs = durasiMs.get(durasiMs.size() / 2);

            if (mode == Algoritma.BRUTE_FORCE) idsBruteForce = idsTerakhir;
            else idsGreedy = idsTerakhir;

            System.out.printf(java.util.Locale.ROOT,
                    "%s | median algoritma: %.3f ms | slot diperiksa: %,d | bentrok: %,d%n",
                    mode, medianMs, diperiksa, idsTerakhir.size());
        }

        boolean hasilSama = idsBruteForce != null && idsBruteForce.equals(idsGreedy);
        System.out.println("Validasi hasil kedua algoritma: " + (hasilSama ? "SAMA" : "BERBEDA - PERIKSA KODE"));
    }

    private static List<Integer> ambilId(List<KonflikRuanganService.SlotWaktu> hasil) {
        List<Integer> ids = new ArrayList<>(hasil.size());
        for (KonflikRuanganService.SlotWaktu slot : hasil) ids.add(slot.getId());
        return ids;
    }
}
