package config; 

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;
import java.util.Random;

public class DummyDataGenerator {
    
    public static void main(String[] args) {
        String[] ruangan = {"LAB-KOMP", "RUANG-17", "RUANG-19"};
        String[] status = {"Pending", "Approved", "Rejected"};
        String[] keperluan = {
            "Rapat Himpunan", "Belajar Kelompok", "Latihan Presentasi", 
            "Mengerjakan Tugas Akhir", "Diskusi Kepanitiaan", "Kuliah Pengganti"
        };
        
        Random rand = new Random();
        
        try (Connection conn = Koneksi.getConnection()) {
            if (conn == null) {
                System.out.println("Koneksi gagal! Pastikan Laragon/MySQL sudah menyala.");
                return;
            }

            // 1. Ambil semua ID Mahasiswa yang ada di database
            List<Integer> listIdMahasiswa = new ArrayList<>();
            String sqlGetMhs = "SELECT id_mahasiswa FROM MAHASISWA";
            try (Statement stmt = conn.createStatement(); ResultSet rs = stmt.executeQuery(sqlGetMhs)) {
                while (rs.next()) {
                    listIdMahasiswa.add(rs.getInt("id_mahasiswa"));
                }
            }

            // Cegah error jika tabel mahasiswa masih kosong
            if (listIdMahasiswa.isEmpty()) {
                System.out.println("Tabel MAHASISWA kosong! Tambahkan minimal 1 mahasiswa dulu di database.");
                return;
            }

            System.out.println("Ditemukan " + listIdMahasiswa.size() + " mahasiswa.");
            System.out.println("Mulai men-generate 1000 transaksi peminjaman acak...");

            // 2. Siapkan query INSERT
            String sqlInsert = "INSERT INTO PEMINJAMAN_RUANGAN (id_mahasiswa, id_ruangan, keperluan, butuh_komputer, tanggal, jam_mulai, jam_selesai, status) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
            try (PreparedStatement ps = conn.prepareStatement(sqlInsert)) {
                
                for (int i = 1; i <= 1000; i++) {
                    // Ambil ID secara acak dari daftar ID yang valid
                    int idMhs = listIdMahasiswa.get(rand.nextInt(listIdMahasiswa.size()));
                    
                    String ruang = ruangan[rand.nextInt(ruangan.length)];
                    String st = status[rand.nextInt(status.length)];
                    String kep = keperluan[rand.nextInt(keperluan.length)] + " #" + i;
                    String butuhKomp = rand.nextBoolean() ? "Ya" : "Tidak";
                    
                    int bulan = rand.nextBoolean() ? 11 : 12;
                    int hari = rand.nextInt(28) + 1; // 1 sampai 28 agar aman
                    String tgl = String.format("2026-%02d-%02d", bulan, hari);
                    
                    int jamStart = rand.nextInt(9) + 7; 
                    String jMulai = String.format("%02d:00:00", jamStart);
                    String jSelesai = String.format("%02d:00:00", jamStart + 2);

                    ps.setInt(1, idMhs);
                    ps.setString(2, ruang);
                    ps.setString(3, kep);
                    ps.setString(4, butuhKomp);
                    ps.setString(5, tgl);
                    ps.setString(6, jMulai);
                    ps.setString(7, jSelesai);
                    ps.setString(8, st);

                    ps.addBatch();

                    // Eksekusi setiap 100 baris
                    if (i % 100 == 0) {
                        ps.executeBatch();
                    }
                }
                
                ps.executeBatch(); 
                System.out.println("Beres! 1.000 Data Transaksi berhasil disebar secara acak ke berbagai mahasiswa.");
            }

        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}