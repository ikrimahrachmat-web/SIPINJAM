<%@page import="java.sql.*, java.util.*, config.Koneksi, config.StatusPeminjamanUpdater"%>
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
    java.time.ZoneId zonaWib = java.time.ZoneId.of("Asia/Jakarta");
    java.time.LocalDateTime sekarangWib = java.time.LocalDateTime.now(zonaWib).withNano(0);
    java.time.LocalDate today = sekarangWib.toLocalDate();
    java.time.LocalTime waktuSekarangWib = sekarangWib.toLocalTime();
    String sesiDefault = waktuSekarangWib.isBefore(java.time.LocalTime.NOON) ? "AM" : "PM";

    // Filter Jadwal Real-Time: tanggal dan sesi memiliki parameter terpisah.
    String tglFilter = request.getParameter("tgl_filter");
    java.time.LocalDate selectedDate = today;
    try {
        if (tglFilter != null && tglFilter.matches("\\d{4}-\\d{2}-\\d{2}")) {
            selectedDate = java.time.LocalDate.parse(tglFilter);
        }
    } catch (java.time.DateTimeException ignored) { selectedDate = today; }
    tglFilter = selectedDate.toString();
    String sesiRealtime = request.getParameter("sesi_realtime");
    if (!"AM".equals(sesiRealtime) && !"PM".equals(sesiRealtime) && !"ALL".equals(sesiRealtime)) {
        sesiRealtime = sesiDefault;
    }
    java.time.format.DateTimeFormatter formatterHari = java.time.format.DateTimeFormatter.ofPattern("EEEE", new java.util.Locale("id", "ID"));
    String namaHariFilter = selectedDate.format(formatterHari);

    // Jadwal Tetap tidak lagi menggunakan filter tanggal.
    // Tampilan default mengikuti hari ini (WIB); pengguna tetap dapat memilih hari manual atau Semua Hari.
    String[] daftarHariMingguan = {"Senin", "Selasa", "Rabu", "Kamis", "Jumat"};
    String[] namaHariIndonesia = {"Senin", "Selasa", "Rabu", "Kamis", "Jumat", "Sabtu", "Minggu"};
    String sesiJadwal = request.getParameter("sesi_jadwal");
    if (!"AM".equals(sesiJadwal) && !"PM".equals(sesiJadwal) && !"ALL".equals(sesiJadwal)) {
        sesiJadwal = sesiDefault;
    }
    String hariJadwalParam = request.getParameter("hari_jadwal");
    String hariJadwalFilter = namaHariIndonesia[today.getDayOfWeek().getValue() - 1];
    boolean semuaHariJadwal = "Semua Hari".equals(hariJadwalParam);
    boolean hariDipilihManual = false;
    if (semuaHariJadwal) {
        hariJadwalFilter = "Semua Hari";
    } else if (hariJadwalParam != null && !hariJadwalParam.trim().isEmpty()) {
        for (String hariValid : daftarHariMingguan) {
            if (hariValid.equals(hariJadwalParam)) {
                hariJadwalFilter = hariValid;
                hariDipilihManual = true;
                break;
            }
        }
    }
    // Normalisasi nilai filter hari agar nilai request yang tidak valid tidak masuk ke HTML/URL.
    String hariJadwalPilihan = semuaHariJadwal ? "Semua Hari" : (hariDipilihManual ? hariJadwalFilter : "");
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
                    <input type="hidden" name="active_tab" value="spreadsheet">
                    <!-- Parameter real-time dipertahankan agar filter antarbagiannya independen. -->
                    <input type="hidden" name="tgl_filter" value="<%= tglFilter %>">
                    <input type="hidden" name="sesi_realtime" value="<%= sesiRealtime %>">
                    <div class="col-12 col-md-5">
                        <label for="hari_jadwal" class="form-label small fw-semibold text-secondary mb-1">Pilihan Hari</label>
                        <select id="hari_jadwal" name="hari_jadwal" class="form-select">
                            <option value="" <%= (!semuaHariJadwal && !hariDipilihManual) ? "selected" : "" %>>Ikuti hari ini</option>
                            <option value="Semua Hari" <%= semuaHariJadwal ? "selected" : "" %>>Semua Hari</option>
                            <% for (String opsiHari : daftarHariMingguan) { %>
                                <option value="<%= opsiHari %>" <%= (hariDipilihManual && opsiHari.equals(hariJadwalFilter)) ? "selected" : "" %>><%= opsiHari %> (manual)</option>
                            <% } %>
                        </select>
                    </div>
                    <div class="col-12 col-md-4">
                        <label for="sesi_jadwal" class="form-label small fw-semibold text-secondary mb-1">Filter Sesi</label>
                        <select id="sesi_jadwal" name="sesi_jadwal" class="form-select">
                            <option value="AM" <%= "AM".equals(sesiJadwal) ? "selected" : "" %>>AM (00.00–11.59)</option>
                            <option value="PM" <%= "PM".equals(sesiJadwal) ? "selected" : "" %>>PM (12.00–23.59)</option>
                            <option value="ALL" <%= "ALL".equals(sesiJadwal) ? "selected" : "" %>>Semua Sesi</option>
                        </select>
                    </div>
                    <div class="col-12 col-md-3 d-flex align-items-end gap-2">
                        <button type="submit" class="btn btn-primary btn-sm fw-semibold">Terapkan</button>
                        <a href="index.jsp?active_tab=spreadsheet&tgl_filter=<%= tglFilter %>&sesi_realtime=<%= sesiRealtime %>" class="btn btn-outline-secondary btn-sm fw-semibold">Hari Ini</a>
                    </div>
                    <div class="col-12 text-muted small">Menampilkan: <strong><%= semuaHariJadwal ? "Semua Hari" : hariJadwalFilter %></strong><%= hariDipilihManual ? " (pilihan hari manual)" : (semuaHariJadwal ? "" : " (hari ini)") %> · Sesi: <strong><%= "ALL".equals(sesiJadwal) ? "Semua Sesi" : sesiJadwal %></strong></div>
                </form>
            </div>
            <div id="fixed-schedule-container" aria-live="polite"
                 data-endpoint="<%= request.getContextPath() %>/JadwalMingguanServlet"
                 data-day="<%= hariJadwalPilihan %>" data-session="<%= sesiJadwal %>">
                <div class="d-flex align-items-center gap-2 text-muted py-4 justify-content-center">
                    <span class="spinner-border spinner-border-sm" role="status" aria-hidden="true"></span>
                    <span>Memuat jadwal perkuliahan...</span>
                </div>
            </div>
        </div>

        <!-- TAB 2: REAL-TIME MODE -->
        <div id="content-realtime" style="display: none;">
            
            <div class="card border-0 shadow-sm p-3 mb-4 bg-white rounded-3">
                <form id="realtime-filter-form" action="index.jsp" method="GET" class="row g-3 align-items-end">
                    <input type="hidden" name="active_tab" value="realtime">
                    <!-- Pilihan hari dan sesi Jadwal Tetap dipertahankan secara independen. -->
                    <input type="hidden" name="hari_jadwal" value="<%= hariJadwalPilihan %>">
                    <input type="hidden" name="sesi_jadwal" value="<%= sesiJadwal %>">
                    <div class="col-12 col-md-5">
                        <label class="form-label small fw-semibold text-secondary mb-1" for="tgl_filter">Tanggal Pemantauan Ruangan</label>
                        <input type="date" id="tgl_filter" name="tgl_filter" class="form-control" value="<%= tglFilter %>">
                    </div>
                    <div class="col-12 col-md-4">
                        <label class="form-label small fw-semibold text-secondary mb-1" for="sesi_realtime">Filter Sesi</label>
                        <select id="sesi_realtime" name="sesi_realtime" class="form-select">
                            <option value="AM" <%= "AM".equals(sesiRealtime) ? "selected" : "" %>>AM (00.00–11.59)</option>
                            <option value="PM" <%= "PM".equals(sesiRealtime) ? "selected" : "" %>>PM (12.00–23.59)</option>
                            <option value="ALL" <%= "ALL".equals(sesiRealtime) ? "selected" : "" %>>Semua Sesi</option>
                        </select>
                    </div>
                    <div class="col-12 col-md-3 d-flex align-items-end gap-2">
                        <button type="submit" class="btn btn-primary btn-sm fw-semibold">Terapkan</button>
                        <a href="index.jsp?active_tab=realtime&hari_jadwal=<%= hariJadwalPilihan %>&sesi_jadwal=<%= sesiJadwal %>" class="btn btn-outline-primary btn-sm fw-semibold">Hari Ini</a>
                    </div>
                    <div class="col-12 text-muted small">Melihat agenda hari: <strong><%= namaHariFilter %></strong> · Sesi: <strong><%= "ALL".equals(sesiRealtime) ? "Semua Sesi" : sesiRealtime %></strong></div>
                </form>
            </div>

            <div class="day-section shadow-sm">
                <div class="day-title d-flex justify-content-between align-items-center">
                    <span>Aktivitas Ruangan Tanggal <%= tglFilter %> (<%= namaHariFilter %>) · <%= "ALL".equals(sesiRealtime) ? "Semua Sesi" : "Sesi " + sesiRealtime %></span>
                    <span class="badge bg-primary fw-normal">Live Agenda</span>
                </div>
                <div id="realtime-agenda-container" aria-live="polite" data-endpoint="<%= request.getContextPath() %>/RealtimeAgendaServlet">
                    <div class="d-flex align-items-center gap-2 text-muted py-4 justify-content-center">
                        <div class="spinner-border spinner-border-sm" role="status" aria-hidden="true"></div>
                        <span>Memuat status ruangan...</span>
                    </div>
                </div>
            </div>
        </div>

    </main>

    <script>
        let realtimeRequestInFlight = false;
        let fixedScheduleRequestInFlight = false;
        let fixedScheduleLoaded = false;

        function showLoading(container, message) {
            container.innerHTML = "<div class='d-flex align-items-center gap-2 text-muted py-4 justify-content-center'>"
                + "<span class='spinner-border spinner-border-sm' role='status' aria-hidden='true'></span>"
                + "<span>" + message + "</span></div>";
        }

        function loadFixedSchedule(force) {
            const container = document.getElementById('fixed-schedule-container');
            if (!container || fixedScheduleRequestInFlight || (fixedScheduleLoaded && !force)) return;
            const params = new URLSearchParams();
            params.set('hari_jadwal', container.getAttribute('data-day') || '');
            params.set('sesi_jadwal', container.getAttribute('data-session') || 'ALL');
            fixedScheduleRequestInFlight = true;
            showLoading(container, 'Memuat jadwal perkuliahan...');
            fetch(container.getAttribute('data-endpoint') + '?' + params.toString(), {
                method: 'GET', headers: { 'X-Requested-With': 'XMLHttpRequest' }, cache: 'no-store'
            })
            .then(function (response) {
                if (!response.ok) throw new Error('HTTP ' + response.status);
                return response.text();
            })
            .then(function (html) {
                container.innerHTML = html;
                fixedScheduleLoaded = true;
            })
            .catch(function (error) {
                container.innerHTML = "<div class='alert alert-danger mb-0'>Jadwal perkuliahan gagal dimuat. Silakan coba kembali.</div>";
                console.error('Gagal memuat jadwal mingguan:', error);
            })
            .finally(function () { fixedScheduleRequestInFlight = false; });
        }

        function appendPageResponse(button, html, chunkSelector, nextButtonSelector) {
            const holder = document.createElement('div');
            holder.innerHTML = html;
            const chunk = holder.querySelector(chunkSelector);
            const nextButton = holder.querySelector(nextButtonSelector);
            if (chunk) button.insertAdjacentHTML('beforebegin', chunk.innerHTML);
            if (nextButton) button.replaceWith(nextButton);
            else button.remove();
        }

        document.addEventListener('click', function (event) {
            const button = event.target.closest('.js-fixed-more');
            if (!button || button.disabled) return;
            const container = document.getElementById('fixed-schedule-container');
            if (!container) return;
            button.disabled = true;
            button.textContent = 'Memuat...';
            const params = new URLSearchParams({
                mode: 'more', day: button.dataset.day, room: button.dataset.room,
                sesi_jadwal: button.dataset.session, afterTime: button.dataset.afterTime,
                afterId: button.dataset.afterId, autoHide: button.dataset.autoHide
            });
            fetch(container.getAttribute('data-endpoint') + '?' + params.toString(), {
                headers: { 'X-Requested-With': 'XMLHttpRequest' }, cache: 'no-store'
            })
            .then(function (response) {
                if (!response.ok) throw new Error('HTTP ' + response.status);
                return response.text();
            })
            .then(function (html) { appendPageResponse(button, html, '.fixed-page-chunk', '.js-fixed-more'); })
            .catch(function (error) {
                button.disabled = false;
                button.textContent = 'Gagal memuat. Coba lagi';
                console.error('Gagal memuat halaman jadwal berikutnya:', error);
            });
        });

        function loadRealtimeAgenda() {
            const container = document.getElementById('realtime-agenda-container');
            if (!container || realtimeRequestInFlight) return;
            const dateInput = document.getElementById('tgl_filter');
            const sessionInput = document.getElementById('sesi_realtime');
            const params = new URLSearchParams();
            if (dateInput && dateInput.value) params.set('tgl_filter', dateInput.value);
            params.set('sesi_realtime', sessionInput ? sessionInput.value : 'ALL');
            realtimeRequestInFlight = true;
            showLoading(container, 'Memuat status ruangan...');
            fetch(container.getAttribute('data-endpoint') + '?' + params.toString(), {
                method: 'GET', headers: { 'X-Requested-With': 'XMLHttpRequest' }, cache: 'no-store'
            })
            .then(function (response) {
                if (!response.ok) throw new Error('HTTP ' + response.status);
                return response.text();
            })
            .then(function (html) { container.innerHTML = html; })
            .catch(function (error) {
                container.innerHTML = "<div class='alert alert-danger mb-0'>Status ruangan gagal dimuat. Periksa koneksi lalu buka tab ini kembali.</div>";
                console.error('Gagal memuat agenda real-time:', error);
            })
            .finally(function () { realtimeRequestInFlight = false; });
        }

        document.addEventListener('click', function (event) {
            const button = event.target.closest('.js-realtime-more');
            if (!button || button.disabled) return;
            const container = document.getElementById('realtime-agenda-container');
            if (!container) return;
            button.disabled = true;
            button.textContent = 'Memuat...';
            const params = new URLSearchParams({
                mode: 'more', type: button.dataset.type, room: button.dataset.room,
                tgl_filter: button.dataset.date, sesi_realtime: button.dataset.session,
                afterTime: button.dataset.afterTime, afterId: button.dataset.afterId
            });
            fetch(container.getAttribute('data-endpoint') + '?' + params.toString(), {
                headers: { 'X-Requested-With': 'XMLHttpRequest' }, cache: 'no-store'
            })
            .then(function (response) {
                if (!response.ok) throw new Error('HTTP ' + response.status);
                return response.text();
            })
            .then(function (html) { appendPageResponse(button, html, '.realtime-page-chunk', '.js-realtime-more'); })
            .catch(function (error) {
                button.disabled = false;
                button.textContent = 'Gagal memuat. Coba lagi';
                console.error('Gagal memuat halaman real-time berikutnya:', error);
            });
        });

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
                loadFixedSchedule(false);
            } else {
                spreadsheetContent.style.display = 'none';
                realtimeContent.style.display = 'block';
                btnRealtime.classList.add('active');
                btnSpreadsheet.classList.remove('active');
                loadRealtimeAgenda();
            }
        }

        window.onload = function () {
            const urlParams = new URLSearchParams(window.location.search);
            const activeTab = urlParams.get('active_tab');
            if (activeTab === 'realtime' || (!activeTab && (urlParams.has('tgl_filter') || urlParams.has('sesi_realtime')))) {
                switchTab('realtime');
            } else {
                switchTab('spreadsheet');
            }
        };
    </script>
</body>
</html>