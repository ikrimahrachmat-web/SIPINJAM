package model;

/**
 * Kelas induk untuk semua jenis pengguna SiPinjamRuang.
 * Menerapkan enkapsulasi: atribut nama bersifat private dan diakses melalui getter/setter.
 */
public abstract class Pengguna {
    private String nama;

    protected Pengguna(String nama) {
        setNama(nama);
    }

    public String getNama() {
        return nama;
    }

    public void setNama(String nama) {
        if (nama == null || nama.isBlank()) {
            throw new IllegalArgumentException("Nama pengguna wajib diisi.");
        }
        this.nama = nama.trim();
    }

    /** Nama jenis akun ditentukan oleh subclass. */
    public abstract String getJenisPengguna();
}
