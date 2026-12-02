package config;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;
import java.time.LocalDateTime;
import java.time.ZoneId;

/**
 * Menandai booking yang telah lewat tanggal/jam selesai sebagai Selesai.
 * Waktu aplikasi memakai zona Asia/Jakarta (WIB). Utility ini idempoten.
 */
public final class StatusPeminjamanUpdater {
    private static final ZoneId ZONA_WIB = ZoneId.of("Asia/Jakarta");
    // Batasi jumlah row per request agar UPDATE tidak menahan lock terlalu lama.
    private static final int MAKS_PER_BATCH = 500;

    private StatusPeminjamanUpdater() { }

    /**
     * Mengubah status Approved ke Selesai setelah jam akhir tercapai.
     * @param conn koneksi ke database aplikasi
     * @return banyak baris yang diubah
     */
    public static synchronized int tandaiYangSudahBerakhir(Connection conn) throws SQLException {
        if (conn == null) return 0;

        LocalDateTime sekarangWib = LocalDateTime.now(ZONA_WIB);
        java.sql.Date hariIni = java.sql.Date.valueOf(sekarangWib.toLocalDate());
        java.sql.Time jamSekarang = java.sql.Time.valueOf(sekarangWib.toLocalTime().withNano(0));
        String sql = "UPDATE peminjaman_ruangan SET status = 'Selesai' "
                + "WHERE status = 'Approved' AND (tanggal < ? "
                + "OR (tanggal = ? AND jam_selesai <= ?)) "
                + "ORDER BY tanggal ASC, jam_selesai ASC, id_peminjaman ASC LIMIT " + MAKS_PER_BATCH;
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setDate(1, hariIni);
            ps.setDate(2, hariIni);
            ps.setTime(3, jamSekarang);
            return ps.executeUpdate();
        }
    }
}
