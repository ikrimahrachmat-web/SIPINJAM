<%@page import="java.sql.*, java.util.*, java.text.SimpleDateFormat, config.Koneksi, config.StatusPeminjamanUpdater"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    response.setHeader("Pragma", "no-cache");
    response.setDateHeader("Expires", 0);
    // Homepage juga menyinkronkan status booking yang waktunya sudah berakhir.
    try (Connection statusConn = Koneksi.getConnection()) {
        if (statusConn != null) StatusPeminjamanUpdater.tandaiYangSudahBerakhir(statusConn);
    } catch (Exception ex) {
        application.log("Gagal memperbarui status booking yang berakhir pada homepage.", ex);
    }
    String tglFilter = request.getParameter("tgl_filter");
    java.time.LocalDate today = java.time.LocalDate.now(java.time.ZoneId.of("Asia/Jakarta"));
    java.time.LocalDate selectedDate = today;
    try {
        if (tglFilter != null && tglFilter.matches("\\d{4}-\\d{2}-\\d{2}")) {
            selectedDate = java.time.LocalDate.parse(tglFilter);
        }
    } catch (java.time.DateTimeException ignored) { selectedDate = today; }
    tglFilter = selectedDate.toString();
    SimpleDateFormat sdfHari = new SimpleDateFormat("EEEE", new java.util.Locale("id", "ID"));
    String namaHariFilter = sdfHari.format(java.sql.Date.valueOf(selectedDate));

    // Filter jadwal tetap: default mengikuti hari ini di zona waktu Jakarta.
    String[] daftarHariMingguan = {"Senin", "Selasa", "Rabu", "Kamis", "Jumat"};
    String[] namaHariIndonesia = {"Senin", "Selasa", "Rabu", "Kamis", "Jumat", "Sabtu", "Minggu"};
    String hariIni = namaHariIndonesia[today.getDayOfWeek().getValue() - 1];
    String hariJadwalParam = request.getParameter("hari_jadwal");
    String hariJadwalFilter = hariIni;
    boolean semuaHariJadwal = "Semua Hari".equals(hariJadwalParam);
    if (semuaHariJadwal) {
        hariJadwalFilter = "Semua Hari";
    } else if (hariJadwalParam != null) {
        for (String hariValid : daftarHariMingguan) {
            if (hariValid.equals(hariJadwalParam)) {
                hariJadwalFilter = hariValid;
                break;
            }
        }
    }
    // Pada akhir pekan tidak ada pilihan hari kuliah tetap; tampilkan seluruh minggu.
    if (!semuaHariJadwal && !java.util.Arrays.asList(daftarHariMingguan).contains(hariJadwalFilter)) {
        semuaHariJadwal = true;
        hariJadwalFilter = "Semua Hari";
    }
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SipinjamRuang PSDKU Kebumen</title>
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    
    <!-- Google Font: Inter -->
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">

    <style>
        body {
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, sans-serif;
            background-color: #f8fafc;
            color: #1e293b;
            -webkit-font-smoothing: antialiased;
        }

        .app-navbar {
            background-color: #ffffff;
            border-bottom: 1px solid #e2e8f0;
        }
        
        .brand-logo {
            font-weight: 700;
            color: #0f172a;
            font-size: 1.15rem;
            letter-spacing: -0.02em;
        }

        .tab-switcher {
            background-color: #e2e8f0;
            padding: 4px;
            border-radius: 10px;
        }
        .tab-switcher-btn {
            border: none;
            background: transparent;
            padding: 10px 16px;
            font-size: 0.88rem;
            font-weight: 600;
            color: #64748b;
            border-radius: 8px;
            transition: all 0.2s ease;
            width: 100%;
        }
        .tab-switcher-btn.active {
            background-color: #ffffff;
            color: #0f172a;
            box-shadow: 0 1px 3px rgba(0, 0, 0, 0.08);
        }

        .day-section {
            background: #ffffff;
            border: 1px solid #e2e8f0;
            border-radius: 12px;
            overflow: hidden;
            margin-bottom: 24px;
        }
        
        .day-title {
            padding: 14px 20px;
            font-size: 0.85rem;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.05em;
            color: #475569;
            background-color: #f8fafc;
            border-bottom: 1px solid #e2e8f0;
        }

        .schedule-table th {
            font-size: 0.75rem;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.05em;
            color: #64748b;
            background-color: #ffffff;
            border-bottom: 1px solid #e2e8f0;
            padding: 12px;
        }

        .class-card {
            background: #ffffff;
            border: 1px solid #e2e8f0;
            border-radius: 8px;
            padding: 10px 12px;
            margin-bottom: 8px;
            text-align: left;
        }

        .class-time {
            font-size: 0.78rem;
            font-weight: 600;
            color: #0284c7;
            display: inline-block;
            margin-bottom: 2px;
        }

        .class-name {
            font-size: 0.85rem;
            font-weight: 500;
            color: #1e293b;
            line-height: 1.35;
        }

        .room-lab { border-left: 3px solid #0284c7; }
        .room-17  { border-left: 3px solid #f59e0b; }
        .room-19  { border-left: 3px solid #6366f1; }

        .btn-login-mhs {
            color: #0f172a;
            border: 1px solid #cbd5e1;
            font-weight: 600;
            font-size: 0.85rem;
        }
        .btn-login-mhs:hover { background-color: #f1f5f9; }

        .btn-login-adm {
            background-color: #0f172a;
            color: #ffffff;
            font-weight: 600;
            font-size: 0.85rem;
        }
        .btn-login-adm:hover { background-color: #1e293b; color: #ffffff; }
    </style>
</head>
<body>

    <header class="app-navbar py-3 sticky-top">
        <div class="container d-flex align-items-center justify-content-between">
            <a class="brand-logo text-decoration-none d-flex align-items-center gap-2" href="index.jsp">
                <i class="bi bi-grid-3x3-gap-fill text-primary"></i>
                <span>SipinjamRuang</span>
                <span class="badge bg-light text-secondary border fw-normal" style="font-size: 0.7rem;">PSDKU</span>
            </a>
            <div class="d-flex gap-2">
                <a href="login-mahasiswa.jsp" class="btn btn-login-mhs px-3">Login Mahasiswa</a>
                <a href="login-admin.jsp" class="btn btn-login-adm px-3">Login Admin</a>
            </div>
        </div>
    </header>

    <main class="container my-5" style="max-width: 1080px;">
        <div class="mb-4">
            <h1 class="h4 fw-bold text-slate-900 mb-1" style="letter-spacing: -0.02em;">Jadwal Penggunaan Ruangan Kampus</h1>
            <p class="text-muted small mb-0">Cek ketersediaan ruangan perkuliahan dan peminjaman real-time secara presisi.</p>
        </div>

        <!-- Tab Switcher -->
        <div class="tab-switcher row g-1 mb-4 mx-0">
            <div class="col-6">
                <button type="button" class="tab-switcher-btn active" id="btn-spreadsheet" onclick="switchTab('spreadsheet')">
                    Jadwal Perkuliahan Tetap (Mingguan)
                </button>
            </div>
            <div class="col-6">
                <button type="button" class="tab-switcher-btn" id="btn-realtime" onclick="switchTab('realtime')">
                    Status Ruangan Real-Time (Per Hari)
                </button>
            </div>
        </div>

        <!-- TAB 1: FIXED CLASS SCHEDULE -->
        <div id="content-spreadsheet">
            <div class="card border-0 shadow-sm p-3 mb-4 bg-white rounded-3">
                <form action="index.jsp" method="GET" class="row g-3 align-items-end">
                    <div class="col-md-6">
                        <label for="hari_jadwal" class="form-label small fw-semibold text-secondary mb-1">Filter Jadwal Perkuliahan Tetap</label>
                        <select id="hari_jadwal" name="hari_jadwal" class="form-select">
                            <option value="Semua Hari" <%= semuaHariJadwal ? "selected" : "" %>>Semua Hari</option>
                            <% for (String opsiHari : daftarHariMingguan) { %>
                                <option value="<%= opsiHari %>" <%= (!semuaHariJadwal && opsiHari.equals(hariJadwalFilter)) ? "selected" : "" %>><%= opsiHari %></option>
                            <% } %>
                        </select>
                    </div>
                    <div class="col-md-6 d-flex align-items-end gap-2">
                        <button type="submit" class="btn btn-primary btn-sm fw-semibold">Terapkan</button>
                        <a href="index.jsp" class="btn btn-outline-secondary btn-sm fw-semibold">Hari Ini</a>
                        <span class="text-muted small ms-auto">Menampilkan: <strong><%= hariJadwalFilter %></strong></span>
                    </div>
                </form>
            </div>
            <%
                Connection connMatrix = null;
                try {
                    connMatrix = Koneksi.getConnection();
                    if (connMatrix != null) {
                        String sqlMatrix = "SELECT j.hari, j.jam_mulai, j.jam_selesai, j.id_ruangan, j.mata_kuliah " +
                                           "FROM JADWAL_KULIAH j " +
                                           (semuaHariJadwal ? "" : "WHERE j.hari = ? ") +
                                           "ORDER BY FIELD(j.hari, 'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat'), j.jam_mulai ASC, j.id_ruangan ASC";

                        List<String> hariDitampilkan = new ArrayList<String>();
                        if (semuaHariJadwal) {
                            hariDitampilkan.addAll(Arrays.asList(daftarHariMingguan));
                        } else {
                            hariDitampilkan.add(hariJadwalFilter);
                        }
                        String[] daftarRuang = {"LAB-KOMP", "RUANG-17", "RUANG-19"};
                        Map<String, Map<String, List<String>>> fullData = new LinkedHashMap<String, Map<String, List<String>>>();
                        for (String h : hariDitampilkan) {
                            fullData.put(h, new LinkedHashMap<String, List<String>>());
                            for (String r : daftarRuang) {
                                fullData.get(h).put(r, new ArrayList<String>());
                            }
                        }

                        try (PreparedStatement psMatrix = connMatrix.prepareStatement(sqlMatrix)) {
                            if (!semuaHariJadwal) {
                                psMatrix.setString(1, hariJadwalFilter);
                            }
                            try (ResultSet rsMatrix = psMatrix.executeQuery()) {
                                while (rsMatrix.next()) {
                                    String hariDb = rsMatrix.getString("hari");
                                    String hari = null;
                                    if (hariDb != null) {
                                        for (String h : hariDitampilkan) {
                                            if (h.equalsIgnoreCase(hariDb.trim())) {
                                                hari = h;
                                                break;
                                            }
                                        }
                                    }
                                    String idRuang = rsMatrix.getString("id_ruangan");
                                    if (hari == null || !fullData.get(hari).containsKey(idRuang)) {
                                        continue;
                                    }
                                    String jamMulai = rsMatrix.getTime("jam_mulai").toString().substring(0, 5).replace(":", ".");
                                    String jamSelesai = rsMatrix.getTime("jam_selesai").toString().substring(0, 5).replace(":", ".");
                                    String matkul = rsMatrix.getString("mata_kuliah");
                                    String itemMatkul = "<div class='class-time'>" + jamMulai + " - " + jamSelesai + " WIB</div><div class='class-name'>" + matkul + "</div>";
                                    fullData.get(hari).get(idRuang).add(itemMatkul);
                                }
                            }
                        }

                        for (String hari : hariDitampilkan) {
                            Map<String, List<String>> ruangMap = fullData.get(hari);
            %>
                            <div class="day-section shadow-sm">
                                <div class="day-title d-flex justify-content-between align-items-center">
                                    <span><%= hari %></span>
                                    <% if("Jumat".equals(hari)) { %>
                                        <span class="text-lowercase fw-normal text-muted" style="font-size: 0.75rem;">(Sesi Jumat)</span>
                                    <% } %>
                                </div>
                                <div class="table-responsive">
                                    <table class="table schedule-table align-top mb-0 text-center">
                                        <thead>
                                            <tr>
                                                <th style="width: 33.3%;">Lab Komputer</th>
                                                <th style="width: 33.3%;">Ruang 17</th>
                                                <th style="width: 33.3%;">Ruang 19</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <tr>
                                                <td class="p-3">
                                                    <%
                                                        List<String> listLab = ruangMap.get("LAB-KOMP");
                                                        if (!listLab.isEmpty()) {
                                                            for (String item : listLab) {
                                                    %>
                                                                <div class="class-card room-lab"><%= item %></div>
                                                    <%
                                                            }
                                                        } else {
                                                    %>
                                                            <span class="text-muted small d-block py-2" style="font-size: 0.8rem;">- Kosong -</span>
                                                    <% } %>
                                                </td>
                                                <td class="p-3">
                                                    <%
                                                        List<String> listR17 = ruangMap.get("RUANG-17");
                                                        if (!listR17.isEmpty()) {
                                                            for (String item : listR17) {
                                                    %>
                                                                <div class="class-card room-17"><%= item %></div>
                                                    <%
                                                            }
                                                        } else {
                                                    %>
                                                            <span class="text-muted small d-block py-2" style="font-size: 0.8rem;">- Kosong -</span>
                                                    <% } %>
                                                </td>
                                                <td class="p-3">
                                                    <%
                                                        List<String> listR19 = ruangMap.get("RUANG-19");
                                                        if (!listR19.isEmpty()) {
                                                            for (String item : listR19) {
                                                    %>
                                                                <div class="class-card room-19"><%= item %></div>
                                                    <%
                                                            }
                                                        } else {
                                                    %>
                                                            <span class="text-muted small d-block py-2" style="font-size: 0.8rem;">- Kosong -</span>
                                                    <% } %>
                                                </td>
                                            </tr>
                                        </tbody>
                                    </table>
                                </div>
                            </div>
            <%
                        }
                    }
                } catch(Exception e) {
                    out.print("<div class='alert alert-danger'>Error Load Schedule: " + e.getMessage() + "</div>");
                } finally {
                    if(connMatrix != null) try { connMatrix.close(); } catch(Exception e){}
                }
            %>
        </div>

        <!-- TAB 2: REAL-TIME MODE -->
        <div id="content-realtime" style="display: none;">
            
            <div class="card border-0 shadow-sm p-3 mb-4 bg-white rounded-3">
                <form action="index.jsp" method="GET" class="row g-3 align-items-center">
                    <div class="col-md-5">
                        <label class="form-label small fw-semibold text-secondary mb-1">Pilih Tanggal Pemantauan Ruangan</label>
                        <input type="date" name="tgl_filter" class="form-control" value="<%= tglFilter %>" onchange="this.form.submit()">
                    </div>
                    <div class="col-md-7 d-flex align-items-end gap-2">
                        <a href="index.jsp?tgl_filter=<%= today.toString() %>" class="btn btn-outline-primary btn-sm fw-semibold">
                            Hari Ini (<%= today.toString() %>)
                        </a>
                        <span class="text-muted small">Melihat agenda hari: <strong><%= namaHariFilter %></strong></span>
                    </div>
                </form>
            </div>

            <div class="day-section shadow-sm">
                <div class="day-title d-flex justify-content-between align-items-center">
                    <span>Aktivitas Ruangan Tanggal <%= tglFilter %> (<%= namaHariFilter %>)</span>
                    <span class="badge bg-primary fw-normal">Live Agenda</span>
                </div>
                <div class="table-responsive">
                    <table class="table schedule-table align-top mb-0 text-center">
                        <thead>
                            <tr>
                                <th style="width: 33.3%;">Lab Komputer</th>
                                <th style="width: 33.3%;">Ruang 17</th>
                                <th style="width: 33.3%;">Ruang 19</th>
                            </tr>
                        </thead>
                        <tbody>
                            <tr>
                                <%
                                    Connection connRt = null;
                                    try {
                                        connRt = Koneksi.getConnection();
                                        if (connRt != null) {
                                            String[] daftarRuangRt = {"LAB-KOMP", "RUANG-17", "RUANG-19"};
                                            
                                            for (String idRuang : daftarRuangRt) {
                                                String borderClass = "LAB-KOMP".equals(idRuang) ? "room-lab" : ("RUANG-17".equals(idRuang) ? "room-17" : "room-19");
                                %>
                                                <td class="p-3">
                                                    <%
                                                        boolean adaAgenda = false;

                                                        // Tampilkan SEMUA jadwal kuliah tetap untuk hari tersebut.
                                                        // Peminjaman mahasiswa ditampilkan terpisah di bawah, termasuk jika slot waktunya beririsan.
                                                        String sqlKuliah = "SELECT j.* FROM JADWAL_KULIAH j " +
                                                                           "WHERE j.id_ruangan = ? AND LOWER(j.hari) = LOWER(?) " +
                                                                           "ORDER BY j.jam_mulai ASC";
                                                        
                                                        try (PreparedStatement psKuliah = connRt.prepareStatement(sqlKuliah)) {
                                                            psKuliah.setString(1, idRuang);
                                                            psKuliah.setString(2, namaHariFilter);
                                                            ResultSet rsK = psKuliah.executeQuery();
                                                            
                                                            while(rsK.next()) {
                                                                adaAgenda = true;
                                                                String jMulai = rsK.getTime("jam_mulai").toString().substring(0, 5).replace(":", ".");
                                                                String jSelesai = rsK.getTime("jam_selesai").toString().substring(0, 5).replace(":", ".");
                                                    %>
                                                                <div class="class-card <%= borderClass %> mb-2">
                                                                    <div class="d-flex justify-content-between align-items-center">
                                                                        <span class="class-time"><%= jMulai %> - <%= jSelesai %> WIB</span>
                                                                        <span class="badge bg-secondary" style="font-size:0.65rem;">Kuliah Tetap</span>
                                                                    </div>
                                                                    <div class="class-name fw-semibold mt-1"><%= rsK.getString("mata_kuliah") %></div>
                                                                </div>
                                                    <%
                                                            }
                                                        }

                                                        // 2. TAMPILKAN PEMINJAMAN MAHASISWA YANG APPROVED/PENDING DI TANGGAL TERSEBUT
                                                        String sqlPinjam = "SELECT p.*, m.nama FROM PEMINJAMAN_RUANGAN p " +
                                                                           "JOIN MAHASISWA m ON p.id_mahasiswa = m.id_mahasiswa " +
                                                                           "WHERE p.id_ruangan = ? AND p.tanggal = ? ORDER BY p.jam_mulai ASC";
                                                        try (PreparedStatement psPinjam = connRt.prepareStatement(sqlPinjam)) {
                                                            psPinjam.setString(1, idRuang);
                                                            psPinjam.setString(2, tglFilter);
                                                            ResultSet rsP = psPinjam.executeQuery();
                                                            while(rsP.next()) {
                                                                adaAgenda = true;
                                                                String st = rsP.getString("status");
                                                                String statusLabel = "Approved".equals(st) ? "Disetujui" : ("Rejected".equals(st) ? "Ditolak" : ("Selesai".equals(st) ? "Selesai" : "Pending"));
                                                                String badgeSt = "Approved".equals(st) ? "bg-success" : ("Rejected".equals(st) ? "bg-danger" : ("Selesai".equals(st) ? "bg-secondary" : "bg-warning text-dark"));
                                                                String jMulai = rsP.getTime("jam_mulai").toString().substring(0, 5).replace(":", ".");
                                                                String jSelesai = rsP.getTime("jam_selesai").toString().substring(0, 5).replace(":", ".");
                                                    %>
                                                                <div class="class-card <%= borderClass %> mb-2 bg-light-subtle">
                                                                    <div class="d-flex justify-content-between align-items-center">
                                                                        <span class="class-time text-dark"><%= jMulai %> - <%= jSelesai %> WIB</span>
                                                                        <span class="badge <%= badgeSt %>" style="font-size:0.65rem;"><%= statusLabel %></span>
                                                                    </div>
                                                                    <div class="class-name mt-1">
                                                                        <strong><%= rsP.getString("keperluan") %></strong><br>
                                                                        <small class="text-muted">Oleh: <%= rsP.getString("nama") %></small>
                                                                    </div>
                                                                </div>
                                                    <%
                                                            }
                                                        }

                                                        if (!adaAgenda) {
                                                    %>
                                                            <span class="text-muted small d-block py-3">- Ruangan Kosong Seharian -</span>
                                                    <%
                                                        }
                                                    %>
                                                </td>
                                <%
                                            }
                                        }
                                    } catch(Exception e) {
                                        out.print("<td colspan='3' class='text-danger p-3'>Error: " + e.getMessage() + "</td>");
                                    } finally {
                                        if(connRt != null) try { connRt.close(); } catch(Exception e){}
                                    }
                                %>
                            </tr>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

    </main>

    <script>
        function switchTab(tab) {
            var realtimeContent = document.getElementById('content-realtime');
            var spreadsheetContent = document.getElementById('content-spreadsheet');
            var btnRealtime = document.getElementById('btn-realtime');
            var btnSpreadsheet = document.getElementById('btn-spreadsheet');

            if (tab === 'spreadsheet') {
                spreadsheetContent.style.display = 'block';
                realtimeContent.style.display = 'none';
                btnSpreadsheet.classList.add('active');
                btnRealtime.classList.remove('active');
            } else {
                spreadsheetContent.style.display = 'none';
                realtimeContent.style.display = 'block';
                btnRealtime.classList.add('active');
                btnSpreadsheet.classList.remove('active');
            }
        }

        window.onload = function() {
            const urlParams = new URLSearchParams(window.location.search);
            if (urlParams.get('tgl_filter')) {
                switchTab('realtime');
            } else {
                switchTab('spreadsheet');
            }
        };
    </script>
</body>
</html>