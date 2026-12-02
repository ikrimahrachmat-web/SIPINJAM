<%@page import="java.sql.*, java.util.*, config.Koneksi, config.StatusPeminjamanUpdater"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%!
    private String escapeHtml(String value) {
        if (value == null) return "";
        return value.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
                    .replace("\"", "&quot;").replace("'", "&#39;");
    }

    private String encodeQueryValue(String value) {
        try {
            return java.net.URLEncoder.encode(value == null ? "" : value, "UTF-8");
        } catch (java.io.UnsupportedEncodingException ex) {
            return "";
        }
    }

    private String buildStudentPageUrl(int page, String status, String room,
            String createdFrom, String createdTo, String usageFrom, String usageTo, String sortBy) {
        return "dashboard-mahasiswa.jsp?myPage=" + page
                + "&myStatus=" + encodeQueryValue(status)
                + "&myRoom=" + encodeQueryValue(room)
                + "&myCreatedFrom=" + encodeQueryValue(createdFrom)
                + "&myCreatedTo=" + encodeQueryValue(createdTo)
                + "&myUsageFrom=" + encodeQueryValue(usageFrom)
                + "&myUsageTo=" + encodeQueryValue(usageTo)
                + "&mySortBy=" + encodeQueryValue(sortBy);
    }

    private String validIsoDate(String value) {
        if (value == null || value.isEmpty()) return "";
        try {
            java.time.LocalDate.parse(value);
            return value;
        } catch (java.time.DateTimeException ex) {
            return "";
        }
    }
%>
<%
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    response.setHeader("Pragma", "no-cache");
    response.setDateHeader("Expires", 0);
    // Mengecek apakah mahasiswa sudah login (memiliki session)
    Integer idMahasiswa = (Integer) session.getAttribute("id_mahasiswa");
    String nimMahasiswa = (String) session.getAttribute("nim");
    String namaMahasiswa = (String) session.getAttribute("nama");
    
    if (idMahasiswa == null) {
        response.sendRedirect("login-mahasiswa.jsp");
        return;
    }
    // Sinkronkan status saat halaman dibuka; Refresh juga memuat GET baru tanpa cache.
    try (Connection statusConn = Koneksi.getConnection()) {
        if (statusConn != null) StatusPeminjamanUpdater.tandaiYangSudahBerakhir(statusConn);
    } catch (Exception ex) {
        application.log("Gagal memperbarui status booking yang berakhir pada dashboard mahasiswa.", ex);
    }
    String myStatusFilter = request.getParameter("myStatus");
    if (myStatusFilter == null || !("Pending".equals(myStatusFilter) || "Approved".equals(myStatusFilter)
            || "Rejected".equals(myStatusFilter) || "Selesai".equals(myStatusFilter))) myStatusFilter = "";
    String myRoomFilter = request.getParameter("myRoom");
    if (myRoomFilter == null || !myRoomFilter.matches("[A-Za-z0-9_-]+")) myRoomFilter = "";
    String myCreatedFrom = validIsoDate(request.getParameter("myCreatedFrom"));
    String myCreatedTo = validIsoDate(request.getParameter("myCreatedTo"));
    String myUsageFrom = validIsoDate(request.getParameter("myUsageFrom"));
    String myUsageTo = validIsoDate(request.getParameter("myUsageTo"));
    String mySortBy = request.getParameter("mySortBy");
    if (!("priority_created_asc".equals(mySortBy) || "created_desc".equals(mySortBy)
            || "created_asc".equals(mySortBy) || "usage_asc".equals(mySortBy) || "usage_desc".equals(mySortBy))) mySortBy = "created_desc";
    final int myPageSize = 20;
    int requestedMyPage = 1;
    try {
        requestedMyPage = Integer.parseInt(request.getParameter("myPage"));
        if (requestedMyPage < 1) requestedMyPage = 1;
    } catch (Exception ignored) {
        requestedMyPage = 1;
    }
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dashboard Mahasiswa - SipinjamRuang</title>
    <!-- Bootstrap 5 -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    <!-- Google Font: Inter -->
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    
    <style>
        body { font-family: 'Inter', sans-serif; background-color: #f8fafc; color: #1e293b; }
        .card { border-radius: 12px; border: 1px solid #e2e8f0; box-shadow: 0 1px 3px rgba(0,0,0,0.05); }
        .card-header { background-color: #ffffff; border-bottom: 1px solid #e2e8f0; font-weight: 700; color: #475569; letter-spacing: 0.05em; font-size: 0.85rem; padding: 15px 20px; text-transform: uppercase; }
        .btn-dark { background-color: #0f172a; border: none; font-weight: 600; }
        .btn-dark:hover { background-color: #1e293b; }
    </style>
</head>
<body>
    
    <!-- NAVBAR -->
    <nav class="navbar navbar-expand-lg bg-white border-bottom py-3 mb-4">
        <div class="container">
            <a class="navbar-brand fw-bold text-dark d-flex align-items-center gap-2" href="index.jsp">
                <i class="bi bi-grid-3x3-gap-fill text-primary"></i> SipinjamRuang 
                <span class="badge bg-light text-secondary border fw-normal" style="font-size: 0.7rem;">PSDKU</span>
            </a>
            <div class="d-flex align-items-center gap-3">
                <span class="text-secondary small fw-medium">Halo, <%= namaMahasiswa %> (<%= nimMahasiswa %>)</span>
                <a href="LogoutServlet" class="btn btn-outline-danger btn-sm fw-semibold">Logout</a>
            </div>
        </div>
    </nav>

    <div class="container">
        <!-- NOTIFIKASI ALERT -->
        <%
            String status = request.getParameter("status");
            String msg = request.getParameter("message");
            if ("success".equals(status)) {
        %>
            <div class="alert alert-success fw-medium"><i class="bi bi-check-circle-fill me-2"></i>Pengajuan berhasil dikirim dan menunggu persetujuan Admin!</div>
        <% } else if ("error".equals(status) && msg != null) { %>
            <div class="alert alert-danger fw-medium"><i class="bi bi-exclamation-triangle-fill me-2"></i><%= escapeHtml(msg) %></div>
        <% } else if ("cancelled".equals(status)) { %>
            <div class="alert alert-warning fw-medium"><i class="bi bi-info-circle-fill me-2"></i>Pengajuan berhasil dibatalkan.</div>
        <% } %>

        <div class="row align-items-start">
            
            <!-- KIRI: FORM PENGAJUAN RUANGAN -->
            <div class="col-lg-5 mb-4">
                <div class="card">
                    <div class="card-header">Form Pengajuan Ruangan</div>
                    <div class="card-body p-4">
                        <form action="PeminjamanServlet" method="POST">
                            
                            <div class="mb-3">
                                <label class="form-label small fw-semibold text-secondary mb-1">NIM Mahasiswa</label>
                                <input type="text" class="form-control bg-light" value="<%= nimMahasiswa != null ? nimMahasiswa : "" %>" readonly>
                            </div>
                            
                            <div class="mb-3">
                                <label class="form-label small fw-semibold text-secondary mb-1">Pilih Ruangan</label>
                                <select name="id_ruangan" class="form-select" required>
                                    <option value="">-- Pilih Ruangan --</option>
                                    <option value="RUANG-17">RUANG 17 (Kapasitas 50)</option>
                                    <option value="RUANG-19">RUANG 19 (Kapasitas 50)</option>
                                    <option value="LAB-KOMP">LAB KOMPUTER</option>
                                </select>
                            </div>
                            
                            <div class="mb-3">
                                <label class="form-label small fw-semibold text-secondary mb-1">Nama Kegiatan / Keperluan</label>
                                <input type="text" name="kegiatan" class="form-control" placeholder="Diskusi / Belajar Kelompok" required>
                                <div class="form-text text-muted" style="font-size: 0.75rem;">
                                    Gunakan kata <strong>"Kelas Diliburkan"</strong> / <strong>"Pengganti"</strong> jika ingin menimpa slot jadwal kuliah wajib.
                                </div>
                            </div>
                            
                            <div class="mb-3">
                                <label class="form-label small fw-semibold text-secondary mb-1">Butuh Fasilitas Komputer?</label>
                                <select name="butuh_komputer" class="form-select">
                                    <option value="Tidak">Tidak</option>
                                    <option value="Ya">Ya</option>
                                </select>
                            </div>
                            
                            <div class="mb-3">
                                <label class="form-label small fw-semibold text-secondary mb-1">Tanggal Pinjam</label>
                                <input type="date" name="tgl_pinjam" class="form-control" required>
                            </div>
                            
                            <!-- Waktu diisi langsung oleh mahasiswa; backend tetap memvalidasi rentang jam. -->
                            <div class="row mb-4">
                                <div class="col-md-6">
                                    <label class="form-label text-secondary small fw-semibold mb-1">Jam Mulai</label>
                                    <input type="text" name="jam_mulai" class="form-control" placeholder="Contoh: 07:30" pattern="([01][0-9]|2[0-3]):[0-5][0-9]" inputmode="numeric" autocomplete="off" title="Gunakan format 24 jam HH:mm, misalnya 07:30" required>
                                    <div class="form-text">Isi manual dengan format 24 jam HH:mm.</div>
                                </div>
                                <div class="col-md-6">
                                    <label class="form-label text-secondary small fw-semibold mb-1">Jam Selesai</label>
                                    <input type="text" name="jam_selesai" class="form-control" placeholder="Contoh: 09:15" pattern="([01][0-9]|2[0-3]):[0-5][0-9]" inputmode="numeric" autocomplete="off" title="Gunakan format 24 jam HH:mm, misalnya 09:15" required>
                                    <div class="form-text">Isi manual dengan format 24 jam HH:mm.</div>
                                </div>
                            </div>

                            <button type="submit" class="btn btn-dark w-100 py-2">Kirim Pengajuan</button>
                        </form>
                    </div>
                </div>
            </div>

            <!-- KANAN: DAFTAR PENGAJUAN MILIK MAHASISWA -->
            <div class="col-lg-7 mb-4">
                <div class="card">
                    <div class="card-header d-flex justify-content-between align-items-center">
                        <span>Status Pengajuan Saya</span>
                        <button type="button" class="btn btn-sm btn-outline-secondary" onclick="refreshMyApplications()">
                            <i class="bi bi-arrow-clockwise"></i> Refresh
                        </button>
                    </div>
                    <div class="card-body border-bottom">
                        <form id="myFilterForm" method="get" action="dashboard-mahasiswa.jsp" class="row g-2 align-items-end">
                            <input type="hidden" name="myPage" value="1">
                            <div class="col-12">
                                <div class="small text-muted">Daftar ini hanya menampilkan pengajuan dari akun mahasiswa yang sedang login.</div>
                            </div>
                            <div class="col-12 col-md-6">
                                <label class="form-label small fw-semibold">Status</label>
                                <select name="myStatus" class="form-select form-select-sm">
                                    <option value="" <%= "".equals(myStatusFilter) ? "selected" : "" %>>Semua status</option>
                                    <option value="Pending" <%= "Pending".equals(myStatusFilter) ? "selected" : "" %>>Pending</option>
                                    <option value="Approved" <%= "Approved".equals(myStatusFilter) ? "selected" : "" %>>Disetujui</option>
                                    <option value="Rejected" <%= "Rejected".equals(myStatusFilter) ? "selected" : "" %>>Ditolak</option>
                                    <option value="Selesai" <%= "Selesai".equals(myStatusFilter) ? "selected" : "" %>>Selesai</option>
                                </select>
                            </div>
                            <div class="col-12 col-md-6">
                                <label class="form-label small fw-semibold">Ruangan</label>
                                <select name="myRoom" class="form-select form-select-sm">
                                    <option value="">Semua ruangan</option>
                                    <% try (Connection cr = Koneksi.getConnection();
                                           PreparedStatement pr = cr.prepareStatement("SELECT id_ruangan, nama_ruangan FROM ruangan ORDER BY nama_ruangan");
                                           ResultSet rr = pr.executeQuery()) {
                                           while (rr.next()) { String rid = rr.getString("id_ruangan"); %>
                                    <option value="<%= escapeHtml(rid) %>" <%= rid.equals(myRoomFilter) ? "selected" : "" %>><%= escapeHtml(rr.getString("nama_ruangan")) %></option>
                                    <% } } catch (Exception ignored) { } %>
                                </select>
                            </div>
                            <div class="col-12">
                                <label class="form-label small fw-semibold">Urutan data</label>
                                <select name="mySortBy" class="form-select form-select-sm">
                                    <option value="created_desc" <%= "created_desc".equals(mySortBy) ? "selected" : "" %>>Waktu pengajuan terbaru</option>
                                    <option value="created_asc" <%= "created_asc".equals(mySortBy) ? "selected" : "" %>>Waktu pengajuan terlama</option>
                                    <option value="usage_asc" <%= "usage_asc".equals(mySortBy) ? "selected" : "" %>>Waktu penggunaan terdekat</option>
                                    <option value="usage_desc" <%= "usage_desc".equals(mySortBy) ? "selected" : "" %>>Waktu penggunaan terjauh</option>
                                    <option value="priority_created_asc" <%= "priority_created_asc".equals(mySortBy) ? "selected" : "" %>>Prioritas komputer, pengajuan terlama</option>
                                </select>
                            </div>
                            <div class="col-6">
                                <label class="form-label small fw-semibold">Dibuat dari</label>
                                <input type="date" name="myCreatedFrom" class="form-control form-control-sm" value="<%= myCreatedFrom %>">
                            </div>
                            <div class="col-6">
                                <label class="form-label small fw-semibold">Dibuat sampai</label>
                                <input type="date" name="myCreatedTo" class="form-control form-control-sm" value="<%= myCreatedTo %>">
                            </div>
                            <div class="col-6">
                                <label class="form-label small fw-semibold">Penggunaan dari</label>
                                <input type="date" name="myUsageFrom" class="form-control form-control-sm" value="<%= myUsageFrom %>">
                            </div>
                            <div class="col-6">
                                <label class="form-label small fw-semibold">Penggunaan sampai</label>
                                <input type="date" name="myUsageTo" class="form-control form-control-sm" value="<%= myUsageTo %>">
                            </div>
                            <div class="col-12 d-flex gap-2">
                                <button type="submit" class="btn btn-sm btn-primary"><i class="bi bi-funnel me-1"></i>Terapkan</button>
                                <a href="dashboard-mahasiswa.jsp" class="btn btn-sm btn-outline-secondary">Reset filter</a>
                            </div>
                        </form>
                    </div>
                    <div class="card-body p-0">
                        <div class="table-responsive">
                            <table class="table table-hover align-middle text-center mb-0" style="font-size: 0.82rem;">
                                <thead class="table-light text-secondary">
                                    <tr>
                                        <th>Pemohon</th>
                                        <th>Ruangan & Kegiatan</th>
                                        <th>Waktu Penggunaan</th>
                                        <th>Waktu Pengajuan</th>
                                        <th>Status</th>
                                        <th>Keterangan Admin</th>
                                        <th>Aksi</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <%
                                        StringBuilder myWhere = new StringBuilder(" WHERE p.id_mahasiswa = ? ");
                                        List<String> myParams = new ArrayList<String>();
                                        if (!myStatusFilter.isEmpty()) { myWhere.append(" AND p.status = ? "); myParams.add(myStatusFilter); }
                                        if (!myRoomFilter.isEmpty()) { myWhere.append(" AND p.id_ruangan = ? "); myParams.add(myRoomFilter); }
                                        // Jangan membungkus kolom created_at dengan DATE(); gunakan rentang agar indeks dapat dipakai.
                                        if (!myCreatedFrom.isEmpty()) { myWhere.append(" AND p.created_at >= ? "); myParams.add(myCreatedFrom + " 00:00:00"); }
                                        if (!myCreatedTo.isEmpty()) { myWhere.append(" AND p.created_at < DATE_ADD(?, INTERVAL 1 DAY) "); myParams.add(myCreatedTo); }
                                        if (!myUsageFrom.isEmpty()) { myWhere.append(" AND p.tanggal >= ? "); myParams.add(myUsageFrom); }
                                        if (!myUsageTo.isEmpty()) { myWhere.append(" AND p.tanggal <= ? "); myParams.add(myUsageTo); }

                                        String countSql = "SELECT COUNT(*) FROM peminjaman_ruangan p " + myWhere;
                                        StringBuilder mySql = new StringBuilder(
                                            "SELECT p.id_peminjaman, p.id_mahasiswa, p.id_ruangan, p.tanggal, "
                                            + "p.jam_mulai, p.jam_selesai, p.keperluan, p.butuh_komputer, p.status, "
                                            + "p.created_at, p.catatan_admin, r.nama_ruangan, "
                                            + "m.nama AS nama_pemohon, m.nim "
                                            + "FROM peminjaman_ruangan p LEFT JOIN ruangan r ON p.id_ruangan = r.id_ruangan "
                                            + "JOIN mahasiswa m ON p.id_mahasiswa = m.id_mahasiswa " + myWhere);
                                        if ("created_asc".equals(mySortBy)) {
                                            mySql.append(" ORDER BY p.created_at IS NULL ASC, p.created_at ASC, p.id_peminjaman ASC");
                                        } else if ("usage_asc".equals(mySortBy)) {
                                            mySql.append(" ORDER BY p.tanggal ASC, p.jam_mulai ASC, p.created_at ASC, p.id_peminjaman ASC");
                                        } else if ("usage_desc".equals(mySortBy)) {
                                            mySql.append(" ORDER BY p.tanggal DESC, p.jam_mulai DESC, p.created_at DESC, p.id_peminjaman DESC");
                                        } else if ("priority_created_asc".equals(mySortBy)) {
                                            mySql.append(" ORDER BY CASE WHEN p.butuh_komputer = 'Ya' THEN 0 ELSE 1 END ASC, p.created_at IS NULL ASC, p.created_at ASC, p.id_peminjaman ASC");
                                        } else {
                                            mySql.append(" ORDER BY p.created_at IS NULL ASC, p.created_at DESC, p.id_peminjaman DESC");
                                        }
                                        mySql.append(" LIMIT ? OFFSET ?");

                                        long myTotalRows = 0L;
                                        long myTotalPages = 1L;
                                        int myCurrentPage = 1;
                                        boolean myDataLoaded = false;
                                        try (Connection connData = Koneksi.getConnection()) {
                                            if (connData == null) throw new SQLException("Koneksi database gagal.");

                                            try (PreparedStatement psCount = connData.prepareStatement(countSql)) {
                                                int pi = 1;
                                                psCount.setInt(pi++, idMahasiswa);
                                                for (String param : myParams) psCount.setString(pi++, param);
                                                try (ResultSet rsCount = psCount.executeQuery()) {
                                                    if (rsCount.next()) myTotalRows = rsCount.getLong(1);
                                                }
                                            }

                                            myTotalPages = Math.max(1L, (myTotalRows + myPageSize - 1L) / myPageSize);
                                            myCurrentPage = (int) Math.min((long) requestedMyPage, myTotalPages);
                                            long myOffset = ((long) myCurrentPage - 1L) * myPageSize;

                                            try (PreparedStatement psData = connData.prepareStatement(mySql.toString())) {
                                                int pi = 1;
                                                psData.setInt(pi++, idMahasiswa);
                                                for (String param : myParams) psData.setString(pi++, param);
                                                psData.setInt(pi++, myPageSize);
                                                psData.setLong(pi++, myOffset);
                                                try (ResultSet rsData = psData.executeQuery()) {
                                                    while (rsData.next()) {
                                                        String r = rsData.getString("nama_ruangan");
                                                        if (r == null) r = rsData.getString("id_ruangan");
                                                        String k = rsData.getString("keperluan");
                                                        String t = rsData.getString("tanggal");
                                                        String jmRaw = rsData.getString("jam_mulai");
                                                        String jsRaw = rsData.getString("jam_selesai");
                                                        String jm = jmRaw == null ? "-" : jmRaw.substring(0, 5).replace(":", ".");
                                                        String js = jsRaw == null ? "-" : jsRaw.substring(0, 5).replace(":", ".");
                                                        String st = rsData.getString("status");
                                                        int idP = rsData.getInt("id_peminjaman");
                                                        int ownerId = rsData.getInt("id_mahasiswa");
                                                        Timestamp cAt = rsData.getTimestamp("created_at");
                                                        String ca = cAt == null ? "-" : new java.text.SimpleDateFormat("dd-MM-yyyy HH:mm:ss").format(cAt);
                                                        String adminNote = rsData.getString("catatan_admin");
                                                        String badgeColor = "bg-warning text-dark";
                                                        String badgeText = st;
                                                        if ("Approved".equals(st)) { badgeColor = "bg-success"; badgeText = "Disetujui"; }
                                                        else if ("Rejected".equals(st)) { badgeColor = "bg-danger"; badgeText = "Ditolak"; }
                                                        else if ("Selesai".equals(st)) { badgeColor = "bg-secondary"; badgeText = "Selesai"; }
                                    %>
                                    <tr>
                                        <td>
                                            <div class="fw-semibold"><%= escapeHtml(rsData.getString("nama_pemohon")) %></div>
                                            <small class="text-muted"><%= escapeHtml(rsData.getString("nim")) %></small>
                                        </td>
                                        <td class="text-start">
                                            <div class="fw-semibold"><%= escapeHtml(r) %></div>
                                            <small><%= escapeHtml(k) %></small><br>
                                            <small class="text-muted">Komputer: <%= escapeHtml(rsData.getString("butuh_komputer")) %></small>
                                        </td>
                                        <td><%= t %><br><span class="text-primary fw-medium"><%= jm %> - <%= js %> WIB</span></td>
                                        <td><small><%= ca %></small></td>
                                        <td><span class="badge <%= badgeColor %>"><%= badgeText %></span></td>
                                        <td><small class="text-secondary"><%= adminNote == null || adminNote.trim().isEmpty() ? "-" : escapeHtml(adminNote) %></small></td>
                                        <td>
                                            <% if ("Pending".equals(st) && ownerId == idMahasiswa) { %>
                                                <a href="PeminjamanServlet?action=cancel&id=<%= idP %>" class="btn btn-sm btn-outline-danger" onclick="return confirm('Yakin ingin membatalkan pengajuan ini?')">Batal</a>
                                            <% } else { %><span class="text-muted">-</span><% } %>
                                        </td>
                                    </tr>
                                    <%      }
                                                }
                                            }
                                            myDataLoaded = true;
                                        } catch (Exception e) {
                                            application.log("Gagal memuat riwayat pengajuan mahasiswa.", e);
                                            out.print("<tr><td colspan='7' class='text-danger py-3'>Data tidak dapat dimuat. Periksa koneksi database.</td></tr>");
                                        }
                                        if (myDataLoaded && myTotalRows == 0L) {
                                            out.print("<tr><td colspan='7' class='py-4 text-muted'>Tidak ada pengajuan yang sesuai dengan filter.</td></tr>");
                                        }
                                    %>
                                </tbody>
                            </table>
                        </div>
                        <% if (myDataLoaded) { %>
                        <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 px-3 py-3 border-top">
                            <small class="text-muted">Total <%= myTotalRows %> pengajuan · Halaman <%= myCurrentPage %> dari <%= myTotalPages %> · Maksimal <%= myPageSize %> data per halaman</small>
                            <div class="btn-group btn-group-sm" role="group" aria-label="Navigasi halaman pengajuan">
                                <% if (myCurrentPage > 1) { %>
                                    <a class="btn btn-outline-secondary" href="<%= buildStudentPageUrl(myCurrentPage - 1, myStatusFilter, myRoomFilter, myCreatedFrom, myCreatedTo, myUsageFrom, myUsageTo, mySortBy) %>"><i class="bi bi-chevron-left"></i> Sebelumnya</a>
                                <% } else { %>
                                    <button type="button" class="btn btn-outline-secondary" disabled><i class="bi bi-chevron-left"></i> Sebelumnya</button>
                                <% } %>
                                <% if (myCurrentPage < myTotalPages) { %>
                                    <a class="btn btn-outline-secondary" href="<%= buildStudentPageUrl(myCurrentPage + 1, myStatusFilter, myRoomFilter, myCreatedFrom, myCreatedTo, myUsageFrom, myUsageTo, mySortBy) %>">Berikutnya <i class="bi bi-chevron-right"></i></a>
                                <% } else { %>
                                    <button type="button" class="btn btn-outline-secondary" disabled>Berikutnya <i class="bi bi-chevron-right"></i></button>
                                <% } %>
                            </div>
                        </div>
                        <% } %>
                    </div>
                </div>
            </div>

        </div>
    </div>
    
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        function refreshMyApplications() {
            const form = document.getElementById('myFilterForm');
            if (!form) {
                window.location.href = 'dashboard-mahasiswa.jsp?_refresh=' + Date.now();
                return;
            }
            // Baca semua nilai filter yang sedang dipilih dan lakukan navigasi GET penuh.
            // Ini menghindari validasi submit form dan memaksa permintaan data baru ke server.
            const params = new URLSearchParams(new FormData(form));
            params.set('_refresh', String(Date.now()));
            window.location.href = 'dashboard-mahasiswa.jsp?' + params.toString();
        }
    </script>
</body>
</html>