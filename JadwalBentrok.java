package config;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Time;
import java.sql.Date;
import java.time.DayOfWeek;
import java.time.LocalTime;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Map;
import java.util.HashMap;
import java.util.Comparator;
import java.util.Locale;
import service.Algoritma;
import service.KonflikRuanganService;
import service.HasilPencarian;

/** Utilitas query dan presentasi jadwal bentrok. Jalur web menggunakan kandidat interval terbatas. */
public final class JadwalBentrok {
    private JadwalBentrok() { }

    public static final class JadwalTetap {
        private final String idRuangan;
        private final String namaRuangan;
        private final String mataKuliah;
        private final String namaKelas;
        private final String hari;
        private final LocalTime jamMulai;
        private final LocalTime jamSelesai;

        public JadwalTetap(String idRuangan, String namaRuangan, String mataKuliah,
                String namaKelas, String hari, LocalTime jamMulai, LocalTime jamSelesai) {
            this.idRuangan = idRuangan;
            this.namaRuangan = namaRuangan;
            this.mataKuliah = mataKuliah;
            this.namaKelas = namaKelas;
            this.hari = hari;
            this.jamMulai = jamMulai;
            this.jamSelesai = jamSelesai;
        }
        public String getIdRuangan() { return idRuangan; }
        public String getNamaRuangan() { return namaRuangan; }
        public String getMataKuliah() { return mataKuliah; }
        public String getNamaKelas() { return namaKelas; }
        public String getHari() { return hari; }
        public LocalTime getJamMulai() { return jamMulai; }
        public LocalTime getJamSelesai() { return jamSelesai; }
        public String getJamMulaiTampil() { return formatTime(jamMulai); }
        public String getJamSelesaiTampil() { return formatTime(jamSelesai); }
    }

    /** Data minimum pengajuan yang diperlukan untuk pemeriksaan bentrok batch. */
    public static final class PermintaanBentrok {
        private final int idPeminjaman;
        private final String idRuangan;
        private final Date tanggal;
        private final Time jamMulai;
        private final Time jamSelesai;

        public PermintaanBentrok(int idPeminjaman, String idRuangan, Date tanggal,
                Time jamMulai, Time jamSelesai) {
            this.idPeminjaman = idPeminjaman;
            this.idRuangan = idRuangan;
            this.tanggal = tanggal;
            this.jamMulai = jamMulai;
            this.jamSelesai = jamSelesai;
        }
        public int getIdPeminjaman() { return idPeminjaman; }
        public String getIdRuangan() { return idRuangan; }
        public Date getTanggal() { return tanggal; }
        public Time getJamMulai() { return jamMulai; }
        public Time getJamSelesai() { return jamSelesai; }
    }

    /** Maksimal contoh bentrok yang ditampilkan beserta penanda hasil tambahan. */
    public static final class HasilBentrokTerbatas {
        private final List<JadwalTetap> jadwal;
        private final boolean adaLainnya;

        public HasilBentrokTerbatas(List<JadwalTetap> jadwal, boolean adaLainnya) {
            this.jadwal = jadwal == null ? Collections.<JadwalTetap>emptyList()
                    : Collections.unmodifiableList(new ArrayList<JadwalTetap>(jadwal));
            this.adaLainnya = adaLainnya;
        }
        public List<JadwalTetap> getJadwal() { return jadwal; }
        public boolean isAdaLainnya() { return adaLainnya; }
    }

    /**
     * Mengambil contoh bentrok untuk satu halaman dashboard dalam satu round-trip SQL.
     * Setiap permintaan memakai subquery ber-LIMIT sendiri sehingga maksimal
     * (batasTampil + 1) jadwal dibaca per pengajuan, bukan seluruh jadwal ruangan.
     */
    public static Map<Integer, HasilBentrokTerbatas> cariBentrokTerbatasBatch(
            Connection conn, List<PermintaanBentrok> permintaan, Algoritma algoritma,
            int batasTampil) throws SQLException {
        Map<Integer, HasilBentrokTerbatas> hasil = new HashMap<Integer, HasilBentrokTerbatas>();
        if (conn == null || permintaan == null || permintaan.isEmpty()) return hasil;
        int tampil = Math.max(1, Math.min(batasTampil, 10));
        int ambil = tampil + 1;
        StringBuilder sql = new StringBuilder();
        List<PermintaanBentrok> valid = new ArrayList<PermintaanBentrok>();
        for (PermintaanBentrok item : permintaan) {
            if (item == null || item.getIdPeminjaman() <= 0 || item.getIdRuangan() == null
                    || item.getTanggal() == null || item.getJamMulai() == null
                    || item.getJamSelesai() == null || !item.getJamMulai().before(item.getJamSelesai())) {
                continue;
            }
            if (sql.length() > 0) sql.append(" UNION ALL ");
            sql.append("(SELECT ? AS id_peminjaman, j.id_ruangan, r.nama_ruangan, "
                    + "j.mata_kuliah, k.nama_kelas, j.hari, j.jam_mulai, j.jam_selesai "
                    + "FROM jadwal_kuliah j "
                    + "JOIN ruangan r ON r.id_ruangan = j.id_ruangan "
                    + "JOIN kelas_mahasiswa k ON k.id_kelas = j.id_kelas "
                    + "WHERE j.id_ruangan = ? AND j.hari = ? "
                    + "AND j.jam_mulai < ? AND j.jam_selesai > ? "
                    + "ORDER BY j.jam_mulai ASC, j.id_jadwal ASC LIMIT ?)");
            valid.add(item);
        }
        if (valid.isEmpty()) return hasil;

        Map<Integer, List<JadwalTetap>> kandidatPerPengajuan = new HashMap<Integer, List<JadwalTetap>>();
        try (PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            int index = 1;
            for (PermintaanBentrok item : valid) {
                ps.setInt(index++, item.getIdPeminjaman());
                ps.setString(index++, item.getIdRuangan());
                ps.setString(index++, namaHari(item.getTanggal().toLocalDate().getDayOfWeek()));
                ps.setTime(index++, item.getJamSelesai());
                ps.setTime(index++, item.getJamMulai());
                ps.setInt(index++, ambil);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    int idPeminjaman = rs.getInt("id_peminjaman");
                    List<JadwalTetap> bucket = kandidatPerPengajuan.get(idPeminjaman);
                    if (bucket == null) {
                        bucket = new ArrayList<JadwalTetap>();
                        kandidatPerPengajuan.put(idPeminjaman, bucket);
                    }
                    Time mulai = rs.getTime("jam_mulai");
                    Time selesai = rs.getTime("jam_selesai");
                    bucket.add(new JadwalTetap(rs.getString("id_ruangan"),
                            rs.getString("nama_ruangan"), rs.getString("mata_kuliah"),
                            rs.getString("nama_kelas"), rs.getString("hari"),
                            mulai == null ? null : mulai.toLocalTime(),
                            selesai == null ? null : selesai.toLocalTime()));
                }
            }
        }

        Algoritma mode = algoritma == null ? Algoritma.aktif() : algoritma;
        for (PermintaanBentrok item : valid) {
            List<JadwalTetap> kandidat = kandidatPerPengajuan.get(item.getIdPeminjaman());
            if (kandidat != null && kandidat.size() > 1) {
                // UNION ALL tidak menjamin urutan global setiap cabang; pastikan
                // prasyarat urutan menaik untuk algoritma GREEDY tetap terpenuhi.
                Collections.sort(kandidat, Comparator.comparing(JadwalTetap::getJamMulai,
                        Comparator.nullsLast(Comparator.naturalOrder())));
            }
            if (kandidat == null || kandidat.isEmpty()) {
                hasil.put(item.getIdPeminjaman(), new HasilBentrokTerbatas(
                        Collections.<JadwalTetap>emptyList(), false));
                continue;
            }
            HasilPencarian<List<JadwalTetap>> diperiksa = KonflikRuanganService.cariBentrok(
                    kandidat, item.getJamMulai().toLocalTime(), item.getJamSelesai().toLocalTime(),
                    JadwalTetap::getJamMulai, JadwalTetap::getJamSelesai, mode);
            List<JadwalTetap> semuaBentrok = diperiksa.getHasil();
            boolean adaLainnya = semuaBentrok.size() > tampil;
            List<JadwalTetap> ditampilkan = semuaBentrok.size() > tampil
                    ? new ArrayList<JadwalTetap>(semuaBentrok.subList(0, tampil))
                    : new ArrayList<JadwalTetap>(semuaBentrok);
            hasil.put(item.getIdPeminjaman(), new HasilBentrokTerbatas(ditampilkan, adaLainnya));
        }
        return hasil;
    }

    /**
     * Pembacaan penuh hanya untuk benchmark/diagnostik dataset kecil. Jangan gunakan
     * metode ini dalam request web atau dashboard karena dapat memuat jutaan baris.
     */
    @Deprecated
    public static List<JadwalTetap> ambilSemua(Connection conn) throws SQLException {
        if (conn == null) return Collections.emptyList();
        String sql = "SELECT j.id_ruangan, r.nama_ruangan, j.mata_kuliah, k.nama_kelas, "
                + "j.hari, j.jam_mulai, j.jam_selesai "
                + "FROM jadwal_kuliah j "
                + "JOIN ruangan r ON r.id_ruangan = j.id_ruangan "
                + "JOIN kelas_mahasiswa k ON k.id_kelas = j.id_kelas "
                + "ORDER BY j.hari, j.jam_mulai, j.id_ruangan";
        List<JadwalTetap> list = new ArrayList<>();
        try (PreparedStatement ps = conn.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Time mulai = rs.getTime("jam_mulai");
                Time selesai = rs.getTime("jam_selesai");
                list.add(new JadwalTetap(
                        rs.getString("id_ruangan"), rs.getString("nama_ruangan"),
                        rs.getString("mata_kuliah"), rs.getString("nama_kelas"), rs.getString("hari"),
                        mulai == null ? null : mulai.toLocalTime(),
                        selesai == null ? null : selesai.toLocalTime()));
            }
        }
        return list;
    }

    /**
     * Mengambil hanya jadwal yang benar-benar berpotensi beririsan dengan interval
     * pengajuan. Hasil dibatasi agar satu juta baris jadwal tidak pernah dimuat ke heap.
     */
    public static List<JadwalTetap> ambilKandidatBentrok(Connection conn,
            String idRuangan, Date tanggal, Time jamMulai, Time jamSelesai,
            int batasHasil) throws SQLException {
        if (conn == null || idRuangan == null || tanggal == null
                || jamMulai == null || jamSelesai == null
                || !jamMulai.before(jamSelesai)) {
            return Collections.emptyList();
        }
        int limit = Math.max(1, Math.min(batasHasil, 50));
        String hari = namaHari(tanggal.toLocalDate().getDayOfWeek());
        String sql = "SELECT j.id_ruangan, r.nama_ruangan, j.mata_kuliah, k.nama_kelas, "
                + "j.hari, j.jam_mulai, j.jam_selesai "
                + "FROM jadwal_kuliah j "
                + "JOIN ruangan r ON r.id_ruangan = j.id_ruangan "
                + "JOIN kelas_mahasiswa k ON k.id_kelas = j.id_kelas "
                + "WHERE j.id_ruangan = ? AND j.hari = ? "
                + "AND j.jam_mulai < ? AND j.jam_selesai > ? "
                + "ORDER BY j.jam_mulai ASC, j.id_ruangan ASC LIMIT ?";
        List<JadwalTetap> list = new ArrayList<>();
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, idRuangan);
            ps.setString(2, hari);
            ps.setTime(3, jamSelesai);
            ps.setTime(4, jamMulai);
            ps.setInt(5, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Time mulai = rs.getTime("jam_mulai");
                    Time selesai = rs.getTime("jam_selesai");
                    list.add(new JadwalTetap(
                            rs.getString("id_ruangan"), rs.getString("nama_ruangan"),
                            rs.getString("mata_kuliah"), rs.getString("nama_kelas"), rs.getString("hari"),
                            mulai == null ? null : mulai.toLocalTime(),
                            selesai == null ? null : selesai.toLocalTime()));
                }
            }
        }
        return list;
    }

    /**
     * Pencarian bentrok untuk dashboard. SQL lebih dahulu menyaring interval yang
     * mungkin beririsan dan mengambil maksimal 10 contoh; algoritma aktif kemudian
     * memproses kandidat terurut tersebut. Ini mencegah jutaan baris masuk ke heap.
     */
    public static List<JadwalTetap> cariBentrokTerbatas(Connection conn,
            String idRuangan, Date tanggal, Time jamMulai, Time jamSelesai,
            Algoritma algoritma, int batasHasil) throws SQLException {
        List<JadwalTetap> kandidat = ambilKandidatBentrok(
                conn, idRuangan, tanggal, jamMulai, jamSelesai, batasHasil);
        if (kandidat.isEmpty()) return Collections.emptyList();
        HasilPencarian<List<JadwalTetap>> hasil = KonflikRuanganService.cariBentrok(
                kandidat, jamMulai.toLocalTime(), jamSelesai.toLocalTime(),
                JadwalTetap::getJamMulai, JadwalTetap::getJamSelesai,
                algoritma == null ? Algoritma.aktif() : algoritma);
        return hasil.getHasil();
    }

    public static List<JadwalTetap> cariBentrok(List<JadwalTetap> semua,
            String idRuangan, Date tanggal, Time jamMulai, Time jamSelesai) {
        if (semua == null || semua.isEmpty() || idRuangan == null || tanggal == null
                || jamMulai == null || jamSelesai == null) return Collections.emptyList();
        HasilPencarian<List<JadwalTetap>> hasil = KonflikRuanganService.cariBentrokJadwalTetap(
                semua, idRuangan, tanggal, jamMulai, jamSelesai, Algoritma.aktif());
        return hasil.getHasil();
    }

    public static String namaHari(DayOfWeek hari) {
        switch (hari) {
            case MONDAY: return "Senin";
            case TUESDAY: return "Selasa";
            case WEDNESDAY: return "Rabu";
            case THURSDAY: return "Kamis";
            case FRIDAY: return "Jumat";
            case SATURDAY: return "Sabtu";
            case SUNDAY: return "Minggu";
            default: return hari.getDisplayName(java.time.format.TextStyle.FULL, new Locale("id", "ID"));
        }
    }

    public static String formatTime(LocalTime time) {
        return time == null ? "-" : String.format(Locale.ROOT, "%02d.%02d", time.getHour(), time.getMinute());
    }
}
