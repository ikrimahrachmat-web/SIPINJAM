package model;

/** Model data kelas mahasiswa sesuai tabel kelas_mahasiswa. */
public class KelasMahasiswa {
    private int idKelas;
    private String namaKelas;

    public KelasMahasiswa(int idKelas, String namaKelas) {
        setIdKelas(idKelas);
        setNamaKelas(namaKelas);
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

    public String getNamaKelas() {
        return namaKelas;
    }

    public void setNamaKelas(String namaKelas) {
        if (namaKelas == null || namaKelas.isBlank()) {
            throw new IllegalArgumentException("Nama kelas wajib diisi.");
        }
        this.namaKelas = namaKelas.trim();
    }
}
