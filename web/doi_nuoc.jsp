<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.*" %>
<%!
    private static String esc(Object o) {
        if (o == null) {
            return "";
        }
        return String.valueOf(o).replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
                .replace("\"", "&quot;").replace("'", "&#39;");
    }
%>
<%
    List<Map<String, Object>> nguoiList = (List<Map<String, Object>>) request.getAttribute("nguoiList");
    List<Map<String, Object>> lichSu = (List<Map<String, Object>>) request.getAttribute("lichSu");
    List<String> denLuot = (List<String>) request.getAttribute("denLuot");
    Integer maxLanObj = (Integer) request.getAttribute("maxLan");
    Integer myNguoiId = (Integer) request.getAttribute("myNguoiId");
    Boolean laQuanTriObj = (Boolean) request.getAttribute("laQuanTri");
    if (nguoiList == null) nguoiList = new ArrayList<>();
    if (lichSu == null) lichSu = new ArrayList<>();
    if (denLuot == null) denLuot = new ArrayList<>();
    int maxLan = maxLanObj == null ? 0 : maxLanObj;
    boolean laQuanTri = laQuanTriObj != null && laQuanTriObj;
    boolean laAdmin = Boolean.TRUE.equals(request.getAttribute("laAdmin"));
    int soCot = Math.max(maxLan, 1);

    String vaiTro = (String) session.getAttribute("vaiTro");
    boolean giaoDienQuanLy = "Admin".equalsIgnoreCase(vaiTro) || "Quản lý".equalsIgnoreCase(vaiTro);

    // Người của tôi (nếu có trong danh sách)
    Map<String, Object> toi = null;
    for (Map<String, Object> p : nguoiList) {
        if (myNguoiId != null && myNguoiId.equals(p.get("id"))) {
            toi = p;
        }
    }
%>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta charset="UTF-8">
        <%@ include file="pwa_head.jspf" %>
        <link rel="icon" type="image/png" href="Img/logoics.png">
        <title>Đổi nước</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
        <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.2/css/all.min.css" rel="stylesheet">
        <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
        <script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
        <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
        <style>
            html, body {
                background: #f8fafc;
                font-family: 'Segoe UI', Roboto, sans-serif;
                color: #1e293b;
            }
            .main-content {
                padding: 36px 36px 24px 36px;
                min-height: 100vh;
                margin-left: 260px;
            }
            .avatar {
                width: 38px;
                height: 38px;
                border-radius: 50%;
                object-fit: cover;
            }
            .main-box {
                background: #fff;
                border-radius: 14px;
                box-shadow: 0 2px 12px #0001;
                padding: 24px;
            }
            @media (max-width: 1200px) {
                .main-content { margin-left: 240px; }
            }
            @media (max-width: 992px) {
                .main-content { margin-left: 76px; }
            }
            @media (max-width: 768px) {
                .main-box { padding: 14px 10px; }
                .main-content { padding: 10px 6px; }
            }
            @media (max-width: 576px) {
                .main-content { margin-left: 60px; }
            }

            .turn-card {
                background: linear-gradient(135deg, #0ea5e9 0%, #6366f1 100%);
                color: #fff;
                border-radius: 14px;
                padding: 20px 24px;
                box-shadow: 0 6px 20px rgba(99, 102, 241, .25);
            }
            .turn-card .label {
                font-size: .95rem;
                opacity: .9;
                font-weight: 600;
            }
            .turn-card .names {
                display: flex;
                flex-wrap: wrap;
                gap: 10px;
                margin-top: 10px;
            }
            .turn-card .name-chip {
                background: rgba(255, 255, 255, .2);
                border: 1px solid rgba(255, 255, 255, .35);
                border-radius: 999px;
                padding: 6px 16px;
                font-weight: 700;
                font-size: 1.05rem;
            }
            .turn-card .name-chip .rank {
                display: inline-block;
                width: 22px;
                height: 22px;
                line-height: 22px;
                text-align: center;
                border-radius: 50%;
                background: #fff;
                color: #4f46e5;
                font-size: .8rem;
                margin-right: 8px;
            }
            .my-box {
                border: 1px dashed #94a3b8;
                border-radius: 12px;
                padding: 14px 18px;
                background: #f1f5f9;
            }
            .nav-tabs .nav-link { font-weight: 600; color: #475569; }
            .nav-tabs .nav-link.active { color: #4f46e5; }

            .water-table { white-space: nowrap; }
            .water-table th, .water-table td { text-align: center; vertical-align: middle; }
            .water-table th.name, .water-table td.name { text-align: left; font-weight: 600; }
            .water-table td .tick { color: #16a34a; font-size: 1.05rem; }
            .water-table tr.is-turn td { background: #eef2ff; }
            .water-table tr.is-me td.name { color: #4f46e5; }
            .water-table td.total { font-weight: 700; }
            .badge-turn { background: #6366f1; font-size: .72rem; }
            .badge-me { background: #0ea5e9; font-size: .72rem; }
            .hist-seed { color: #94a3b8; }
        </style>
        <script>
            var PAGE_TITLE = '<i class="fa-solid fa-droplet me-2"></i>Đổi nước';
            var USER_PAGE_TITLE = PAGE_TITLE;
        </script>
    </head>
    <body>
        <% if (giaoDienQuanLy) { %>
        <div class="d-flex">
            <%@ include file="sidebar.jsp" %>
            <div class="flex-grow-1">
                <%@ include file="header.jsp" %>
        <% } else { %>
                <%@ include file="sidebarnv.jsp" %>
                <%@ include file="user_header.jsp" %>
        <% } %>

                <div class="main-content">
                    <!-- Đề xuất -->
                    <div class="turn-card mb-3">
                        <div class="label"><i class="fa-solid fa-droplet me-2"></i>Người đến lượt đổi nước:</div>
                        <div class="names">
                            <% if (denLuot.isEmpty()) { %>
                            <span class="name-chip">Chưa có dữ liệu</span>
                            <% } %>
                            <% for (int i = 0; i < denLuot.size(); i++) { %>
                            <span class="name-chip"><span class="rank"><%= i + 1 %></span><%= esc(denLuot.get(i)) %></span>
                            <% } %>
                        </div>
                        <div class="mt-2 small" style="opacity:.85">Gợi ý theo số lần đã đổi ít nhất (bằng nhau thì người đổi lâu nhất lên trước).</div>
                    </div>

                    <div class="main-box">
                        <!-- Ghi nhận của tôi -->
                        <div class="my-box mb-4 d-flex flex-wrap align-items-center justify-content-between gap-3">
                            <% if (toi != null) { %>
                            <div>
                                <div class="fw-bold"><i class="fa-solid fa-user-check me-2 text-primary"></i><%= esc(toi.get("ten")) %></div>
                                <div class="text-muted small">Bạn đã đổi nước <strong><%= toi.get("soLan") %></strong> lần. Đổi nước xong thì bấm nút bên cạnh để ghi nhận.</div>
                            </div>
                            <button type="button" class="btn btn-primary btn-lg" id="btnTick" data-id="<%= toi.get("id") %>">
                                <i class="fa-solid fa-check me-2"></i>Tôi đã đổi nước
                            </button>
                            <% } else { %>
                            <div class="text-muted">
                                <i class="fa-solid fa-circle-info me-2"></i>Bạn không nằm trong danh sách đổi nước tầng 2 nên chỉ có thể xem bảng.
                            </div>
                            <% } %>
                        </div>

                        <ul class="nav nav-tabs mb-3" id="tabDoiNuoc" role="tablist">
                            <li class="nav-item" role="presentation">
                                <button class="nav-link active" id="tab-bang" data-bs-toggle="tab" data-bs-target="#pane-bang" type="button" role="tab">
                                    <i class="fa-solid fa-table me-1"></i>Bảng đổi nước
                                </button>
                            </li>
                            <li class="nav-item" role="presentation">
                                <button class="nav-link" id="tab-lichsu" data-bs-toggle="tab" data-bs-target="#pane-lichsu" type="button" role="tab">
                                    <i class="fa-solid fa-clock-rotate-left me-1"></i>Lịch sử đổi nước
                                    <span class="badge bg-secondary ms-1"><%= lichSu.size() %></span>
                                </button>
                            </li>
                        </ul>

                        <div class="tab-content">
                            <!-- Tab bảng -->
                            <div class="tab-pane fade show active" id="pane-bang" role="tabpanel">
                                <% if (laAdmin) { %>
                                <div class="mb-3">
                                    <button type="button" class="btn btn-success btn-sm" id="btnThemNguoi">
                                        <i class="fa-solid fa-user-plus me-1"></i>Thêm người vào danh sách
                                    </button>
                                </div>
                                <% } %>
                                <div class="table-responsive">
                                    <table class="table table-bordered table-hover water-table align-middle mb-0">
                                        <thead class="table-light">
                                            <tr>
                                                <th style="width:60px">STT</th>
                                                <th class="name">Họ và tên</th>
                                                <% for (int k = 1; k <= soCot; k++) { %>
                                                <th>Lần <%= k %></th>
                                                <% } %>
                                                <th>Tổng</th>
                                                <% if (laQuanTri) { %><th></th><% } %>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <%
                                                int stt = 0;
                                                for (Map<String, Object> p : nguoiList) {
                                                    stt++;
                                                    String ten = (String) p.get("ten");
                                                    boolean denLuotNguoiNay = denLuot.contains(ten);
                                                    boolean laToi = myNguoiId != null && myNguoiId.equals(p.get("id"));
                                                    int soLan = (Integer) p.get("soLan");
                                                    List<String> gio = (List<String>) p.get("lanTrongGio");
                                            %>
                                            <tr class="<%= denLuotNguoiNay ? "is-turn" : "" %> <%= laToi ? "is-me" : "" %>">
                                                <td><%= stt %></td>
                                                <td class="name">
                                                    <%= esc(ten) %>
                                                    <% if (denLuotNguoiNay) { %><span class="badge badge-turn ms-1">Đến lượt</span><% } %>
                                                    <% if (laToi) { %><span class="badge badge-me ms-1">Tôi</span><% } %>
                                                </td>
                                                <% for (int k = 0; k < soCot; k++) {
                                                       if (k < soLan) {
                                                           String tip = gio.get(k).isEmpty() ? "Dữ liệu ban đầu" : gio.get(k);
                                                %>
                                                <td title="<%= esc(tip) %>"><i class="fa-solid fa-check tick"></i></td>
                                                <%     } else { %>
                                                <td></td>
                                                <%     }
                                                   } %>
                                                <td class="total"><%= soLan %></td>
                                                <% if (laQuanTri) { %>
                                                <td>
                                                    <button type="button" class="btn btn-sm btn-outline-primary btn-tick-ho"
                                                            data-id="<%= p.get("id") %>" data-ten="<%= esc(ten) %>"
                                                            title="Ghi nhận đã đổi nước cho người này">
                                                        <i class="fa-solid fa-plus"></i>
                                                    </button>
                                                    <% if (laAdmin) { %>
                                                    <button type="button" class="btn btn-sm btn-outline-secondary btn-sua-nguoi"
                                                            data-id="<%= p.get("id") %>" data-ten="<%= esc(ten) %>" title="Sửa tên">
                                                        <i class="fa-solid fa-pen"></i>
                                                    </button>
                                                    <button type="button" class="btn btn-sm btn-outline-danger btn-xoa-nguoi"
                                                            data-id="<%= p.get("id") %>" data-ten="<%= esc(ten) %>" title="Xóa khỏi danh sách">
                                                        <i class="fa-solid fa-user-minus"></i>
                                                    </button>
                                                    <% } %>
                                                </td>
                                                <% } %>
                                            </tr>
                                            <% } %>
                                        </tbody>
                                    </table>
                                </div>
                                <div class="small text-muted mt-2">Rê chuột vào dấu tích để xem thời gian đổi nước.</div>
                            </div>

                            <!-- Tab lịch sử -->
                            <div class="tab-pane fade" id="pane-lichsu" role="tabpanel">
                                <div class="table-responsive">
                                    <table class="table table-hover align-middle mb-0 water-table">
                                        <thead class="table-light">
                                            <tr>
                                                <th>Thời gian</th>
                                                <th class="name">Người đổi nước</th>
                                                <th>Lần thứ</th>
                                                <th>Ghi nhận bởi</th>
                                                <th style="width:60px"></th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <% if (lichSu.isEmpty()) { %>
                                            <tr><td colspan="5" class="text-muted py-4">Chưa có lịch sử đổi nước</td></tr>
                                            <% } %>
                                            <% for (Map<String, Object> h : lichSu) {
                                                   String tg = (String) h.get("thoiGian");
                                                   boolean seed = tg.isEmpty();
                                            %>
                                            <tr class="<%= seed ? "hist-seed" : "" %>">
                                                <td><%= seed ? "Trước khi dùng hệ thống" : esc(tg) %></td>
                                                <td class="name"><%= esc(h.get("ten")) %></td>
                                                <td><%= h.get("lan") %></td>
                                                <td><%= esc(h.get("nguoiGhi")) %></td>
                                                <td>
                                                    <% if ((Boolean) h.get("coTheXoa")) { %>
                                                    <button type="button" class="btn btn-sm btn-outline-danger btn-huy"
                                                            data-id="<%= h.get("id") %>" title="Xóa lần đổi nước này">
                                                        <i class="fa-solid fa-trash"></i>
                                                    </button>
                                                    <% } %>
                                                </td>
                                            </tr>
                                            <% } %>
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
        <% if (giaoDienQuanLy) { %>
            </div>
        </div>
        <% } %>

        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
        <script>
            (function () {
                // Giữ tab đang xem sau khi tải lại trang
                var KEY = 'doiNuocTab';
                try {
                    if (sessionStorage.getItem(KEY) === 'lichsu') {
                        var t = document.getElementById('tab-lichsu');
                        if (t) new bootstrap.Tab(t).show();
                    }
                } catch (e) {}
                document.querySelectorAll('#tabDoiNuoc button[data-bs-toggle="tab"]').forEach(function (b) {
                    b.addEventListener('shown.bs.tab', function (e) {
                        try { sessionStorage.setItem(KEY, e.target.id === 'tab-lichsu' ? 'lichsu' : 'bang'); } catch (x) {}
                    });
                });

                function post(data, okMsg) {
                    return $.ajax({url: 'doiNuoc', method: 'POST', data: data, dataType: 'json'}).then(function (r) {
                        if (r && r.success) {
                            return Swal.fire({icon: 'success', title: r.message || okMsg, timer: 1200, showConfirmButton: false})
                                    .then(function () { location.reload(); });
                        }
                        return Swal.fire({icon: 'warning', title: 'Không thực hiện được', text: (r && r.message) || 'Có lỗi xảy ra'});
                    }, function () {
                        return Swal.fire({icon: 'error', title: 'Lỗi kết nối', text: 'Vui lòng thử lại'});
                    });
                }

                function xacNhanTick(btn, data, text) {
                    Swal.fire({
                        title: 'Xác nhận đã đổi nước?',
                        text: text,
                        icon: 'question',
                        showCancelButton: true,
                        confirmButtonText: 'Đã đổi nước',
                        cancelButtonText: 'Hủy'
                    }).then(function (res) {
                        if (!res.isConfirmed) return;
                        btn.prop('disabled', true);
                        post(data).always(function () { btn.prop('disabled', false); });
                    });
                }

                $('#btnTick').on('click', function () {
                    xacNhanTick($(this), {action: 'tick'}, 'Ghi nhận 1 lần đổi nước cho bạn.');
                });
                $('.btn-tick-ho').on('click', function () {
                    var b = $(this);
                    xacNhanTick(b, {action: 'tick', nguoiId: b.data('id')}, 'Ghi nhận 1 lần đổi nước cho ' + b.data('ten') + '.');
                });
                function hoiTen(title, giaTri) {
                    return Swal.fire({
                        title: title,
                        input: 'text',
                        inputValue: giaTri || '',
                        inputPlaceholder: 'Họ và tên',
                        showCancelButton: true,
                        confirmButtonText: 'Lưu',
                        cancelButtonText: 'Hủy',
                        inputValidator: function (v) {
                            if (!v || !v.trim()) return 'Vui lòng nhập họ tên';
                        }
                    });
                }
                $('#btnThemNguoi').on('click', function () {
                    hoiTen('Thêm người vào danh sách đổi nước').then(function (res) {
                        if (res.isConfirmed) post({action: 'themNguoi', hoTen: res.value});
                    });
                });
                $('.btn-sua-nguoi').on('click', function () {
                    var b = $(this);
                    hoiTen('Sửa tên', b.data('ten')).then(function (res) {
                        if (res.isConfirmed) post({action: 'suaNguoi', nguoiId: b.data('id'), hoTen: res.value});
                    });
                });
                $('.btn-xoa-nguoi').on('click', function () {
                    var b = $(this);
                    Swal.fire({
                        title: 'Xóa ' + b.data('ten') + ' khỏi danh sách?',
                        text: 'Toàn bộ lịch sử đổi nước của người này cũng bị xóa. Không thể khôi phục.',
                        icon: 'warning',
                        showCancelButton: true,
                        confirmButtonColor: '#dc2626',
                        confirmButtonText: 'Xóa',
                        cancelButtonText: 'Hủy'
                    }).then(function (res) {
                        if (res.isConfirmed) post({action: 'xoaNguoi', nguoiId: b.data('id')});
                    });
                });
                $('.btn-huy').on('click', function () {
                    var b = $(this);
                    Swal.fire({
                        title: 'Xóa lần đổi nước này?',
                        text: 'Số lần đổi nước của người này sẽ giảm đi 1.',
                        icon: 'warning',
                        showCancelButton: true,
                        confirmButtonColor: '#dc2626',
                        confirmButtonText: 'Xóa',
                        cancelButtonText: 'Hủy'
                    }).then(function (res) {
                        if (res.isConfirmed) post({action: 'huy', id: b.data('id')});
                    });
                });
            })();
        </script>
    </body>
</html>
