package config;

/**
 * Satu sumber aturan urutan antrean pengajuan Pending.
 * Gunakan alias SQL p untuk tabel peminjaman_ruangan.
 */
public final class PrioritasPeminjaman {
    private PrioritasPeminjaman() { }

    public static final String ORDER_BY_SQL =
            "CASE WHEN p.butuh_komputer = 'Ya' THEN 0 ELSE 1 END ASC, "
          + "p.created_at IS NULL ASC, p.created_at ASC, p.id_peminjaman ASC";

    public static final String LOCK_NAME = "sipinjamruang_priority_queue";
}
