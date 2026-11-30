package controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.text.Normalizer;
import java.time.LocalDateTime;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

/**
 * Màn hình "Đổi nước" - xếp thứ tự đổi bình nước tầng 2.
 * Chỉ những người trong danh sách doi_nuoc_nguoi mới tham gia đổi nước.
 * Mọi nhân viên đã đăng nhập đều xem được; người trong danh sách tự tích
 * "đã đổi nước" cho chính mình.
 */
public class doiNuoc extends HttpServlet {

    private static final ZoneId VN = ZoneId.of("Asia/Ho_Chi_Minh");
    private static final DateTimeFormatter FMT = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");
    /** Chặn bấm trùng: cùng 1 người không ghi nhận 2 lần trong khoảng này (phút). */
    private static final int CHONG_TRUNG_PHUT = 5;

    /** Danh sách ban đầu (theo file "Đổi bình nước Tầng 2"): {tên, số lần đã đổi}. */
    private static final Object[][] DU_LIEU_BAN_DAU = {
        {"Trần Đình Nam", 9},
        {"Nguyễn Ngọc Tuyền", 3},
        {"Trịnh Hữu Tuấn Anh", 2},
        {"Phan Văn Trường", 2},
        {"Mai Tấn Thép", 2},
        {"Trần Đức Tâm", 2},
        {"Phạm Minh Thắng", 1},
        {"Phạm Thành Lộc", 2},
        {"Nguyễn Hữu Huy Anh", 2},
        {"Nguyễn Thành Đạt", 1},
        {"Trương Chí Anh", 0},
        {"Nguyễn Văn Ba", 2}
    };

    private static boolean daKhoiTao = false;

    // ───────────────────────────── GET ─────────────────────────────
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userEmail") == null) {
            response.sendRedirect("login.jsp");
            return;
        }
        boolean laQuanTri = laQuanTri((String) session.getAttribute("vaiTro"));

        KNCSDL kn = null;
        try {
            kn = new KNCSDL();
            Connection cn = kn.cn;
            khoiTao(cn);

            // Danh sách người
            List<Map<String, Object>> nguoi = new ArrayList<>();
            Map<Integer, Map<String, Object>> theoId = new HashMap<>();
            try (Statement st = cn.createStatement();
                    ResultSet rs = st.executeQuery("SELECT id, ho_ten, thu_tu FROM doi_nuoc_nguoi ORDER BY thu_tu, id")) {
                while (rs.next()) {
                    Map<String, Object> m = new HashMap<>();
                    m.put("id", rs.getInt("id"));
                    m.put("ten", rs.getString("ho_ten"));
                    m.put("thuTu", rs.getInt("thu_tu"));
                    m.put("soLan", 0);
                    m.put("lanTrongGio", new ArrayList<String>()); // thời gian từng lần ("" = dữ liệu ban đầu)
                    m.put("lanCuoi", 0L);
                    nguoi.add(m);
                    theoId.put(rs.getInt("id"), m);
                }
            }

            // Lịch sử (cũ → mới để đánh số lần)
            List<Map<String, Object>> lichSu = new ArrayList<>();
            Map<Integer, Integer> demLan = new HashMap<>();
            try (Statement st = cn.createStatement();
                    ResultSet rs = st.executeQuery("SELECT id, nguoi_id, thoi_gian, nguoi_ghi FROM doi_nuoc_lich_su ORDER BY id")) {
                while (rs.next()) {
                    int nguoiId = rs.getInt("nguoi_id");
                    Map<String, Object> p = theoId.get(nguoiId);
                    if (p == null) {
                        continue;
                    }
                    LocalDateTime tg = rs.getObject("thoi_gian", LocalDateTime.class);
                    int lan = demLan.merge(nguoiId, 1, Integer::sum);
                    p.put("soLan", lan);
                    @SuppressWarnings("unchecked")
                    List<String> gio = (List<String>) p.get("lanTrongGio");
                    gio.add(tg == null ? "" : tg.format(FMT));
                    if (tg != null) {
                        p.put("lanCuoi", tg.atZone(VN).toInstant().toEpochMilli());
                    }

                    Map<String, Object> h = new HashMap<>();
                    h.put("id", rs.getInt("id"));
                    h.put("nguoiId", nguoiId);
                    h.put("ten", p.get("ten"));
                    h.put("lan", lan);
                    h.put("thoiGian", tg == null ? "" : tg.format(FMT));
                    h.put("nguoiGhi", rs.getString("nguoi_ghi"));
                    lichSu.add(h);
                }
            }
            Collections.reverse(lichSu); // mới nhất lên đầu

            // Người đang đăng nhập có trong danh sách không
            Map<String, Object> nv = kn.getNhanVienByEmail((String) session.getAttribute("userEmail"));
            Integer myNguoiId = timNguoi(nguoi, nv == null ? null : (String) nv.get("ho_ten"));

            for (Map<String, Object> h : lichSu) {
                boolean laCuaToi = myNguoiId != null && myNguoiId.equals(h.get("nguoiId"));
                boolean coGio = !"".equals(h.get("thoiGian"));
                h.put("coTheXoa", laQuanTri || (laCuaToi && coGio));
            }

            // Đề xuất: ít lần nhất; bằng nhau thì người đổi lâu nhất (hoặc chưa có mốc giờ) lên trước, rồi theo STT
            // Bảng cũng hiển thị theo đúng thứ tự này: số lần đổi ít nhất → nhiều nhất
            List<Map<String, Object>> thuTuDeXuat = nguoi;
            thuTuDeXuat.sort((a, b) -> {
                int c = Integer.compare((Integer) a.get("soLan"), (Integer) b.get("soLan"));
                if (c != 0) {
                    return c;
                }
                c = Long.compare((Long) a.get("lanCuoi"), (Long) b.get("lanCuoi"));
                if (c != 0) {
                    return c;
                }
                return Integer.compare((Integer) a.get("thuTu"), (Integer) b.get("thuTu"));
            });
            List<String> denLuot = new ArrayList<>();
            for (int i = 0; i < Math.min(3, thuTuDeXuat.size()); i++) {
                denLuot.add((String) thuTuDeXuat.get(i).get("ten"));
            }

            int maxLan = 0;
            for (Map<String, Object> p : nguoi) {
                maxLan = Math.max(maxLan, (Integer) p.get("soLan"));
            }

            request.setAttribute("nguoiList", nguoi);
            request.setAttribute("lichSu", lichSu);
            request.setAttribute("denLuot", denLuot);
            request.setAttribute("maxLan", maxLan);
            request.setAttribute("myNguoiId", myNguoiId);
            request.setAttribute("laQuanTri", laQuanTri);
            request.setAttribute("laAdmin", "Admin".equalsIgnoreCase((String) session.getAttribute("vaiTro")));
            request.getRequestDispatcher("doi_nuoc.jsp").forward(request, response);
        } catch (ClassNotFoundException | SQLException ex) {
            log("doiNuoc GET lỗi", ex);
            response.setContentType("text/html;charset=UTF-8");
            response.getWriter().println("<h3 style='color:red'>❌ Lỗi tải dữ liệu đổi nước. Vui lòng thử lại sau.</h3>");
        } finally {
            dong(kn);
        }
    }

    // ───────────────────────────── POST ─────────────────────────────
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/json;charset=UTF-8");
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userEmail") == null) {
            json(response, false, "Chưa đăng nhập");
            return;
        }
        boolean laQuanTri = laQuanTri((String) session.getAttribute("vaiTro"));
        String action = request.getParameter("action");

        KNCSDL kn = null;
        try {
            kn = new KNCSDL();
            Connection cn = kn.cn;
            khoiTao(cn);

            Map<String, Object> nv = kn.getNhanVienByEmail((String) session.getAttribute("userEmail"));
            String tenToi = nv == null ? null : (String) nv.get("ho_ten");
            Integer myNguoiId = timNguoiTheoTen(cn, tenToi);

            if ("tick".equals(action)) {
                int nguoiId;
                String idParam = request.getParameter("nguoiId");
                if (idParam != null && !idParam.isEmpty() && laQuanTri) {
                    nguoiId = Integer.parseInt(idParam); // quản trị ghi nhận hộ
                } else if (myNguoiId != null) {
                    nguoiId = myNguoiId;
                } else {
                    json(response, false, "Bạn không nằm trong danh sách đổi nước tầng 2");
                    return;
                }
                if (!tonTaiNguoi(cn, nguoiId)) {
                    json(response, false, "Không tìm thấy người này trong danh sách");
                    return;
                }
                // Chặn bấm trùng
                LocalDateTime now = LocalDateTime.now(VN);
                try (PreparedStatement ps = cn.prepareStatement(
                        "SELECT MAX(thoi_gian) FROM doi_nuoc_lich_su WHERE nguoi_id = ?")) {
                    ps.setInt(1, nguoiId);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            LocalDateTime last = rs.getObject(1, LocalDateTime.class);
                            if (last != null && last.plusMinutes(CHONG_TRUNG_PHUT).isAfter(now)) {
                                json(response, false, "Đã ghi nhận lần đổi nước lúc " + last.format(FMT)
                                        + ", không thể ghi nhận trùng trong " + CHONG_TRUNG_PHUT + " phút");
                                return;
                            }
                        }
                    }
                }
                try (PreparedStatement ps = cn.prepareStatement(
                        "INSERT INTO doi_nuoc_lich_su (nguoi_id, thoi_gian, nguoi_ghi) VALUES (?, ?, ?)")) {
                    ps.setInt(1, nguoiId);
                    ps.setObject(2, now);
                    ps.setString(3, tenToi);
                    ps.executeUpdate();
                }
                json(response, true, "Đã ghi nhận đổi nước");

            } else if ("huy".equals(action)) {
                int id = Integer.parseInt(request.getParameter("id"));
                Integer chuLan = null;
                boolean coGio = false;
                try (PreparedStatement ps = cn.prepareStatement(
                        "SELECT nguoi_id, thoi_gian FROM doi_nuoc_lich_su WHERE id = ?")) {
                    ps.setInt(1, id);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            chuLan = rs.getInt("nguoi_id");
                            coGio = rs.getObject("thoi_gian") != null;
                        }
                    }
                }
                if (chuLan == null) {
                    json(response, false, "Không tìm thấy bản ghi");
                    return;
                }
                boolean duocPhep = laQuanTri || (myNguoiId != null && myNguoiId.equals(chuLan) && coGio);
                if (!duocPhep) {
                    json(response, false, "Bạn không có quyền xóa bản ghi này");
                    return;
                }
                try (PreparedStatement ps = cn.prepareStatement("DELETE FROM doi_nuoc_lich_su WHERE id = ?")) {
                    ps.setInt(1, id);
                    ps.executeUpdate();
                }
                json(response, true, "Đã xóa lần đổi nước");
            } else if ("themNguoi".equals(action) || "suaNguoi".equals(action) || "xoaNguoi".equals(action)) {
                // Chỉ Admin được sửa danh sách người tham gia đổi nước
                if (!"Admin".equalsIgnoreCase((String) session.getAttribute("vaiTro"))) {
                    json(response, false, "Chỉ Admin được chỉnh sửa danh sách đổi nước");
                    return;
                }
                if ("xoaNguoi".equals(action)) {
                    int id = Integer.parseInt(request.getParameter("nguoiId"));
                    try (PreparedStatement ps = cn.prepareStatement("DELETE FROM doi_nuoc_nguoi WHERE id = ?")) {
                        ps.setInt(1, id);
                        json(response, ps.executeUpdate() > 0, "Đã xóa khỏi danh sách đổi nước");
                    }
                    return;
                }
                String ten = request.getParameter("hoTen");
                ten = ten == null ? "" : ten.trim().replaceAll("\\s+", " ");
                if (ten.isEmpty() || ten.length() > 100) {
                    json(response, false, "Họ tên không được để trống và tối đa 100 ký tự");
                    return;
                }
                int suaId = "suaNguoi".equals(action) ? Integer.parseInt(request.getParameter("nguoiId")) : -1;
                String key = chuanHoaTen(ten);
                try (Statement st = cn.createStatement();
                        ResultSet rs = st.executeQuery("SELECT id, ho_ten FROM doi_nuoc_nguoi")) {
                    while (rs.next()) {
                        if (rs.getInt("id") != suaId && key.equals(chuanHoaTen(rs.getString("ho_ten")))) {
                            json(response, false, "Người này đã có trong danh sách");
                            return;
                        }
                    }
                }
                if (suaId > 0) {
                    try (PreparedStatement ps = cn.prepareStatement("UPDATE doi_nuoc_nguoi SET ho_ten = ? WHERE id = ?")) {
                        ps.setString(1, ten);
                        ps.setInt(2, suaId);
                        ps.executeUpdate();
                    }
                    json(response, true, "Đã cập nhật tên");
                } else {
                    try (PreparedStatement ps = cn.prepareStatement(
                            "INSERT INTO doi_nuoc_nguoi (ho_ten, thu_tu) SELECT ?, COALESCE(MAX(thu_tu), 0) + 1 FROM doi_nuoc_nguoi")) {
                        ps.setString(1, ten);
                        ps.executeUpdate();
                    }
                    json(response, true, "Đã thêm vào danh sách đổi nước");
                }
            } else {
                json(response, false, "Yêu cầu không hợp lệ");
            }
        } catch (NumberFormatException ex) {
            json(response, false, "Dữ liệu không hợp lệ");
        } catch (ClassNotFoundException | SQLException ex) {
            log("doiNuoc POST lỗi", ex);
            json(response, false, "Lỗi hệ thống, vui lòng thử lại");
        } finally {
            dong(kn);
        }
    }

    // ───────────────────────────── helper ─────────────────────────────
    private static boolean laQuanTri(String role) {
        return "Admin".equalsIgnoreCase(role) || "Quản lý".equalsIgnoreCase(role);
    }

    private static void dong(KNCSDL kn) {
        if (kn != null) {
            try {
                kn.cn.close();
            } catch (SQLException ignore) {
            }
        }
    }

    private static void json(HttpServletResponse response, boolean ok, String msg) throws IOException {
        String esc = msg.replace("\\", "\\\\").replace("\"", "\\\"");
        response.getWriter().write("{\"success\": " + ok + ", \"message\": \"" + esc + "\"}");
    }

    /** Chuẩn hóa tên để so khớp: bỏ dấu, không phân biệt hoa thường và thứ tự các từ. */
    static String chuanHoaTen(String s) {
        if (s == null) {
            return "";
        }
        String t = Normalizer.normalize(s.trim().toLowerCase(Locale.ROOT), Normalizer.Form.NFD)
                .replaceAll("\\p{M}+", "").replace('đ', 'd');
        String[] tok = t.split("\\s+");
        Arrays.sort(tok);
        return String.join(" ", tok);
    }

    private static Integer timNguoi(List<Map<String, Object>> nguoi, String hoTen) {
        if (hoTen == null) {
            return null;
        }
        String key = chuanHoaTen(hoTen);
        for (Map<String, Object> p : nguoi) {
            if (key.equals(chuanHoaTen((String) p.get("ten")))) {
                return (Integer) p.get("id");
            }
        }
        return null;
    }

    private static Integer timNguoiTheoTen(Connection cn, String hoTen) throws SQLException {
        if (hoTen == null) {
            return null;
        }
        String key = chuanHoaTen(hoTen);
        try (Statement st = cn.createStatement();
                ResultSet rs = st.executeQuery("SELECT id, ho_ten FROM doi_nuoc_nguoi")) {
            while (rs.next()) {
                if (key.equals(chuanHoaTen(rs.getString("ho_ten")))) {
                    return rs.getInt("id");
                }
            }
        }
        return null;
    }

    private static boolean tonTaiNguoi(Connection cn, int id) throws SQLException {
        try (PreparedStatement ps = cn.prepareStatement("SELECT 1 FROM doi_nuoc_nguoi WHERE id = ?")) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    /** Tạo bảng + nạp dữ liệu ban đầu (chỉ chạy 1 lần, bảng đã có dữ liệu thì bỏ qua). */
    private static synchronized void khoiTao(Connection cn) throws SQLException {
        if (daKhoiTao) {
            return;
        }
        try (Statement st = cn.createStatement()) {
            st.executeUpdate("CREATE TABLE IF NOT EXISTS doi_nuoc_nguoi ("
                    + "id INT NOT NULL AUTO_INCREMENT PRIMARY KEY, "
                    + "ho_ten VARCHAR(100) NOT NULL, "
                    + "thu_tu INT NOT NULL DEFAULT 0"
                    + ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci");
            st.executeUpdate("CREATE TABLE IF NOT EXISTS doi_nuoc_lich_su ("
                    + "id INT NOT NULL AUTO_INCREMENT PRIMARY KEY, "
                    + "nguoi_id INT NOT NULL, "
                    + "thoi_gian DATETIME NULL, "
                    + "nguoi_ghi VARCHAR(100) NULL, "
                    + "KEY idx_nguoi (nguoi_id), "
                    + "CONSTRAINT fk_doi_nuoc_nguoi FOREIGN KEY (nguoi_id) REFERENCES doi_nuoc_nguoi (id) ON DELETE CASCADE"
                    + ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci");
        }
        boolean trong;
        try (Statement st = cn.createStatement();
                ResultSet rs = st.executeQuery("SELECT COUNT(*) FROM doi_nuoc_nguoi")) {
            rs.next();
            trong = rs.getInt(1) == 0;
        }
        if (trong) {
            boolean autoCommit = cn.getAutoCommit();
            cn.setAutoCommit(false);
            try {
                int thuTu = 1;
                for (Object[] d : DU_LIEU_BAN_DAU) {
                    int nguoiId;
                    try (PreparedStatement ps = cn.prepareStatement(
                            "INSERT INTO doi_nuoc_nguoi (ho_ten, thu_tu) VALUES (?, ?)", Statement.RETURN_GENERATED_KEYS)) {
                        ps.setString(1, (String) d[0]);
                        ps.setInt(2, thuTu++);
                        ps.executeUpdate();
                        try (ResultSet k = ps.getGeneratedKeys()) {
                            k.next();
                            nguoiId = k.getInt(1);
                        }
                    }
                    int soLan = (Integer) d[1];
                    try (PreparedStatement ps = cn.prepareStatement(
                            "INSERT INTO doi_nuoc_lich_su (nguoi_id, thoi_gian, nguoi_ghi) VALUES (?, NULL, 'Dữ liệu ban đầu')")) {
                        for (int i = 0; i < soLan; i++) {
                            ps.setInt(1, nguoiId);
                            ps.executeUpdate();
                        }
                    }
                }
                cn.commit();
            } catch (SQLException e) {
                cn.rollback();
                throw e;
            } finally {
                cn.setAutoCommit(autoCommit);
            }
        }
        daKhoiTao = true;
    }
}
