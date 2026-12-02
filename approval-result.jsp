<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    String adminSession = (String) session.getAttribute("admin");
    if (adminSession == null) {
        response.sendRedirect("login-admin.jsp?status=error");
        return;
    }

    String result = request.getParameter("result");
    if (result == null) result = "error";

    String alertClass = "alert-danger";
    String iconClass = "bi-exclamation-triangle-fill";
    String title = "Tindakan belum berhasil";
    String message = "Terjadi kesalahan saat memproses pengajuan. Silakan kembali dan periksa data.";
    if ("approved".equals(result)) {
        alertClass = "alert-success";
        iconClass = "bi-check-circle-fill";
        title = "Pengajuan berhasil disetujui";
        message = "Status pengajuan telah diubah menjadi Disetujui.";
    } else if ("rejected".equals(result)) {
        alertClass = "alert-warning";
        iconClass = "bi-x-circle-fill";
        title = "Pengajuan telah ditolak";
        message = "Status pengajuan telah diubah menjadi Ditolak.";
    } else if ("approved_override".equals(result)) {
        alertClass = "alert-success";
        iconClass = "bi-check-circle-fill";
        title = "Pengajuan disetujui dengan pengecualian prioritas";
        message = "Pengajuan di luar urutan prioritas berhasil disetujui setelah konfirmasi admin. Alasan mendahului prioritas telah disimpan pada catatan keputusan.";
    } else if ("rejected_override".equals(result)) {
        alertClass = "alert-warning";
        iconClass = "bi-exclamation-circle-fill";
        title = "Pengajuan ditolak dengan pengecualian prioritas";
        message = "Pengajuan di luar urutan prioritas berhasil ditolak setelah konfirmasi admin. Alasan mendahului prioritas telah disimpan pada catatan keputusan.";
    } else if ("priority_confirmation_required".equals(result)) {
        alertClass = "alert-warning";
        iconClass = "bi-exclamation-circle-fill";
        title = "Konfirmasi dan alasan diperlukan";
        message = "Pengajuan ini bukan prioritas teratas. Gunakan konfirmasi pada dashboard dan isi alasan mendahului prioritas untuk melanjutkan.";
    } else if ("confirmation_required".equals(result)) {
        alertClass = "alert-warning";
        iconClass = "bi-exclamation-circle-fill";
        title = "Konfirmasi keputusan diperlukan";
        message = "Keputusan tidak diproses karena belum melewati konfirmasi dua langkah pada dashboard.";
    } else if ("priority_blocked".equals(result)) {
        alertClass = "alert-warning";
        iconClass = "bi-exclamation-circle-fill";
        title = "Keputusan belum dapat diproses";
        message = "Pengajuan ini belum berada pada urutan prioritas teratas. Untuk mendahului antrean, lakukan konfirmasi eksplisit dan isi alasan yang akan disimpan.";
    } else if ("booking_conflict".equals(result)) {
        alertClass = "alert-danger";
        iconClass = "bi-calendar-x-fill";
        title = "Jadwal berbenturan";
        message = "Pengajuan tidak dapat disetujui karena waktunya bertabrakan dengan peminjaman lain yang sudah disetujui. Periksa jadwal atau tolak pengajuan ini sesuai urutan prioritas.";
    } else if ("queue_busy".equals(result)) {
        alertClass = "alert-info";
        iconClass = "bi-hourglass-split";
        title = "Antrean sedang diproses";
        message = "Keputusan lain sedang diproses. Kembali ke daftar dan coba lagi.";
    } else if ("no_pending".equals(result)) {
        alertClass = "alert-info";
        iconClass = "bi-info-circle-fill";
        title = "Tidak ada pengajuan Pending";
        message = "Semua pengajuan yang menunggu keputusan sudah diproses.";
    } else if ("already_processed".equals(result)) {
        alertClass = "alert-info";
        iconClass = "bi-info-circle-fill";
        title = "Pengajuan sudah diproses";
        message = "Status pengajuan tidak diubah karena sudah tidak berstatus Pending atau data tidak ditemukan.";
    } else if ("invalid".equals(result)) {
        alertClass = "alert-warning";
        iconClass = "bi-exclamation-circle-fill";
        title = "Permintaan tidak valid";
        message = "Aksi atau ID pengajuan tidak valid. Tidak ada perubahan yang dilakukan.";
    }

    String statusFilter = request.getParameter("statusFilter");
    if (statusFilter == null || !("Pending".equals(statusFilter) || "Approved".equals(statusFilter)
            || "Rejected".equals(statusFilter) || "Selesai".equals(statusFilter))) statusFilter = "";
    String roomFilter = request.getParameter("roomFilter");
    if (roomFilter == null || !roomFilter.matches("[A-Za-z0-9_-]+")) roomFilter = "";
    String sortBy = request.getParameter("sortBy");
    if (sortBy == null || !("priority_created_asc".equals(sortBy) || "created_desc".equals(sortBy)
            || "created_asc".equals(sortBy) || "usage_asc".equals(sortBy) || "usage_desc".equals(sortBy))) sortBy = "priority_created_asc";
    String createdFrom = request.getParameter("createdFrom");
    if (createdFrom == null || !createdFrom.matches("\\d{4}-\\d{2}-\\d{2}")) createdFrom = "";
    String createdTo = request.getParameter("createdTo");
    if (createdTo == null || !createdTo.matches("\\d{4}-\\d{2}-\\d{2}")) createdTo = "";
    String usageFrom = request.getParameter("usageFrom");
    if (usageFrom == null || !usageFrom.matches("\\d{4}-\\d{2}-\\d{2}")) usageFrom = "";
    String usageTo = request.getParameter("usageTo");
    if (usageTo == null || !usageTo.matches("\\d{4}-\\d{2}-\\d{2}")) usageTo = "";
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Hasil Persetujuan - SipinjamRuang</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    <style>
        body { background: #f8fafc; color: #1e293b; }
        .result-card { max-width: 640px; width: 100%; border: 1px solid #e2e8f0; border-radius: 16px; }
    </style>
</head>
<body>
    <main class="container min-vh-100 d-flex align-items-center justify-content-center py-5">
        <section class="result-card bg-white shadow-sm p-4 p-md-5 text-center">
            <div class="mb-3 text-primary"><i class="bi bi-shield-lock-fill fs-1"></i></div>
            <h1 class="h4 fw-bold mb-2">Hasil Persetujuan Peminjaman</h1>
            <p class="text-secondary mb-4">Admin: <strong><%= adminSession %></strong></p>
            <div class="alert <%= alertClass %> text-start d-flex align-items-start gap-2" role="alert">
                <i class="bi <%= iconClass %> fs-5"></i>
                <div>
                    <div class="fw-bold"><%= title %></div>
                    <div><%= message %></div>
                </div>
            </div>
            <p class="text-secondary small mb-4">Periksa pemberitahuan ini terlebih dahulu. Tekan tombol di bawah untuk kembali ke daftar pengajuan.</p>
            <form method="get" action="dashboard-admin.jsp">
                <input type="hidden" name="statusFilter" value="<%= statusFilter %>">
                <input type="hidden" name="roomFilter" value="<%= roomFilter %>">
                <input type="hidden" name="sortBy" value="<%= sortBy %>">
                <input type="hidden" name="createdFrom" value="<%= createdFrom %>">
                <input type="hidden" name="createdTo" value="<%= createdTo %>">
                <input type="hidden" name="usageFrom" value="<%= usageFrom %>">
                <input type="hidden" name="usageTo" value="<%= usageTo %>">
                <button type="submit" class="btn btn-primary px-4"><i class="bi bi-arrow-left me-2"></i>Kembali ke Daftar Pengajuan</button>
            </form>
        </section>
    </main>
</body>
</html>
