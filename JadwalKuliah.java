package model;

import java.time.LocalTime;

/** Model jadwal kuliah tetap sesuai tabel jadwal_kuliah. */
public class JadwalKuliah {
    private int idJadwal;
    private int idKelas;
    private String idRuangan;
    private String mataKuliah;
    private String hari;
    private LocalTime jamMulai;
    private LocalTime jamSelesai;

    public JadwalKuliah(int idJadwal, int idKelas, String idRuangan,
            String mataKuliah, String hari, LocalTime jamMulai, LocalTime jamSelesai) {
        setIdJadwal(idJadwal);
        setIdKelas(idKelas);
        setIdRuangan(idRuangan);
        setMataKuliah(mataKuliah);
        setHari(hari);
        setJamMulai(jamMulai);
        setJamSelesai(jamSelesai);
    }

    public int getIdJadwal() {
        return idJadwal;
    }

    public void setIdJadwal(int idJadwal) {
        if (idJadwal <= 0) {
            throw new IllegalArgumentException("ID jadwal harus lebih besar dari 0.");
        }
        this.idJadwal = idJadwal;
    }

    public int getIdKelas() {
        return idKelas;
    }

    public void setIdKelas(int idKelas) {
        if (idKelas <= 0) {
            throw new IllegalArgumentException("ID kelas harus lebih besar dari 0.");
        }
        this.idKelas = idKelas;
    }

    public String getIdRuangan() {
        return idRuangan;
    }

    public void setIdRuangan(String idRuangan) {
        if (idRuangan == null || idRuangan.isBlank()) {
            throw new IllegalArgumentException("ID ruangan wajib diisi.");
        }
        this.idRuangan = idRuangan.trim();
    }

    public String getMataKuliah() {
        return mataKuliah;
    }

    public void setMataKuliah(String mataKuliah) {
        if (mataKuliah == null || mataKuliah.isBlank()) {
            throw new IllegalArgumentException("Mata kuliah wajib diisi.");
        }
        this.mataKuliah = mataKuliah.trim();
    }

    public String getHari() {
        return hari;
    }

    public void setHari(String hari) {
        if (hari == null || hari.isBlank()) {
            throw new IllegalArgumentException("Hari jadwal wajib diisi.");
        }
        this.hari = hari.trim();
    }

    public LocalTime getJamMulai() {
        return jamMulai;
    }

    public void setJamMulai(LocalTime jamMulai) {
        if (jamMulai == null) {
            throw new IllegalArgumentException("Jam mulai wajib diisi.");
        }
        if (jamSelesai != null && !jamSelesai.isAfter(jamMulai)) {
            throw new IllegalArgumentException("Jam selesai harus setelah jam mulai.");
        }
        this.jamMulai = jamMulai;
    }

    public LocalTime getJamSelesai() {
        return jamSelesai;
    }

    public void setJamSelesai(LocalTime jamSelesai) {
        if (jamSelesai == null || jamMulai == null || !jamSelesai.isAfter(jamMulai)) {
            throw new IllegalArgumentException("Jam selesai harus setelah jam mulai.");
        }
        this.jamSelesai = jamSelesai;
    }
}
