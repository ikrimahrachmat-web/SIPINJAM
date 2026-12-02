package config;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

/** Lock MySQL agar insert/cancel/persetujuan tidak mengubah antrean
 * di tengah proses validasi prioritas. */
public final class QueueLock {
    private QueueLock() { }

    public static boolean acquire(Connection conn) throws SQLException {
        try (PreparedStatement ps = conn.prepareStatement("SELECT GET_LOCK(?, 10)")) {
            ps.setString(1, PrioritasPeminjaman.LOCK_NAME);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() && rs.getInt(1) == 1;
            }
        }
    }

    public static void release(Connection conn) {
        if (conn == null) return;
        try (PreparedStatement ps = conn.prepareStatement("SELECT RELEASE_LOCK(?)")) {
            ps.setString(1, PrioritasPeminjaman.LOCK_NAME);
            ps.executeQuery().close();
        } catch (Exception ex) {
            System.err.println("Tidak dapat melepas lock antrean: " + ex.getMessage());
        }
    }
}
