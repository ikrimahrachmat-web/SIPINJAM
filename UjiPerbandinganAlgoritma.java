package service;

import java.time.LocalDateTime;
import java.time.LocalTime;
import java.util.ArrayList;
import java.util.List;

/** Uji mandiri algoritma dengan data sintetis; tidak membutuhkan koneksi database. */
public final class UjiPerbandinganAlgoritma {
    private UjiPerbandinganAlgoritma() { }

    public static void main(String[] args) {
        ujiDeteksiBentrok();
        ujiPrioritasAntrean();
        System.out.println("Semua uji perbandingan algoritma berhasil.");
    }

    private static void ujiDeteksiBentrok() {
        List<KonflikRuanganService.SlotWaktu> slots = new ArrayList<>();
        LocalTime awal = LocalTime.of(6, 0);
        for (int i = 0; i < 180; i++) {
            LocalTime mulai = awal.plusMinutes(i * 5L);
            LocalTime selesai = mulai.plusMinutes(4);
            slots.add(new KonflikRuanganService.SlotWaktu(i + 1,
                    "Slot " + (i + 1), mulai, selesai));
        }

        var brute = KonflikRuanganService.cariBentrok(slots,
                LocalTime.of(8, 0), LocalTime.of(8, 30),
                KonflikRuanganService.SlotWaktu::getJamMulai,
                KonflikRuanganService.SlotWaktu::getJamSelesai, Algoritma.BRUTE_FORCE);
        var greedy = KonflikRuanganService.cariBentrok(slots,
                LocalTime.of(8, 0), LocalTime.of(8, 30),
                KonflikRuanganService.SlotWaktu::getJamMulai,
                KonflikRuanganService.SlotWaktu::getJamSelesai, Algoritma.GREEDY);

        if (!idBentrok(brute.getHasil()).equals(idBentrok(greedy.getHasil()))) {
            throw new IllegalStateException("Hasil deteksi bentrok kedua algoritma berbeda.");
        }
        System.out.println("Deteksi bentrok: hasil sama; brute force memeriksa "
                + brute.getJumlahDiperiksa() + "/" + brute.getJumlahData()
                + " slot, greedy memeriksa " + greedy.getJumlahDiperiksa() + "/"
                + greedy.getJumlahData() + " slot.");
        System.out.println("Durasi (ms): brute force=" + brute.getDurasiMillis()
                + ", greedy=" + greedy.getDurasiMillis());
    }

    private static List<Integer> idBentrok(List<KonflikRuanganService.SlotWaktu> slots) {
        List<Integer> ids = new ArrayList<>();
        for (KonflikRuanganService.SlotWaktu slot : slots) ids.add(slot.getId());
        return ids;
    }

    private static void ujiPrioritasAntrean() {
        List<PrioritasPeminjamanService.PengajuanAntrean> antrean = new ArrayList<>();
        LocalDateTime waktuAwal = LocalDateTime.of(2026, 1, 1, 8, 0);
        for (int i = 1; i <= 300; i++) {
            antrean.add(new PrioritasPeminjamanService.PengajuanAntrean(
                    i, i % 4 == 0, waktuAwal.plusMinutes(300L - i)));
        }
        // Tambahkan data untuk menguji NULL timestamp dan tie-break ID terkecil.
        antrean.add(new PrioritasPeminjamanService.PengajuanAntrean(301, true, null));
        antrean.add(new PrioritasPeminjamanService.PengajuanAntrean(302, true, waktuAwal));
        antrean.add(new PrioritasPeminjamanService.PengajuanAntrean(303, true, waktuAwal));

        var brute = PrioritasPeminjamanService.pilihTeratas(antrean, Algoritma.BRUTE_FORCE);
        var greedy = PrioritasPeminjamanService.pilihTeratas(antrean, Algoritma.GREEDY);
        if (!java.util.Objects.equals(brute.getIdTerpilih(), greedy.getIdTerpilih())) {
            throw new IllegalStateException("Hasil prioritas antrean kedua algoritma berbeda.");
        }
        System.out.println("Prioritas antrean: hasil sama (ID terpilih=" + brute.getIdTerpilih()
                + "); brute force melakukan " + brute.getJumlahPerbandingan()
                + " perbandingan, greedy melakukan " + greedy.getJumlahPerbandingan() + ".");
        System.out.println("Durasi (ms): brute force=" + brute.getDurasiMillis()
                + ", greedy=" + greedy.getDurasiMillis());
    }
}
