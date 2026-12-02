-- Jalankan hanya jika kolom catatan_admin belum ada.
-- Koneksi.java juga mencoba menambahkan kolom ini secara otomatis pada koneksi pertama.
SET @kolom_catatan_ada = (
    SELECT COUNT(*)
    FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'peminjaman_ruangan'
      AND COLUMN_NAME = 'catatan_admin'
);
SET @sql_migrasi = IF(
    @kolom_catatan_ada = 0,
    'ALTER TABLE peminjaman_ruangan ADD COLUMN catatan_admin VARCHAR(1000) NULL',
    'SELECT ''Kolom catatan_admin sudah tersedia'' AS info'
);
PREPARE stmt_migrasi FROM @sql_migrasi;
EXECUTE stmt_migrasi;
DEALLOCATE PREPARE stmt_migrasi;
