-- Validasi performa filter Selesai pada SiPinjamRuang.
-- Semua perintah EXPLAIN/SELECT hanya membaca data.
-- Jalankan pada sipinjamruang_benchmark.

SELECT DATABASE() AS database_aktif;

-- Pastikan jumlah histori dan nilai created_at NULL pada setiap kategori.
SELECT butuh_komputer,
       COUNT(*) AS jumlah,
       SUM(created_at IS NULL) AS jumlah_created_at_null
FROM peminjaman_ruangan
WHERE status = 'Selesai'
GROUP BY butuh_komputer;

-- Rencana COUNT lama: COUNT ikut melakukan JOIN ke tabel dimensi.
EXPLAIN FORMAT=TREE
SELECT COUNT(*)
FROM peminjaman_ruangan p
JOIN ruangan r ON r.id_ruangan = p.id_ruangan
JOIN mahasiswa m ON m.id_mahasiswa = p.id_mahasiswa
WHERE p.status = 'Selesai';

-- Rencana COUNT baru: FK menjamin referensi dimensi; tidak perlu JOIN untuk menghitung.
EXPLAIN ANALYZE
SELECT COUNT(*)
FROM peminjaman_ruangan p
WHERE p.status = 'Selesai';

-- Rencana sorting lama. Perhatikan apakah ada Sort/filesort dan jumlah row yang diproses.
EXPLAIN FORMAT=TREE
SELECT p.id_peminjaman, p.butuh_komputer, p.created_at
FROM peminjaman_ruangan p
WHERE p.status = 'Selesai'
ORDER BY CASE WHEN p.butuh_komputer = 'Ya' THEN 0 ELSE 1 END ASC,
         p.created_at IS NULL ASC,
         p.created_at ASC,
         p.id_peminjaman ASC
LIMIT 50 OFFSET 0;

-- Rencana sorting baru untuk dataset ketika seluruh created_at pada status Selesai NOT NULL.
-- Urutan ENUM('Ya','Tidak') ASC mengikuti urutan deklarasi enum: Ya lebih dahulu.
EXPLAIN ANALYZE
SELECT p.id_peminjaman, p.butuh_komputer, p.created_at
FROM peminjaman_ruangan p
WHERE p.status = 'Selesai'
  AND p.created_at IS NOT NULL
ORDER BY p.butuh_komputer ASC, p.created_at ASC, p.id_peminjaman ASC
LIMIT 50 OFFSET 0;

-- Pemeriksaan NULL menggunakan seluruh prefix indeks untuk masing-masing nilai enum.
EXPLAIN FORMAT=TREE
SELECT EXISTS (
    SELECT 1 FROM peminjaman_ruangan
    WHERE status = 'Selesai' AND butuh_komputer = 'Ya'
      AND created_at IS NULL LIMIT 1
) OR EXISTS (
    SELECT 1 FROM peminjaman_ruangan
    WHERE status = 'Selesai' AND butuh_komputer = 'Tidak'
      AND created_at IS NULL LIMIT 1
);

-- Query hitung antrean prioritas tetap menjadi validasi terpisah; tidak mengubah status Selesai.
EXPLAIN FORMAT=TREE
SELECT p.id_peminjaman
FROM peminjaman_ruangan p
WHERE p.status = 'Pending'
  AND p.butuh_komputer = 'Tidak'
  AND p.created_at IS NOT NULL
ORDER BY p.created_at ASC, p.id_peminjaman ASC
LIMIT 1;
