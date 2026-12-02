package config;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.sql.SQLException;

public class Koneksi {
    // Pertahankan nama database yang dipakai project saat ini.
    private static final String URL = "jdbc:mysql://localhost:3306/sipinjamruabgpsdku?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
    private static final String USER = "root";
    private static final String PASS = "";
    private static volatile boolean catatanColumnReady = false;

    public static Connection getConnection() {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection(URL, USER, PASS);
            ensureAdminNoteColumn(conn);
            return conn;
        } catch (Exception e) {
            System.err.println("Gagal Koneksi Database: " + e.getMessage());
            return null;
        }
    }

    /** Migrasi kecil yang aman dan idempoten untuk fitur keterangan keputusan admin. */
    private static synchronized void ensureAdminNoteColumn(Connection conn) {
        if (catatanColumnReady) return;
        try (PreparedStatement check = conn.prepareStatement(
                "SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS "
              + "WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'peminjaman_ruangan' "
              + "AND COLUMN_NAME = 'catatan_admin'")) {
            try (ResultSet rs = check.executeQuery()) {
                if (rs.next() && rs.getInt(1) > 0) {
                    catatanColumnReady = true;
                    return;
                }
            }
            try (Statement st = conn.createStatement()) {
                st.executeUpdate("ALTER TABLE peminjaman_ruangan ADD COLUMN catatan_admin VARCHAR(1000) NULL");
            }
            catatanColumnReady = true;
        } catch (SQLException ex) {
            // Tidak mematikan aplikasi karena kegagalan migrasi; error dicatat untuk diagnosis.
            System.err.println("Peringatan: kolom catatan_admin belum dapat disiapkan. " + ex.getMessage());
        }
    }
}
