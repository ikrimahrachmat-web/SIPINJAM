package model;

/** Representasi akun admin yang mewarisi identitas umum dari Pengguna. */
public class Admin extends Pengguna {
    private int idAdmin;
    private String username;
    // Password hanya untuk representasi data/form; jangan simpan ke session setelah login.
    private String password;

    /** Konstruktor lama dipertahankan agar kompatibel dengan pemanggil yang sudah ada. */
    public Admin(String username) {
        this(0, username, null);
    }

    public Admin(int idAdmin, String username) {
        this(idAdmin, username, null);
    }

    public Admin(int idAdmin, String username, String password) {
        super(username); // Username menjadi nama tampilan pada kelas induk.
        setIdAdmin(idAdmin);
        setUsername(username);
        setPassword(password);
    }

    public int getIdAdmin() {
        return idAdmin;
    }

    public void setIdAdmin(int idAdmin) {
        if (idAdmin < 0) {
            throw new IllegalArgumentException("ID admin tidak boleh negatif.");
        }
        this.idAdmin = idAdmin;
    }

    public String getUsername() {
        return username;
    }

    public void setUsername(String username) {
        if (username == null || username.isBlank()) {
            throw new IllegalArgumentException("Username admin wajib diisi.");
        }
        this.username = username.trim();
        super.setNama(this.username);
    }

    public String getPassword() {
        return password;
    }

    public void setPassword(String password) {
        this.password = (password == null || password.isBlank()) ? null : password;
    }

    @Override
    public String getJenisPengguna() {
        return "Admin";
    }
}
