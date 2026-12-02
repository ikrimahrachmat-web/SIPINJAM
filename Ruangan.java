package model;

/** Model data ruangan sesuai tabel ruangan. */
public class Ruangan {
    private String idRuangan;
    private String namaRuangan;
    private int kapasitas;

    public Ruangan(String idRuangan, String namaRuangan, int kapasitas) {
        setIdRuangan(idRuangan);
        setNamaRuangan(namaRuangan);
        setKapasitas(kapasitas);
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

    public String getNamaRuangan() {
        return namaRuangan;
    }

    public void setNamaRuangan(String namaRuangan) {
        if (namaRuangan == null || namaRuangan.isBlank()) {
            throw new IllegalArgumentException("Nama ruangan wajib diisi.");
        }
        this.namaRuangan = namaRuangan.trim();
    }

    public int getKapasitas() {
        return kapasitas;
    }

    public void setKapasitas(int kapasitas) {
        if (kapasitas <= 0) {
            throw new IllegalArgumentException("Kapasitas ruangan harus lebih besar dari 0.");
        }
        this.kapasitas = kapasitas;
    }
}
