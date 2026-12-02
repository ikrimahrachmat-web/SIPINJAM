<%@page import="java.sql.*, config.Koneksi, config.PrioritasPeminjaman, config.JadwalBentrok, config.StatusPeminjamanUpdater, service.Algoritma, service.PrioritasPeminjamanService, java.util.*"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%!
    private String escapeAdminHtml(String value) {
        if (value == null) return "";
        return value.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
                    .replace("\"", "&quot;").replace("'", "&#39;");
    }
%>
<%
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    response.setHeader("Pragma", "no-cache");
    response.setDateHeader("Expires", 0);
    String adminSession = (String) session.getAttribute("admin");
    if (adminSession == null) {
        response.sendRedirect("login-admin.jsp?status=error&message=" + java.net.URLEncoder.encode("Silakan login sebagai Admin terlebih dahulu!", "UTF-8"));
        return;
    }
    // Telemetri ringan untuk memisahkan sumber TTFB pada setiap tahap dashboard.
    long adminPerfStart = System.nanoTime();
    long adminPerfUpdater = 0L;
    long adminPerfPriority = 0L;
    long adminPerfCount = 0L;
    long adminPerfNullCheck = 0L;
    long adminPerfPageQuery = 0L;
    long adminPerfConflictBatch = 0L;

    // Sinkronkan status booking yang sudah berakhir sebelum tabel admin dimuat.
    long adminStageStart = System.nanoTime();
    try (Connection statusConn = Koneksi.getConnection()) {
        if (statusConn != null) StatusPeminjamanUpdater.tandaiYangSudahBerakhir(statusConn);
    } catch (Exception ex) {
        application.log("Gagal memperbarui status booking yang berakhir pada dashboard admin.", ex);
    } finally {
        adminPerfUpdater = System.nanoTime() - adminStageStart;
    }

    // Ambil dan validasi parameter filter dari URL (GET).
    String statusFilter = request.getParameter("statusFilter");
    if (statusFilter == null || !("Pending".equals(statusFilter) || "Approved".equals(statusFilter)
            || "Rejected".equals(statusFilter) || "Selesai".equals(statusFilter))) {
        statusFilter = "";
    }

    String createdFrom = request.getParameter("createdFrom");
    String createdTo = request.getParameter("createdTo");
    String usageFrom = request.getParameter("usageFrom");
    String usageTo = request.getParameter("usageTo");
    if (createdFrom == null || !createdFrom.matches("\\d{4}-\\d{2}-\\d{2}")) createdFrom = "";
    if (createdTo == null || !createdTo.matches("\\d{4}-\\d{2}-\\d{2}")) createdTo = "";
    if (usageFrom == null || !usageFrom.matches("\\d{4}-\\d{2}-\\d{2}")) usageFrom = "";
    if (usageTo == null || !usageTo.matches("\\d{4}-\\d{2}-\\d{2}")) usageTo = "";

    String roomFilter = request.getParameter("roomFilter");
    if (roomFilter == null || !roomFilter.matches("[A-Za-z0-9_-]+")) roomFilter = "";

    String sortBy = request.getParameter("sortBy");
    if (!("priority_created_asc".equals(sortBy) || "created_desc".equals(sortBy)
            || "created_asc".equals(sortBy) || "usage_asc".equals(sortBy) || "usage_desc".equals(sortBy))) {
        sortBy = "priority_created_asc";
    }

    // Pagination server-side: browser hanya menerima 50 baris setiap halaman.
    int pageSize = 50;
    int currentPage = 1;
    try {
        String pageParam = request.getParameter("page");
        if (pageParam != null) currentPage = Math.max(1, Integer.parseInt(pageParam));
    } catch (NumberFormatException ignored) { currentPage = 1; }
    String paginationBaseUrl = "dashboard-admin.jsp?statusFilter=" + statusFilter
            + "&roomFilter=" + roomFilter + "&sortBy=" + sortBy
            + "&createdFrom=" + createdFrom + "&createdTo=" + createdTo
            + "&usageFrom=" + usageFrom + "&usageTo=" + usageTo;
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dashboard Admin - SipinjamRuang</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        body { font-family: 'Inter', -apple-system, BlinkMacSystemFont, sans-serif; background-color: #f8fafc; color: #1e293b; }
        .app-navbar { background-color: #ffffff; border-bottom: 1px solid #e2e8f0; }
        .brand-logo { font-weight: 700; color: #0f172a; font-size: 1.15rem; letter-spacing: -0.02em; }
        .content-card { background: #ffffff; border: 1px solid #e2e8f0; border-radius: 12px; overflow: hidden; }
        .card-header-title { padding: 14px 20px; font-size: 0.85rem; font-weight: 700; text-transform: uppercase; letter-spacing: 0.05em; color: #475569; background-color: #f8fafc; border-bottom: 1px solid #e2e8f0; }
        .filter-label { font-size: .8rem; font-weight: 600; color: #475569; margin-bottom: .35rem; }
        .filter-card .form-control, .filter-card .form-select { font-size: .88rem; }
        .table th { white-space: nowrap; }
    </style>
</head>
<body>
    <header class="app-navbar py-3 sticky-top">
        <div class="container d-flex align-items-center justify-content-between">
            <a class="brand-logo text-decoration-none d-flex align-items-center gap-2" href="index.jsp">
                <i class="bi bi-shield-lock-fill text-primary"></i>
                <span>SipinjamRuang</span>
                <span class="badge bg-light text-secondary border fw-normal" style="font-size: 0.7rem;">Panel Admin</span>
            </a>
            <div class="d-flex align-items-center gap-3">
                <span class="small text-secondary fw-medium">Admin: <strong><%= adminSession %></strong></span>
                <a href="login-admin.jsp" class="btn btn-outline-secondary btn-sm fw-semibold">Logout</a>
            </div>
        </div>
    </header>

    <main class="container my-5" style="max-width: 1180px;">
        <div class="mb-4">
            <h1 class="h4 fw-bold mb-1" style="letter-spacing: -0.02em;">Persetujuan Peminjaman Ruangan</h1>
            <p class="text-muted small mb-0">Filter pengajuan berdasarkan status, waktu pengajuan, waktu penggunaan, dan ruangan. Daftar menggunakan pagination server-side agar tetap responsif pada data besar.</p>
            <div class="d-flex flex-wrap align-items-center gap-2 mt-2" aria-label="Informasi algoritma aktif">
                <span class="small text-secondary fw-semibold">Algoritma aktif pada server:</span>
                <span class="badge rounded-pill bg-primary"><i class="bi bi-cpu me-1"></i><%= Algoritma.aktif().name() %></span>
                <span class="badge bg-light text-dark border">Deteksi bentrok: <%= Algoritma.aktif().name() %></span>
                <span class="badge bg-light text-dark border">Prioritas antrean: <%= Algoritma.aktif().name() %></span>
            </div>
            <div class="alert alert-info py-2 mt-3 mb-0 small"><strong>Aturan keputusan:</strong> antrean default adalah komputer <strong>Ya</strong>, lalu <code>created_at</code> paling awal, kemudian ID terkecil. Admin boleh memproses pengajuan di luar urutan hanya setelah konfirmasi eksplisit dan mengisi alasan mendahului prioritas. Filter hanya mengubah tampilan, bukan antrean keputusan.</div>
        </div>

        <%
            String alertStatus = request.getParameter("status");
            if ("approved".equals(alertStatus)) {
        %>
            <div class="alert alert-success alert-dismissible fade show border-0 shadow-sm" role="alert">
                <i class="bi bi-check-circle-fill me-2"></i> Pengajuan peminjaman berhasil disetujui (Approved).
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        <% } else if ("rejected".equals(alertStatus)) { %>
            <div class="alert alert-warning alert-dismissible fade show border-0 shadow-sm" role="alert">
                <i class="bi bi-x-circle-fill me-2"></i> Pengajuan peminjaman telah ditolak (Rejected).
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        <% } %>

        <div class="content-card filter-card shadow-sm mb-4">
            <div class="card-header-title d-flex align-items-center gap-2">
                <i class="bi bi-funnel"></i><span>Filter Pengajuan</span>
            </div>
            <form method="get" action="dashboard-admin.jsp" class="p-3">
                <div class="row g-3 align-items-end">
                    <div class="col-12 col-md-6 col-lg-4">
                        <label for="statusFilter" class="form-label filter-label">Status pengajuan</label>
                        <select class="form-select" id="statusFilter" name="statusFilter">
                            <option value="" <%= "".equals(statusFilter) ? "selected" : "" %>>Semua status</option>
                            <option value="Pending" <%= "Pending".equals(statusFilter) ? "selected" : "" %>>Belum disetujui (Pending)</option>
                            <option value="Approved" <%= "Approved".equals(statusFilter) ? "selected" : "" %>>Disetujui</option>
                            <option value="Rejected" <%= "Rejected".equals(statusFilter) ? "selected" : "" %>>Ditolak</option>
                            <option value="Selesai" <%= "Selesai".equals(statusFilter) ? "selected" : "" %>>Selesai</option>
                        </select>
                    </div>
                    <div class="col-12 col-md-6 col-lg-4">
                        <label for="roomFilter" class="form-label filter-label">Ruangan</label>
                        <select class="form-select" id="roomFilter" name="roomFilter">
                            <option value="">Semua ruangan</option>
                            <%
                                try (Connection roomConn = Koneksi.getConnection()) {
                                    if (roomConn != null) {
                                        try (PreparedStatement roomPs = roomConn.prepareStatement("SELECT id_ruangan, nama_ruangan FROM RUANGAN ORDER BY nama_ruangan ASC");
                                             ResultSet roomRs = roomPs.executeQuery()) {
                                            while (roomRs.next()) {
                                                String roomId = roomRs.getString("id_ruangan");
                                                String roomName = roomRs.getString("nama_ruangan");
                            %>
                            <option value="<%= roomId %>" <%= roomId.equals(roomFilter) ? "selected" : "" %>><%= roomName %></option>
                            <%
                                            }
                                        }
                                    }
                                } catch (Exception roomError) {
                                    // Kegagalan daftar ruangan tidak menghentikan rendering filter lainnya.
                                }
                            %>
                        </select>
                    </div>
                    <div class="col-12 col-md-6 col-lg-4">
                        <label for="sortBy" class="form-label filter-label">Urutan data</label>
                        <select class="form-select" id="sortBy" name="sortBy">
                            <option value="priority_created_asc" <%= "priority_created_asc".equals(sortBy) ? "selected" : "" %>>Prioritas komputer, pengajuan terlama</option>
                            <option value="created_desc" <%= "created_desc".equals(sortBy) ? "selected" : "" %>>Waktu pengajuan terbaru</option>
                            <option value="created_asc" <%= "created_asc".equals(sortBy) ? "selected" : "" %>>Waktu pengajuan terlama</option>
                            <option value="usage_asc" <%= "usage_asc".equals(sortBy) ? "selected" : "" %>>Waktu penggunaan terdekat</option>
                            <option value="usage_desc" <%= "usage_desc".equals(sortBy) ? "selected" : "" %>>Waktu penggunaan terjauh</option>
                        </select>
                    </div>

                    <div class="col-12"><hr class="my-0"></div>
                    <div class="col-12 col-md-6 col-lg-3">
                        <label for="createdFrom" class="form-label filter-label">Pengajuan dibuat — dari</label>
                        <input type="date" class="form-control" id="createdFrom" name="createdFrom" value="<%= createdFrom %>">
                    </div>
                    <div class="col-12 col-md-6 col-lg-3">
                        <label for="createdTo" class="form-label filter-label">Pengajuan dibuat — sampai</label>
                        <input type="date" class="form-control" id="createdTo" name="createdTo" value="<%= createdTo %>">
                    </div>
                    <div class="col-12 col-md-6 col-lg-3">
                        <label for="usageFrom" class="form-label filter-label">Tanggal penggunaan — dari</label>
                        <input type="date" class="form-control" id="usageFrom" name="usageFrom" value="<%= usageFrom %>">
                    </div>
                    <div class="col-12 col-md-6 col-lg-3">
                        <label for="usageTo" class="form-label filter-label">Tanggal penggunaan — sampai</label>
                        <input type="date" class="form-control" id="usageTo" name="usageTo" value="<%= usageTo %>">
                    </div>
                    <div class="col-12 d-flex flex-wrap gap-2 pt-1">
                        <button type="submit" class="btn btn-primary btn-sm px-3"><i class="bi bi-search me-1"></i>Terapkan Filter</button>
                        <a href="dashboard-admin.jsp" class="btn btn-outline-secondary btn-sm px-3"><i class="bi bi-arrow-counterclockwise me-1"></i>Reset</a>
                    </div>
                </div>
            </form>
        </div>

        <div class="content-card shadow-sm">
            <div class="card-header-title d-flex justify-content-between align-items-center">
                <span>Daftar Pengajuan Masuk</span>
                <span class="badge bg-light text-secondary border fw-normal">Real-time DB</span>
            </div>
            <div class="p-0">
                <div class="table-responsive">
                    <table class="table align-middle mb-0 text-center" style="font-size: 0.88rem;">
                        <thead>
                            <tr class="text-secondary small text-uppercase" style="border-bottom: 1px solid #e2e8f0;">
                                <th class="py-3">Pemohon</th>
                                <th class="py-3">Ruangan & Kegiatan</th>
                                <th class="py-3">Waktu Penggunaan</th>
                                <th class="py-3">Waktu Pengajuan</th>
                                <th class="py-3">Status</th>
                                <th class="py-3">Aksi Persetujuan</th>
                            </tr>
                        </thead>
                        <tbody>
                            <%
                                Connection conn = null;
                                PreparedStatement stmt = null;
                                ResultSet rs = null;
                                int jumlahTotalData = 0;
                                int jumlahHalaman = 1;
                                int jumlahDitampilkan = 0;
                                try {
                                    conn = Koneksi.getConnection();
                                    int idPendingPrioritas = -1;
                                    int offset = 0;
                                    if (conn != null) {
                                        // Badge antrean dan ApprovalServlet memakai satu implementasi prioritas produksi.
                                        long priorityStart = System.nanoTime();
                                        Integer prioritasTeratas = PrioritasPeminjamanService.cariIdTeratasProduksi(conn);
                                        adminPerfPriority += System.nanoTime() - priorityStart;
                                        if (prioritasTeratas != null) idPendingPrioritas = prioritasTeratas;

                                        StringBuilder fromWhere = new StringBuilder(
                                            " FROM PEMINJAMAN_RUANGAN p " +
                                            "JOIN RUANGAN r ON p.id_ruangan = r.id_ruangan " +
                                            "JOIN MAHASISWA m ON p.id_mahasiswa = m.id_mahasiswa WHERE 1=1 "
                                        );
                                        // COUNT hanya membutuhkan tabel transaksi. Foreign key menjamin
                                        // pasangan ruangan/mahasiswa valid, sehingga JOIN tidak diperlukan.
                                        StringBuilder countFromWhere = new StringBuilder(
                                            " FROM PEMINJAMAN_RUANGAN p WHERE 1=1 "
                                        );
                                        List<String> params = new ArrayList<String>();

                                        if (!statusFilter.isEmpty()) {
                                            fromWhere.append(" AND p.status = ? ");
                                            countFromWhere.append(" AND p.status = ? ");
                                            params.add(statusFilter);
                                        }
                                        if (!createdFrom.isEmpty()) {
                                            // Range langsung pada DATETIME agar indeks created_at dapat dimanfaatkan.
                                            fromWhere.append(" AND p.created_at >= ? ");
                                            countFromWhere.append(" AND p.created_at >= ? ");
                                            params.add(createdFrom + " 00:00:00");
                                        }
                                        if (!createdTo.isEmpty()) {
                                            fromWhere.append(" AND p.created_at < DATE_ADD(?, INTERVAL 1 DAY) ");
                                            countFromWhere.append(" AND p.created_at < DATE_ADD(?, INTERVAL 1 DAY) ");
                                            params.add(createdTo);
                                        }
                                        if (!usageFrom.isEmpty()) {
                                            fromWhere.append(" AND p.tanggal >= ? ");
                                            countFromWhere.append(" AND p.tanggal >= ? ");
                                            params.add(usageFrom);
                                        }
                                        if (!usageTo.isEmpty()) {
                                            fromWhere.append(" AND p.tanggal <= ? ");
                                            countFromWhere.append(" AND p.tanggal <= ? ");
                                            params.add(usageTo);
                                        }
                                        if (!roomFilter.isEmpty()) {
                                            fromWhere.append(" AND p.id_ruangan = ? ");
                                            countFromWhere.append(" AND p.id_ruangan = ? ");
                                            params.add(roomFilter);
                                        }

                                        // Hitung total data langsung dari tabel transaksi (tanpa JOIN dimensi).
                                        // Ini menghindari satu juta lookup mahasiswa/ruangan pada filter histori.
                                        String sqlCount = "SELECT COUNT(*) " + countFromWhere.toString();
                                        long countStart = System.nanoTime();
                                        try (PreparedStatement psCount = conn.prepareStatement(sqlCount)) {
                                            for (int i = 0; i < params.size(); i++) psCount.setString(i + 1, params.get(i));
                                            try (ResultSet rsCount = psCount.executeQuery()) {
                                                if (rsCount.next()) jumlahTotalData = rsCount.getInt(1);
                                            }
                                        } finally {
                                            adminPerfCount += System.nanoTime() - countStart;
                                        }
                                        jumlahHalaman = Math.max(1, (int) Math.ceil(jumlahTotalData / (double) pageSize));
                                        if (currentPage > jumlahHalaman) currentPage = jumlahHalaman;
                                        if (currentPage < 1) currentPage = 1;
                                        offset = (currentPage - 1) * pageSize;

                                        // Satu klausa urutan dipakai bersama agar batch bentrok dan tabel
                                        // menargetkan tepat 50 pengajuan yang sama.
                                        String orderByClause;
                                        if ("created_desc".equals(sortBy)) {
                                            orderByClause = " ORDER BY p.created_at IS NULL ASC, p.created_at DESC, p.id_peminjaman DESC";
                                        } else if ("created_asc".equals(sortBy)) {
                                            orderByClause = " ORDER BY p.created_at IS NULL ASC, p.created_at ASC, p.id_peminjaman ASC";
                                        } else if ("usage_asc".equals(sortBy)) {
                                            orderByClause = " ORDER BY p.tanggal ASC, p.jam_mulai ASC, p.created_at IS NULL ASC, p.created_at ASC, p.id_peminjaman ASC";
                                        } else if ("usage_desc".equals(sortBy)) {
                                            orderByClause = " ORDER BY p.tanggal DESC, p.jam_mulai DESC, p.created_at IS NULL ASC, p.created_at DESC, p.id_peminjaman DESC";
                                        } else {
                                            orderByClause = " ORDER BY " + PrioritasPeminjaman.ORDER_BY_SQL;
                                        }

                                        // Khusus histori Selesai tanpa filter tambahan: jika tidak ada created_at NULL,
                                        // urutan ENUM('Ya','Tidak') ASC identik dengan Ya lebih dahulu. Bentuk ini
                                        // selaras dengan idx_pr_status_queue(status,butuh_komputer,created_at,id)
                                        // sehingga MySQL dapat membaca halaman langsung dari indeks tanpa filesort.
                                        boolean optimasiSelesaiPrioritas = false;
                                        long nullCheckStart = System.nanoTime();
                                        if ("Selesai".equals(statusFilter)
                                                && "priority_created_asc".equals(sortBy)
                                                && createdFrom.isEmpty() && createdTo.isEmpty()
                                                && usageFrom.isEmpty() && usageTo.isEmpty()
                                                && roomFilter.isEmpty()) {
                                            // Dua probe ini mengisi seluruh prefix indeks (status,butuh_komputer,created_at).
                                            // Jangan mencari NULL hanya dengan status + created_at karena kolom butuh_komputer
                                            // berada di tengah indeks dan dapat memicu scan histori yang sangat besar.
                                            String sqlCekNull = "SELECT EXISTS ("
                                                    + "SELECT 1 FROM peminjaman_ruangan "
                                                    + "WHERE status = 'Selesai' AND butuh_komputer = 'Ya' "
                                                    + "AND created_at IS NULL LIMIT 1) "
                                                    + "OR EXISTS (SELECT 1 FROM peminjaman_ruangan "
                                                    + "WHERE status = 'Selesai' AND butuh_komputer = 'Tidak' "
                                                    + "AND created_at IS NULL LIMIT 1)";
                                            try (PreparedStatement psNull = conn.prepareStatement(sqlCekNull);
                                                 ResultSet rsNull = psNull.executeQuery()) {
                                                optimasiSelesaiPrioritas = rsNull.next() && rsNull.getInt(1) == 0;
                                            }
                                            if (optimasiSelesaiPrioritas) {
                                                orderByClause = " ORDER BY p.butuh_komputer ASC, "
                                                        + "p.created_at ASC, p.id_peminjaman ASC";
                                            }
                                        }
                                        adminPerfNullCheck += System.nanoTime() - nullCheckStart;

                                        // Statement halaman dibuat scroll-insensitive (maksimal 50 baris):
                                        // interval bentrok dikumpulkan dari result set yang sama, lalu cursor
                                        // dikembalikan ke awal. Tidak perlu mengulang query halaman.
                                        StringBuilder sql = new StringBuilder(
                                            "SELECT p.*, r.nama_ruangan, m.nim, m.nama " + fromWhere.toString()
                                                    + orderByClause + " LIMIT ? OFFSET ?"
                                        );

                                        long pageQueryStart = System.nanoTime();
                                        stmt = conn.prepareStatement(sql.toString(),
                                                ResultSet.TYPE_SCROLL_INSENSITIVE, ResultSet.CONCUR_READ_ONLY);
                                        for (int i = 0; i < params.size(); i++) stmt.setString(i + 1, params.get(i));
                                        stmt.setInt(params.size() + 1, pageSize);
                                        stmt.setInt(params.size() + 2, offset);
                                        rs = stmt.executeQuery();
                                        List<JadwalBentrok.PermintaanBentrok> permintaanBentrok = new ArrayList<JadwalBentrok.PermintaanBentrok>();
                                        while (rs.next()) {
                                            permintaanBentrok.add(new JadwalBentrok.PermintaanBentrok(
                                                    rs.getInt("id_peminjaman"), rs.getString("id_ruangan"),
                                                    rs.getDate("tanggal"), rs.getTime("jam_mulai"),
                                                    rs.getTime("jam_selesai")));
                                        }
                                        rs.beforeFirst();
                                        adminPerfPageQuery += System.nanoTime() - pageQueryStart;
                                        long conflictStart = System.nanoTime();
                                        Map<Integer, JadwalBentrok.HasilBentrokTerbatas> bentrokPerPengajuan =
                                                JadwalBentrok.cariBentrokTerbatasBatch(
                                                        conn, permintaanBentrok, Algoritma.aktif(), 5);
                                        adminPerfConflictBatch += System.nanoTime() - conflictStart;
                                        boolean adaData = false;
                                        while (rs.next()) {
                                            adaData = true;
                                            jumlahDitampilkan++;
                                            int id = rs.getInt("id_peminjaman");
                                            String st = rs.getString("status");
                                            String butuhKomp = rs.getString("butuh_komputer");
                                            Timestamp createdAt = rs.getTimestamp("created_at");
                                            String waktuPengajuan = createdAt != null
                                                ? new java.text.SimpleDateFormat("dd-MM-yyyy HH:mm:ss").format(createdAt) : "-";
                                            String statusTampil = "Approved".equals(st) ? "Disetujui" : ("Rejected".equals(st) ? "Ditolak" : ("Selesai".equals(st) ? "Selesai" : "Pending"));
                                            String badgeClass = "Approved".equals(st) ? "bg-success-subtle text-success border border-success-subtle"
                                                : ("Rejected".equals(st) ? "bg-danger-subtle text-danger border border-danger-subtle"
                                                : ("Selesai".equals(st) ? "bg-secondary-subtle text-secondary border border-secondary-subtle"
                                                : "bg-warning-subtle text-warning-emphasis border border-warning-subtle"));
                                            Time mulai = rs.getTime("jam_mulai");
                                            Time selesai = rs.getTime("jam_selesai");
                                            String jMulai = mulai != null ? mulai.toString().substring(0, 5).replace(":", ".") : "-";
                                            String jSelesai = selesai != null ? selesai.toString().substring(0, 5).replace(":", ".") : "-";
                                            // Bentrok sudah diproses secara batch untuk halaman aktif.
                                            // Maksimal lima contoh ditampilkan; tanda tambahan menjelaskan
                                            // bahwa masih ada bentrok lain tanpa membanjiri HTML dashboard.
                                            JadwalBentrok.HasilBentrokTerbatas hasilBentrok = bentrokPerPengajuan.get(id);
                                            List<JadwalBentrok.JadwalTetap> bentrokTetap = hasilBentrok == null
                                                    ? Collections.<JadwalBentrok.JadwalTetap>emptyList()
                                                    : hasilBentrok.getJadwal();
                                            String namaKegiatanUntukTanda = rs.getString("keperluan");
                                            String kegiatanLower = namaKegiatanUntukTanda == null ? "" : namaKegiatanUntukTanda.toLowerCase(java.util.Locale.ROOT);
                                            boolean punyaPenandaPengecualian = kegiatanLower.contains("kelas diliburkan") || kegiatanLower.contains("pengganti");
                                            boolean iniPrioritasTeratas = "Pending".equals(st) && id == idPendingPrioritas;
                            %>
                                            <tr>
                                                <td>
                                                    <div class="fw-medium"><%= rs.getString("nama") %></div>
                                                    <small class="text-muted"><%= rs.getString("nim") %></small>
                                                </td>
                                                <td>
                                                    <div class="fw-semibold text-primary"><%= rs.getString("nama_ruangan") %></div>
                                                    <small class="text-secondary"><%= escapeAdminHtml(rs.getString("keperluan")) %> (Komputer: <%= "Ya".equals(butuhKomp) ? "Ya" : "Tidak" %>)</small>
                                                    <% if (!bentrokTetap.isEmpty()) { %>
                                                        <div class="alert alert-danger text-start small py-2 px-2 mt-2 mb-0">
                                                            <div class="fw-bold mb-1"><i class="bi bi-exclamation-triangle-fill me-1"></i>Bentrok dengan jadwal kuliah tetap</div>
                                                            <ul class="mb-1 ps-3">
                                                                <% for (JadwalBentrok.JadwalTetap jadwalBentrok : bentrokTetap) { %>
                                                                    <li><strong><%= escapeAdminHtml(jadwalBentrok.getMataKuliah()) %></strong> — kelas <%= escapeAdminHtml(jadwalBentrok.getNamaKelas()) %>, <%= escapeAdminHtml(jadwalBentrok.getHari()) %> <%= jadwalBentrok.getJamMulaiTampil() %>–<%= jadwalBentrok.getJamSelesaiTampil() %> WIB, <%= escapeAdminHtml(jadwalBentrok.getNamaRuangan()) %>.</li>
                                                                <% } %>
                                                            </ul>
                                                            <% if (hasilBentrok != null && hasilBentrok.isAdaLainnya()) { %>
                                                                <div class="text-muted mt-1">Ditampilkan 5 contoh; terdapat bentrok lainnya.</div>
                                                            <% } %>
                                                            <% if (punyaPenandaPengecualian) { %>
                                                                <div class="text-dark">Kegiatan mencantumkan penanda <strong>Pengganti/Kelas Diliburkan</strong>. Verifikasi keterangan sebelum mengambil keputusan.</div>
                                                            <% } else { %>
                                                                <div class="text-dark">Periksa apakah kelas tetap berjalan sebelum mengambil keputusan. Pengecualian harus mencantumkan kata <strong>Pengganti</strong> atau <strong>Kelas Diliburkan</strong>.</div>
                                                            <% } %>
                                                        </div>
                                                    <% } %>
                                                </td>
                                                <td>
                                                    <span class="d-block text-secondary" style="font-size: 0.8rem;"><%= rs.getDate("tanggal") %></span>
                                                    <small class="text-muted"><%= jMulai %> - <%= jSelesai %> WIB</small>
                                                </td>
                                                <td>
                                                    <span class="d-block text-secondary" style="font-size: 0.8rem;"><%= waktuPengajuan %></span>
                                                    <small class="text-muted">Tanggal & jam masuk</small>
                                                </td>
                                                <td>
                                                    <span class="badge <%= badgeClass %> px-2 py-1"><%= statusTampil %></span>
                                                    <% String catatanTersimpan = rs.getString("catatan_admin"); if (catatanTersimpan != null && !catatanTersimpan.trim().isEmpty()) { %>
                                                        <small class="d-block text-muted mt-1" title="Keterangan admin">Catatan: <%= catatanTersimpan.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;") %></small>
                                                    <% } %>
                                                </td>
                                                <td>
                                                    <% if ("Pending".equals(st)) { %>
                                                        <div class="d-flex flex-column justify-content-center gap-2" style="min-width: 155px;">
                                                            <% if (iniPrioritasTeratas) { %>
                                                                <span class="badge bg-primary-subtle text-primary border border-primary-subtle">Prioritas teratas</span>
                                                            <% } else { %>
                                                                <span class="badge bg-warning-subtle text-warning-emphasis border border-warning-subtle">Bukan prioritas teratas</span>
                                                                <small class="text-muted">Perlu konfirmasi dan alasan jika diproses sekarang.</small>
                                                            <% } %>
                                                            <form id="approve-form-<%= id %>" method="post" action="ApprovalServlet" class="m-0 decision-form" data-decision="approve" data-priority-top="<%= iniPrioritasTeratas %>" data-applicant="<%= escapeAdminHtml(rs.getString("nama")) %>" data-booking-id="<%= id %>">
                                                                <input type="hidden" name="action" value="approve">
                                                                <input type="hidden" name="id" value="<%= id %>">
                                                                <input type="hidden" name="confirmation" value="">
                                                                <input type="hidden" name="priorityOverride" value="">
                                                                <input type="hidden" name="catatan_admin" value="">
                                                                <input type="hidden" name="statusFilter" value="<%= statusFilter %>">
                                                                <input type="hidden" name="roomFilter" value="<%= roomFilter %>">
                                                                <input type="hidden" name="sortBy" value="<%= sortBy %>">
                                                                <input type="hidden" name="createdFrom" value="<%= createdFrom %>">
                                                                <input type="hidden" name="createdTo" value="<%= createdTo %>">
                                                                <input type="hidden" name="usageFrom" value="<%= usageFrom %>">
                                                                <input type="hidden" name="usageTo" value="<%= usageTo %>">
                                                                <button type="button" class="btn btn-success btn-sm w-100 open-decision-modal">Setujui</button>
                                                            </form>
                                                            <form id="reject-form-<%= id %>" method="post" action="ApprovalServlet" class="m-0 decision-form" data-decision="reject" data-priority-top="<%= iniPrioritasTeratas %>" data-applicant="<%= escapeAdminHtml(rs.getString("nama")) %>" data-booking-id="<%= id %>">
                                                                <input type="hidden" name="action" value="reject">
                                                                <input type="hidden" name="id" value="<%= id %>">
                                                                <input type="hidden" name="confirmation" value="">
                                                                <input type="hidden" name="priorityOverride" value="">
                                                                <input type="hidden" name="catatan_admin" value="">
                                                                <input type="hidden" name="statusFilter" value="<%= statusFilter %>">
                                                                <input type="hidden" name="roomFilter" value="<%= roomFilter %>">
                                                                <input type="hidden" name="sortBy" value="<%= sortBy %>">
                                                                <input type="hidden" name="createdFrom" value="<%= createdFrom %>">
                                                                <input type="hidden" name="createdTo" value="<%= createdTo %>">
                                                                <input type="hidden" name="usageFrom" value="<%= usageFrom %>">
                                                                <input type="hidden" name="usageTo" value="<%= usageTo %>">
                                                                <button type="button" class="btn btn-outline-danger btn-sm w-100 open-decision-modal">Tolak</button>
                                                            </form>
                                                        </div>
                                                    <% } else { %>
                                                        <span class="text-muted small">Tidak ada aksi</span>
                                                    <% } %>
                                                </td>
                                            </tr>
                            <%
                                        }
                                        if (!adaData) {
                                            out.print("<tr><td colspan='6' class='py-4 text-muted small'>Tidak ada pengajuan yang sesuai dengan filter.</td></tr>");
                                        }
                            %>
                                        <tr class="table-light"><td colspan="6" class="text-end small text-muted py-2">Menampilkan <strong><%= jumlahDitampilkan %></strong> dari <strong><%= jumlahTotalData %></strong> data yang sesuai filter (maksimal <%= pageSize %> data per halaman).</td></tr>
                            <%
                                    } else {
                                        out.print("<tr><td colspan='6' class='text-danger py-4'>Koneksi database gagal.</td></tr>");
                                    }
                                } catch (Exception e) {
                                    out.print("<tr><td colspan='6' class='text-danger py-4'>Terjadi kesalahan saat membaca data: " + e.getMessage() + "</td></tr>");
                                } finally {
                                    if (rs != null) try { rs.close(); } catch (Exception e) {}
                                    if (stmt != null) try { stmt.close(); } catch (Exception e) {}
                                    if (conn != null) try { conn.close(); } catch (Exception e) {}
                                }
                                long adminPerfTotal = System.nanoTime() - adminPerfStart;
                                application.log(String.format(java.util.Locale.ROOT,
                                        "[SiPinjamRuang][ADMIN_PERF] status=%s page=%d updater=%.2fms priority=%.2fms count=%.2fms nullCheck=%.2fms pageQuery=%.2fms conflictBatch=%.2fms total=%.2fms",
                                        statusFilter, currentPage,
                                        adminPerfUpdater / 1_000_000.0,
                                        adminPerfPriority / 1_000_000.0,
                                        adminPerfCount / 1_000_000.0,
                                        adminPerfNullCheck / 1_000_000.0,
                                        adminPerfPageQuery / 1_000_000.0,
                                        adminPerfConflictBatch / 1_000_000.0,
                                        adminPerfTotal / 1_000_000.0));
                            %>
                        </tbody>
                    </table>
                </div>
                <% if (jumlahTotalData > 0) { %>
                    <div class="d-flex flex-wrap align-items-center justify-content-between gap-2 border-top p-3">
                        <div class="small text-secondary">
                            Halaman <strong><%= currentPage %></strong> dari <strong><%= jumlahHalaman %></strong>
                            · Data <strong><%= ((currentPage - 1) * pageSize) + 1 %>–<%= Math.min(currentPage * pageSize, jumlahTotalData) %></strong>
                        </div>
                        <nav aria-label="Navigasi halaman pengajuan">
                            <ul class="pagination pagination-sm mb-0">
                                <li class="page-item <%= currentPage <= 1 ? "disabled" : "" %>"><a class="page-link" href="<%= paginationBaseUrl %>&page=1">Pertama</a></li>
                                <li class="page-item <%= currentPage <= 1 ? "disabled" : "" %>"><a class="page-link" href="<%= paginationBaseUrl %>&page=<%= Math.max(1, currentPage - 1) %>">Sebelumnya</a></li>
                                <li class="page-item disabled"><span class="page-link"><%= currentPage %> / <%= jumlahHalaman %></span></li>
                                <li class="page-item <%= currentPage >= jumlahHalaman ? "disabled" : "" %>"><a class="page-link" href="<%= paginationBaseUrl %>&page=<%= Math.min(jumlahHalaman, currentPage + 1) %>">Berikutnya</a></li>
                                <li class="page-item <%= currentPage >= jumlahHalaman ? "disabled" : "" %>"><a class="page-link" href="<%= paginationBaseUrl %>&page=<%= jumlahHalaman %>">Terakhir</a></li>
                            </ul>
                        </nav>
                    </div>
                <% } %>
            </div>
        </div>
    </main>

    <!-- Konfirmasi dua langkah: tombol tindakan membuka modal; admin menyatakan yakin dan memberi alasan bila mendahului prioritas. -->
    <div class="modal fade" id="decisionConfirmModal" tabindex="-1" aria-labelledby="decisionConfirmTitle" aria-hidden="true" data-bs-backdrop="static" data-bs-keyboard="false">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content border-0 shadow">
                <div class="modal-header">
                    <h5 class="modal-title fw-bold" id="decisionConfirmTitle">Apakah Anda yakin?</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Tutup"></button>
                </div>
                <div class="modal-body">
                    <p id="decisionConfirmSummary" class="mb-2">Konfirmasi keputusan pengajuan.</p>
                    <div id="priorityOverrideWarning" class="alert alert-warning small d-none" role="alert">
                        Pengajuan ini bukan prioritas teratas. Melanjutkan berarti mendahului antrean prioritas global (Komputer Ya → <code>created_at</code> paling awal → ID terkecil). Alasan wajib diisi dan akan disimpan pada catatan keputusan.
                    </div>
                    <label for="decisionReason" id="decisionReasonLabel" class="form-label fw-semibold">Keterangan keputusan (opsional)</label>
                    <textarea id="decisionReason" class="form-control" rows="3" maxlength="1000" placeholder="Tulis alasan keputusan... (opsional untuk prioritas teratas)"></textarea>
                    <div id="decisionReasonError" class="text-danger small mt-1 d-none">Untuk mendahului prioritas, alasan wajib diisi.</div>
                    <div class="form-check mt-3">
                        <input class="form-check-input" type="checkbox" value="" id="decisionSure">
                        <label class="form-check-label" for="decisionSure">Ya, saya yakin ingin melanjutkan keputusan ini.</label>
                    </div>
                    <div id="decisionSureError" class="text-danger small mt-1 d-none">Centang konfirmasi sebelum melanjutkan.</div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">Periksa lagi</button>
                    <button type="button" class="btn btn-primary" id="confirmDecisionSubmit">Ya, lanjutkan</button>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script>
    (function () {
        var activeForm = null;
        var activeIsTop = false;
        var activeAction = '';
        var modalElement = document.getElementById('decisionConfirmModal');
        if (!modalElement || typeof bootstrap === 'undefined') return;
        var modal = new bootstrap.Modal(modalElement);
        var summary = document.getElementById('decisionConfirmSummary');
        var warning = document.getElementById('priorityOverrideWarning');
        var reason = document.getElementById('decisionReason');
        var reasonLabel = document.getElementById('decisionReasonLabel');
        var reasonError = document.getElementById('decisionReasonError');
        var sure = document.getElementById('decisionSure');
        var sureError = document.getElementById('decisionSureError');
        var confirmButton = document.getElementById('confirmDecisionSubmit');

        document.querySelectorAll('.open-decision-modal').forEach(function (button) {
            button.addEventListener('click', function () {
                activeForm = button.closest('form');
                if (!activeForm) return;
                activeIsTop = activeForm.getAttribute('data-priority-top') === 'true';
                activeAction = activeForm.getAttribute('data-decision') || '';
                var person = activeForm.getAttribute('data-applicant') || 'pemohon';
                var actionLabel = activeAction === 'approve' ? 'menyetujui' : 'menolak';
                summary.textContent = 'Apakah Anda yakin ingin ' + actionLabel + ' pengajuan atas nama ' + person + '?';
                warning.classList.toggle('d-none', activeIsTop);
                reasonLabel.textContent = activeIsTop ? 'Keterangan keputusan (opsional)' : 'Alasan mendahului prioritas (wajib)';
                reason.placeholder = activeIsTop ? 'Keterangan keputusan (opsional)' : 'Jelaskan alasan mengapa pengajuan ini perlu didahulukan...';
                reason.value = '';
                sure.checked = false;
                reasonError.classList.add('d-none');
                sureError.classList.add('d-none');
                modal.show();
            });
        });

        confirmButton.addEventListener('click', function () {
            if (!activeForm) return;
            var trimmedReason = reason.value.trim();
            var valid = true;
            reasonError.classList.toggle('d-none', activeIsTop || trimmedReason.length > 0);
            sureError.classList.toggle('d-none', sure.checked);
            if (!activeIsTop && trimmedReason.length === 0) valid = false;
            if (!sure.checked) valid = false;
            if (!valid) return;

            activeForm.querySelector('input[name="confirmation"]').value = 'yes';
            activeForm.querySelector('input[name="priorityOverride"]').value = activeIsTop ? 'no' : 'yes';
            activeForm.querySelector('input[name="catatan_admin"]').value = trimmedReason;
            confirmButton.disabled = true;
            confirmButton.textContent = 'Memproses...';
            activeForm.submit();
        });
        modalElement.addEventListener('hidden.bs.modal', function () {
            confirmButton.disabled = false;
            confirmButton.textContent = 'Ya, lanjutkan';
            activeForm = null;
        });
    })();
    </script>
</body>
</html>
