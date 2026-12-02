package servlet;

import config.Koneksi;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Time;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.DateTimeException;
import java.time.LocalTime;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import java.util.Locale;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/**
 * Pemuatan jadwal mingguan secara bertahap. Setiap kombinasi hari/ruangan
 * hanya mengirim maksimal 50 baris per request; keyset cursor memakai
 * (jam_mulai, id_jadwal) agar jam yang sama tidak terlewat.
 */
@WebServlet(name = "JadwalMingguanServlet", urlPatterns = {"/JadwalMingguanServlet"})
public class JadwalMingguanServlet extends HttpServlet {
    private static final int PAGE_SIZE = 50;
    private static final ZoneId ZONA_WIB = ZoneId.of("Asia/Jakarta");
    private static final DateTimeFormatter FORMAT_HARI =
            DateTimeFormatter.ofPattern("EEEE", new Locale("id", "ID"));
    private static final List<String> HARI_MINGGUAN = Arrays.asList(
            "Senin", "Selasa", "Rabu", "Kamis", "Jumat");
    private static final List<String> HARI_ENUM = Arrays.asList(
            "Senin", "Selasa", "Rabu", "Kamis", "Jumat", "Sabtu");
    private static final List<String> RUANGAN = Arrays.asList(
            "LAB-KOMP", "RUANG-17", "RUANG-19");

    private static final class SchedulePage {
        private final List<String> cards = new ArrayList<String>();
        private boolean hasMore;
        private String afterTime;
        private int afterId;
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");
        response.setHeader("Cache-Control", "no-store, no-cache, must-revalidate");
        response.setHeader("Pragma", "no-cache");

        String mode = request.getParameter("mode");
        LocalDateTime now = LocalDateTime.now(ZONA_WIB).withNano(0);
        String session = parseSession(request.getParameter("sesi_jadwal"));
        try (Connection conn = Koneksi.getConnection()) {
            if (conn == null) {
                response.setStatus(HttpServletResponse.SC_SERVICE_UNAVAILABLE);
                response.getWriter().write("<div class='alert alert-danger mb-0'>Koneksi database tidak tersedia.</div>");
                return;
            }
            if ("more".equals(mode)) {
                renderMore(request, response, conn, now, session);
            } else {
                renderInitial(request, response, conn, now, session);
            }
        } catch (Exception ex) {
            getServletContext().log("Gagal memuat jadwal mingguan secara bertahap.", ex);
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().write("<div class='alert alert-danger mb-0'>Jadwal gagal dimuat. Silakan muat ulang bagian ini.</div>");
        }
    }

    private void renderInitial(HttpServletRequest request, HttpServletResponse response,
            Connection conn, LocalDateTime now, String session) throws Exception {
        String dayParam = request.getParameter("hari_jadwal");
        boolean allDays = "Semua Hari".equals(dayParam);
        boolean autoHide = !allDays && (dayParam == null || dayParam.trim().isEmpty());
        List<String> days = new ArrayList<String>();
        if (allDays) {
            days.addAll(HARI_MINGGUAN);
        } else if (isAllowedDay(dayParam)) {
            days.add(dayParam);
        } else {
            days.add(now.toLocalDate().format(FORMAT_HARI));
        }

        StringBuilder html = new StringBuilder(16384);
        for (String day : days) {
            html.append("<div class='day-section shadow-sm mb-3'>")
                    .append("<div class='day-title d-flex justify-content-between align-items-center'><span>")
                    .append(escapeHtml(day));
            if (autoHide) html.append(" · Hari ini");
            if ("Jumat".equals(day)) {
                html.append("</span><span class='text-lowercase fw-normal text-muted' style='font-size:0.75rem;'>(Sesi Jumat)</span></div>");
            } else {
                html.append("</span></div>");
            }
            html.append("<div class='table-responsive'><table class='table schedule-table align-top mb-0 text-center'>")
                    .append("<thead><tr><th style='width:33.3%;'>Lab Komputer</th><th style='width:33.3%;'>Ruang 17</th><th style='width:33.3%;'>Ruang 19</th></tr></thead><tbody><tr>");
            for (String room : RUANGAN) {
                SchedulePage page = loadPage(conn, room, day, session, autoHide,
                        autoHide ? now.toLocalTime() : null,
                        null, 0);
                html.append("<td class='p-3'><div id='fixed-list-")
                        .append(day).append('-').append(room).append("' class='fixed-list'>");
                if (page.cards.isEmpty()) {
                    html.append("<span class='text-muted small d-block py-2' style='font-size:0.8rem;'>- Kosong -</span>");
                } else {
                    for (String card : page.cards) html.append(card);
                }
                html.append("</div>");
                if (page.hasMore) {
                    appendMoreButton(html, day, room, session, autoHide, page);
                }
                html.append("</td>");
            }
            html.append("</tr></tbody></table></div></div>");
        }
        response.getWriter().write(html.toString());
    }

    private void renderMore(HttpServletRequest request, HttpServletResponse response,
            Connection conn, LocalDateTime now, String session) throws Exception {
        String day = request.getParameter("day");
        String room = request.getParameter("room");
        boolean autoHide = "1".equals(request.getParameter("autoHide"));
        String afterTime = parseCursorTime(request.getParameter("afterTime"));
        int afterId = parsePositiveInt(request.getParameter("afterId"));
        if (!isAllowedDay(day) || !RUANGAN.contains(room) || afterTime == null || afterId <= 0) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.getWriter().write("<span class='text-danger small'>Parameter halaman jadwal tidak valid.</span>");
            return;
        }
        LocalTime currentTime = autoHide && day.equals(now.toLocalDate().format(FORMAT_HARI))
                ? now.toLocalTime() : null;
        SchedulePage page = loadPage(conn, room, day, session, autoHide, currentTime, afterTime, afterId);
        StringBuilder html = new StringBuilder(8192);
        html.append("<div class='fixed-page-chunk'>");
        for (String card : page.cards) html.append(card);
        html.append("</div>");
        if (page.hasMore) appendMoreButton(html, day, room, session, autoHide, page);
        response.getWriter().write(html.toString());
    }

    private SchedulePage loadPage(Connection conn, String room, String day, String session,
            boolean autoHide, LocalTime currentTime, String afterTime, int afterId) throws Exception {
        SchedulePage page = new SchedulePage();
        // Minggu tidak termasuk ENUM jadwal_kuliah pada skema aplikasi.
        if (!HARI_ENUM.contains(day)) return page;

        StringBuilder sql = new StringBuilder(
                "SELECT j.id_jadwal, j.jam_mulai, j.jam_selesai, j.mata_kuliah "
              + "FROM jadwal_kuliah j WHERE j.id_ruangan = ? AND j.hari = ? ");
        if ("AM".equals(session)) sql.append("AND j.jam_mulai < '12:00:00' ");
        else if ("PM".equals(session)) sql.append("AND j.jam_mulai >= '12:00:00' ");
        if (currentTime != null) sql.append("AND j.jam_selesai > ? ");
        if (afterTime != null) {
            sql.append("AND (j.jam_mulai > ? OR (j.jam_mulai = ? AND j.id_jadwal > ?)) ");
        }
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
                    String startText = formatTime(start);
                    String endText = formatTime(end);
                    String card = "<div class='class-card " + roomClass(room) + "'>"
                            + "<div class='class-time'>" + startText + " - " + endText + " WIB</div>"
                            + "<div class='class-name'>" + escapeHtml(rs.getString("mata_kuliah")) + "</div></div>";
                    page.cards.add(card);
                    page.afterTime = start == null ? null : start.toString();
                    page.afterId = id;
                }
            }
        }
        return page;
    }

    private static void appendMoreButton(StringBuilder html, String day, String room,
            String session, boolean autoHide, SchedulePage page) {
        html.append("<button type='button' class='btn btn-outline-primary btn-sm mt-2 js-fixed-more' ")
                .append("data-day='").append(day).append("' data-room='").append(room)
                .append("' data-session='").append(session).append("' data-after-time='").append(page.afterTime)
                .append("' data-after-id='").append(page.afterId).append("' data-auto-hide='")
                .append(autoHide ? "1" : "0").append("'>Muat 50 jadwal berikutnya</button>");
    }

    private static boolean isAllowedDay(String day) {
        return day != null && (HARI_MINGGUAN.contains(day) || HARI_ENUM.contains(day));
    }

    private static String parseSession(String value) {
        return "AM".equals(value) || "PM".equals(value) || "ALL".equals(value) ? value : "ALL";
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

    private static String formatTime(Time time) {
        return time == null ? "-" : time.toString().substring(0, 5).replace(':', '.');
    }

    private static String roomClass(String room) {
        if ("LAB-KOMP".equals(room)) return "room-lab";
        if ("RUANG-17".equals(room)) return "room-17";
        return "room-19";
    }

    private static String escapeHtml(String value) {
        if (value == null) return "";
        return value.replace("&", "&amp;").replace("<", "&lt;")
                .replace(">", "&gt;").replace("\"", "&quot;").replace("'", "&#39;");
    }
}
