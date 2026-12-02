package model;

/** Representasi akun mahasiswa. Mahasiswa mewarisi identitas umum dari Pengguna. */
public class Mahasiswa extends Pengguna {
    private int idMahasiswa;
    private String nim;
    private String password;
    private int idKelas;

    /** Konstruktor lama dipertahankan agar kompatibel dengan LoginServlet dan pengujian lama. */
    public Mahasiswa(int idMahasiswa, String nim, String nama) {
        this(idMahasiswa, nim, nama, null, 0);
    }

    /** Konstruktor lengkap sesuai atribut objek Mahasiswa pada diagram. */
    public Mahasiswa(int idMahasiswa, String nim, String nama, String password, int idKelas) {
        super(nama);
        setIdMahasiswa(idMahasiswa);
        setNim(nim);
        setPassword(password);
        setIdKelas(idKelas);
    }

    public int getIdMahasiswa() {
        return idMahasiswa;
    }

    public void setIdMahasiswa(int idMahasiswa) {
        if (idMahasiswa <= 0) {
            throw new IllegalArgumentException("ID mahasiswa harus lebih besar dari 0.");
        }
        this.idMahasiswa = idMahasiswa;
    }

    public String getNim() {
        return nim;
    }

    public void setNim(String nim) {
        if (nim == null || nim.isBlank()) {
            throw new IllegalArgumentException("NIM mahasiswa wajib diisi.");
        }
        this.nim = nim.trim();
    }

    public String getPassword() {
        return password;
    }

    public void setPassword(String password) {
        this.password = (password == null || password.isBlank()) ? null : password;
    }

    public int getIdKelas() {
        return idKelas;
    }

    public void setIdKelas(int idKelas) {
        if (idKelas < 0) {
            throw new IllegalArgumentException("ID kelas tidak boleh negatif.");
        }
        // Nilai 0 berarti kelas belum dimuat pada pemanggil lama.
        this.idKelas = idKelas;
    }

    @Override
    public String getJenisPengguna() {
        return "Mahasiswa";
    }
}
