package servlet;

import config.Koneksi;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Time;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.time.DateTimeException;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/**
 * Endpoint agenda real-time dengan keyset pagination per ruang dan jenis agenda.
 * Request awal mengirim maksimal 50 jadwal tetap dan 50 peminjaman per ruangan;
 * halaman selanjutnya hanya mengambil satu ruangan/jenis agenda yang diminta.
 */
@WebServlet(name = "RealtimeAgendaServlet", urlPatterns = {"/RealtimeAgendaServlet"})
public class RealtimeAgendaServlet extends HttpServlet {
    private static final int PAGE_SIZE = 50;
    private static final ZoneId ZONA_WIB = ZoneId.of("Asia/Jakarta");
    private static final String[] RUANGAN = {"LAB-KOMP", "RUANG-17", "RUANG-19"};
    private static final DateTimeFormatter FORMAT_HARI =
            DateTimeFormatter.ofPattern("EEEE", new Locale("id", "ID"));

    private static final class AgendaPage {
        private final List<String> cards = new ArrayList<String>();
        private boolean hasMore;
        private String afterTime;
        private int afterId;
    }

    private static final class AgendaRuangan {
        private AgendaPage kuliah = new AgendaPage();
        private AgendaPage peminjaman = new AgendaPage();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");
        response.setHeader("Cache-Control", "no-store, no-cache, must-revalidate");
        response.setHeader("Pragma", "no-cache");

        LocalDateTime sekarang = LocalDateTime.now(ZONA_WIB).withNano(0);
        LocalDate hariIni = sekarang.toLocalDate();
        LocalTime waktuSekarang = sekarang.toLocalTime();
        LocalDate tanggalDipilih = parseTanggal(request.getParameter("tgl_filter"), hariIni);
        String sesi = parseSesi(request.getParameter("sesi_realtime"), waktuSekarang);

        try (Connection conn = Koneksi.getConnection()) {
            if (conn == null) {
                response.setStatus(HttpServletResponse.SC_SERVICE_UNAVAILABLE);
                response.getWriter().write("<div class='alert alert-danger mb-0'>Koneksi database tidak tersedia. Silakan coba lagi.</div>");
                return;
            }
            if ("more".equals(request.getParameter("mode"))) {
                renderMore(request, response, conn, tanggalDipilih, hariIni, waktuSekarang, sesi);
            } else {
                renderInitial(response, conn, tanggalDipilih, hariIni, waktuSekarang, sesi);
            }
        } catch (Exception ex) {
            getServletContext().log("Gagal memuat agenda ruangan real-time.", ex);
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().write("<div class='alert alert-danger mb-0'>Gagal memuat agenda ruangan. Silakan coba lagi.</div>");
        }
    }

    private void renderInitial(HttpServletResponse response, Connection conn,
            LocalDate selectedDate, LocalDate today, LocalTime now, String session) throws Exception {
        Map<String, AgendaRuangan> agenda = new LinkedHashMap<String, AgendaRuangan>();
        for (String room : RUANGAN) agenda.put(room, new AgendaRuangan());

        if (!selectedDate.isBefore(today)) {
            String day = selectedDate.format(FORMAT_HARI);
            for (String room : RUANGAN) {
                AgendaRuangan item = agenda.get(room);
                if (isDatabaseDay(day)) {
                    item.kuliah = loadJadwal(conn, room, day, session,
                            selectedDate.equals(today) ? now : null, null, 0);
                }
                item.peminjaman = loadPeminjaman(conn, room, selectedDate, session,
                        selectedDate.equals(today) ? now : null, null, 0);
            }
        }
        writeAgenda(response.getWriter(), agenda, selectedDate, today, session);
    }

    private void renderMore(HttpServletRequest request, HttpServletResponse response,
            Connection conn, LocalDate selectedDate, LocalDate today,
            LocalTime now, String session) throws Exception {
        String type = request.getParameter("type");
        String room = request.getParameter("room");
        String afterTime = parseCursorTime(request.getParameter("afterTime"));
        int afterId = parsePositiveInt(request.getParameter("afterId"));
        if (!("kuliah".equals(type) || "peminjaman".equals(type))
                || !containsRoom(room) || afterTime == null || afterId <= 0) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.getWriter().write("<span class='text-danger small'>Parameter halaman agenda tidak valid.</span>");
            return;
        }
        if (selectedDate.isBefore(today)) {
            response.getWriter().write("<div class='realtime-page-chunk'></div>");
            return;
        }
        LocalTime currentTime = selectedDate.equals(today) ? now : null;
        String day = selectedDate.format(FORMAT_HARI);
        AgendaPage page;
        if ("kuliah".equals(type)) {
            page = isDatabaseDay(day)
                    ? loadJadwal(conn, room, day, session, currentTime, afterTime, afterId)
                    : new AgendaPage();
        } else {
            page = loadPeminjaman(conn, room, selectedDate, session, currentTime, afterTime, afterId);
        }

        StringBuilder html = new StringBuilder(8192);
        html.append("<div class='realtime-page-chunk'>");
        for (String card : page.cards) html.append(card);
        html.append("</div>");
        if (page.hasMore) appendMoreButton(html, type, room, selectedDate, session, page);
        response.getWriter().write(html.toString());
    }

    private AgendaPage loadJadwal(Connection conn, String room, String day, String session,
            LocalTime currentTime, String afterTime, int afterId) throws Exception {
        AgendaPage page = new AgendaPage();
        StringBuilder sql = new StringBuilder(
                "SELECT j.id_jadwal, j.jam_mulai, j.jam_selesai, j.mata_kuliah "
              + "FROM jadwal_kuliah j WHERE j.id_ruangan = ? AND j.hari = ? ");
        appendFilterSesi(sql, "j.jam_mulai", session);
        if (currentTime != null) sql.append("AND j.jam_selesai > ? ");
        appendCursor(sql, "j.jam_mulai", "j.id_jadwal", afterTime != null);
        sql.append("ORDER BY j.jam_mulai ASC, j.id_jadwal ASC LIMIT ?");

        try (PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            int i = 1;
            ps.setString(i++, room);
            ps.setString(i++, day);
            if (currentTime != null) ps.setTime(i++, Time.valueOf(currentTime));
            if (afterTime != null) {
                Time cursor = Time.valueOf(afterTime);
                ps.setTime(i++, cursor);
                ps.setTime(i++, cursor);
                ps.setInt(i++, afterId);
            }
            ps.setInt(i, PAGE_SIZE + 1);
            try (ResultSet rs = ps.executeQuery()) {
                int count = 0;
                while (rs.next()) {
                    count++;
                    if (count > PAGE_SIZE) {
                        page.hasMore = true;
                        break;
                    }
                    Time start = rs.getTime("jam_mulai");
                    Time end = rs.getTime("jam_selesai");
                    int id = rs.getInt("id_jadwal");
                    page.cards.add("<div class='class-card " + roomClass(room) + " mb-2'>"
                            + "<div class='d-flex justify-content-between align-items-center'>"
                            + "<span class='class-time'>" + formatJam(start) + " - " + formatJam(end) + " WIB</span>"
                            + "<span class='badge bg-secondary' style='font-size:0.65rem;'>Kuliah Tetap</span>"
                            + "</div><div class='class-name fw-semibold mt-1'>"
                            + escapeHtml(rs.getString("mata_kuliah")) + "</div></div>");
                    page.afterTime = start == null ? null : start.toString();
                    page.afterId = id;
                }
            }
        }
        return page;
    }

    private AgendaPage loadPeminjaman(Connection conn, String room, LocalDate selectedDate,
            String session, LocalTime currentTime, String afterTime, int afterId) throws Exception {
        AgendaPage page = new AgendaPage();
        StringBuilder sql = new StringBuilder(
                "SELECT p.id_peminjaman, p.jam_mulai, p.jam_selesai, p.keperluan, p.status, m.nama "
              + "FROM peminjaman_ruangan p JOIN mahasiswa m ON m.id_mahasiswa = p.id_mahasiswa "
              + "WHERE p.id_ruangan = ? AND p.tanggal = ? ");
        appendFilterSesi(sql, "p.jam_mulai", session);
        if (currentTime != null) sql.append("AND p.jam_selesai > ? ");
        appendCursor(sql, "p.jam_mulai", "p.id_peminjaman", afterTime != null);
        sql.append("ORDER BY p.jam_mulai ASC, p.id_peminjaman ASC LIMIT ?");

        try (PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            int i = 1;
            ps.setString(i++, room);
            ps.setDate(i++, java.sql.Date.valueOf(selectedDate));
            if (currentTime != null) ps.setTime(i++, Time.valueOf(currentTime));
            if (afterTime != null) {
                Time cursor = Time.valueOf(afterTime);
                ps.setTime(i++, cursor);
                ps.setTime(i++, cursor);
                ps.setInt(i++, afterId);
            }
            ps.setInt(i, PAGE_SIZE + 1);
            try (ResultSet rs = ps.executeQuery()) {
                int count = 0;
                while (rs.next()) {
                    count++;
                    if (count > PAGE_SIZE) {
                        page.hasMore = true;
                        break;
                    }
                    String status = rs.getString("status");
                    String statusLabel = "Approved".equals(status) ? "Disetujui"
                            : ("Rejected".equals(status) ? "Ditolak"
                            : ("Selesai".equals(status) ? "Selesai" : "Pending"));
                    String badgeStatus = "Approved".equals(status) ? "bg-success"
                            : ("Rejected".equals(status) ? "bg-danger"
                            : ("Selesai".equals(status) ? "bg-secondary" : "bg-warning text-dark"));
                    Time start = rs.getTime("jam_mulai");
                    Time end = rs.getTime("jam_selesai");
                    int id = rs.getInt("id_peminjaman");
                    page.cards.add("<div class='class-card " + roomClass(room) + " mb-2 bg-light-subtle'>"
                            + "<div class='d-flex justify-content-between align-items-center'>"
                            + "<span class='class-time text-dark'>" + formatJam(start) + " - " + formatJam(end) + " WIB</span>"
                            + "<span class='badge " + badgeStatus + "' style='font-size:0.65rem;'>" + statusLabel + "</span>"
                            + "</div><div class='class-name mt-1'><strong>" + escapeHtml(rs.getString("keperluan"))
                            + "</strong><br><small class='text-muted'>Oleh: " + escapeHtml(rs.getString("nama"))
                            + "</small></div></div>");
                    page.afterTime = start == null ? null : start.toString();
                    page.afterId = id;
                }
            }
        }
        return page;
    }

    private static void appendCursor(StringBuilder sql, String startColumn,
            String idColumn, boolean hasCursor) {
        if (hasCursor) {
            sql.append("AND (").append(startColumn).append(" > ? OR (")
                    .append(startColumn).append(" = ? AND ").append(idColumn).append(" > ?)) ");
        }
    }

    private static void appendFilterSesi(StringBuilder sql, String column, String session) {
        if ("AM".equals(session)) sql.append("AND ").append(column).append(" < '12:00:00' ");
        else if ("PM".equals(session)) sql.append("AND ").append(column).append(" >= '12:00:00' ");
    }

    private static void writeAgenda(PrintWriter out, Map<String, AgendaRuangan> agenda,
            LocalDate selectedDate, LocalDate today, String session) {
        out.print("<div class='table-responsive'><table class='table schedule-table align-top mb-0 text-center'>");
        out.print("<thead><tr><th style='width:33.3%;'>Lab Komputer</th><th style='width:33.3%;'>Ruang 17</th><th style='width:33.3%;'>Ruang 19</th></tr></thead><tbody><tr>");
        for (String room : RUANGAN) {
            AgendaRuangan item = agenda.get(room);
            out.print("<td class='p-3'>");
            boolean hasAny = !item.kuliah.cards.isEmpty() || !item.peminjaman.cards.isEmpty();
            out.print("<div id='realtime-kuliah-");
            out.print(room);
            out.print("'>");
            for (String card : item.kuliah.cards) out.print(card);
            if (item.kuliah.hasMore) appendMoreButton(out, "kuliah", room, selectedDate, session, item.kuliah);
            out.print("</div><div id='realtime-peminjaman-");
            out.print(room);
            out.print("'>");
            for (String card : item.peminjaman.cards) out.print(card);
            if (item.peminjaman.hasMore) appendMoreButton(out, "peminjaman", room, selectedDate, session, item.peminjaman);
            out.print("</div>");
            if (!hasAny) {
                String message = selectedDate.isBefore(today)
                        ? "- Tidak ada agenda yang ditampilkan untuk tanggal lampau -"
                        : (selectedDate.equals(today)
                        ? "- Tidak ada agenda tersisa pada sesi " + ("ALL".equals(session) ? "hari ini" : session) + " -"
                        : "- Tidak ada agenda pada sesi yang dipilih -");
                out.print("<span class='text-muted small d-block py-3'>");
                out.print(escapeHtml(message));
                out.print("</span>");
            }
            out.print("</td>");
        }
        out.print("</tr></tbody></table></div>");
    }

    private static void appendMoreButton(StringBuilder html, String type, String room,
            LocalDate date, String session, AgendaPage page) {
        html.append("<button type='button' class='btn btn-outline-primary btn-sm mt-2 mb-2 js-realtime-more' ")
                .append("data-type='").append(type).append("' data-room='").append(room)
                .append("' data-date='").append(date).append("' data-session='").append(session)
                .append("' data-after-time='").append(page.afterTime).append("' data-after-id='")
                .append(page.afterId).append("'>Muat 50 agenda berikutnya</button>");
    }

    private static void appendMoreButton(PrintWriter out, String type, String room,
            LocalDate date, String session, AgendaPage page) {
        StringBuilder button = new StringBuilder();
        appendMoreButton(button, type, room, date, session, page);
        out.print(button.toString());
    }

    private static boolean containsRoom(String room) {
        for (String valid : RUANGAN) if (valid.equals(room)) return true;
        return false;
    }

    private static boolean isDatabaseDay(String day) {
        return "Senin".equals(day) || "Selasa".equals(day) || "Rabu".equals(day)
                || "Kamis".equals(day) || "Jumat".equals(day) || "Sabtu".equals(day);
    }

    private static LocalDate parseTanggal(String value, LocalDate fallback) {
        if (value == null || !value.matches("\\d{4}-\\d{2}-\\d{2}")) return fallback;
        try {
            return LocalDate.parse(value);
        } catch (DateTimeException ex) {
            return fallback;
        }
    }

    private static String parseSesi(String value, LocalTime now) {
        if ("AM".equals(value) || "PM".equals(value) || "ALL".equals(value)) return value;
        return now.isBefore(LocalTime.NOON) ? "AM" : "PM";
    }

    private static String parseCursorTime(String value) {
        if (value == null || !value.matches("\\d{2}:\\d{2}:\\d{2}")) return null;
        try {
            LocalTime.parse(value); // validasi format; pertahankan HH:mm:ss untuk java.sql.Time
            return value;
        } catch (DateTimeException ex) {
            return null;
        }
    }

    private static int parsePositiveInt(String value) {
        try {
            int id = Integer.parseInt(value);
            return id > 0 ? id : -1;
        } catch (Exception ex) {
            return -1;
        }
    }

    private static String roomClass(String room) {
        if ("LAB-KOMP".equals(room)) return "room-lab";
        if ("RUANG-17".equals(room)) return "room-17";
        return "room-19";
    }

    private static String formatJam(Time time) {
        return time == null ? "-" : time.toString().substring(0, 5).replace(':', '.');
    }

    private static String escapeHtml(String value) {
        if (value == null) return "";
        return value.replace("&", "&amp;").replace("<", "&lt;")
                .replace(">", "&gt;").replace("\"", "&quot;").replace("'", "&#39;");
    }
}
