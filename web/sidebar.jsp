<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String uri = request.getRequestURI(); // ví dụ: /ICSS/dsnhanvien
    String currentPath = uri.substring(uri.lastIndexOf("/") + 1); // ví dụ: dsnhanvien
%>

<style>
    /* PREMIUM SIDEBAR DESIGN */
    .sidebar {
        min-height: 100vh;
        max-height: 100vh;
        background: linear-gradient(145deg,
            rgba(15, 23, 42, 0.95) 0%,
            rgba(30, 41, 59, 0.95) 35%,
            rgba(51, 65, 85, 0.95) 70%,
            rgba(30, 41, 59, 0.95) 100%
            );
        backdrop-filter: blur(20px);
        -webkit-backdrop-filter: blur(20px);
        border-right: 1px solid rgba(255, 255, 255, 0.1);
        color: #fff;
        width: 260px;
        transition: all 0.4s cubic-bezier(0.25, 0.8, 0.25, 1);
        box-shadow:
            0 25px 50px rgba(0, 0, 0, 0.25),
            inset 0 1px 0 rgba(255, 255, 255, 0.1),
            0 0 0 1px rgba(255, 255, 255, 0.05);
        position: fixed;
        top: 0;
        left: 0;
        bottom: 0;
        z-index: 1000;
        overflow-y: auto;
        overflow-x: hidden;
    }

    .sidebar::before {
        content: '';
        position: absolute;
        top: 0;
        left: 0;
        right: 0;
        bottom: 0;
        background: url('data:image/svg+xml,<svg width="60" height="60" viewBox="0 0 60 60" xmlns="http://www.w3.org/2000/svg"><g fill="none" fill-rule="evenodd"><g fill="%23ffffff" fill-opacity="0.02"><circle cx="30" cy="30" r="1"/></g></svg>');
        pointer-events: none;
    }

    .sidebar:hover {
        background: linear-gradient(145deg,
            rgba(30, 41, 59, 0.98) 0%,
            rgba(51, 65, 85, 0.98) 35%,
            rgba(71, 85, 105, 0.98) 70%,
            rgba(51, 65, 85, 0.98) 100%
            );
        box-shadow:
            0 30px 60px rgba(0, 0, 0, 0.3),
            inset 0 1px 0 rgba(255, 255, 255, 0.15),
            0 0 0 1px rgba(255, 255, 255, 0.1);
    }
    /* Toggle state for touch/responsive devices */
    .sidebar.expanded {
        width: 260px !important;
    }

    .sidebar.expanded .sidebar-nav a span {
        opacity: 1 !important;
    }

    .sidebar-toggle-btn{
        display: none;
        position: absolute;
        /* placed at bottom under the menu on small screens */
        right: 10px;
        bottom: 18px;
        width: 56px;
        height: 56px;
        border-radius: 12px;
        background: rgba(255,255,255,0.06);
        border: 1px solid rgba(255,255,255,0.06);
        color: #fff;
        display:flex;
        align-items:center;
        justify-content:center;
        cursor:pointer;
        z-index:1101;
        box-shadow: 0 6px 18px rgba(0,0,0,0.25);
        transition: transform 0.25s ease, background 0.25s;
        font-size: 1.4rem; /* bigger arrow to match menu icons */
    }

    .sidebar-toggle-btn .fa-chevron-right{
        transition: transform 0.25s ease;
    }

    .sidebar.expanded .sidebar-toggle-btn .fa-chevron-right{
        transform: rotate(180deg);
    }

    .sidebar .sidebar-title {
        font-size: 1.8rem;
        font-weight: 800;
        letter-spacing: 2px;
        background: linear-gradient(135deg, #60a5fa, #34d399, #a855f7);
        -webkit-background-clip: text;
        background-clip: text;
        -webkit-text-fill-color: transparent;
        padding: 24px 0;
        background-color: rgba(15, 23, 42, 0.6);
        border-bottom: 1px solid rgba(255, 255, 255, 0.1);
        transition: all 0.4s ease;
        cursor: pointer;
        position: relative;
        text-shadow: 0 0 30px rgba(96, 165, 250, 0.3);
    }

    .sidebar .sidebar-title::before {
        content: '';
        position: absolute;
        bottom: 0;
        left: 50%;
        width: 0;
        height: 2px;
        background: linear-gradient(90deg, #60a5fa, #34d399);
        transition: all 0.4s ease;
        transform: translateX(-50%);
    }

    .sidebar .sidebar-title:hover::before {
        width: 80px;
    }

    .sidebar .sidebar-title:hover {
        text-shadow:
            0 0 20px rgba(96, 165, 250, 0.6),
            0 0 40px rgba(52, 211, 153, 0.4),
            0 0 60px rgba(168, 85, 247, 0.3);
    }

    .sidebar-nav {
        padding: 16px 0;
        margin: 0;
        list-style: none;
    }

    .sidebar-nav li {
        margin: 8px 0;
        position: relative;
    }

    .sidebar-nav a {
        color: rgba(226, 232, 240, 0.9);
        text-decoration: none;
        display: flex;
        align-items: center;
        gap: 16px;
        padding: 16px 24px;
        border-radius: 16px;
        font-size: 1.05rem;
        font-weight: 600;
        transition: all 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275);
        position: relative;
        overflow: hidden;
        margin: 0 12px;
        backdrop-filter: blur(10px);
        -webkit-backdrop-filter: blur(10px);
    }

    .sidebar-nav a::before {
        content: "";
        position: absolute;
        top: 0;
        left: -100%;
        width: 100%;
        height: 100%;
        background: linear-gradient(135deg,
            rgba(96, 165, 250, 0.3) 0%,
            rgba(52, 211, 153, 0.2) 50%,
            rgba(168, 85, 247, 0.3) 100%
            );
        transition: left 0.6s cubic-bezier(0.23, 1, 0.320, 1);
        border-radius: 16px;
    }

    .sidebar-nav a::after {
        content: "";
        position: absolute;
        top: 50%;
        right: 16px;
        width: 4px;
        height: 0;
        background: linear-gradient(to bottom, #60a5fa, #34d399);
        transition: height 0.3s ease;
        transform: translateY(-50%);
        border-radius: 2px;
    }

    .sidebar-nav a:hover::before {
        left: 0;
    }

    .sidebar-nav a:hover::after {
        height: 20px;
    }

    .sidebar-nav a:hover {
        background: linear-gradient(135deg,
            rgba(255, 255, 255, 0.15) 0%,
            rgba(255, 255, 255, 0.05) 100%
            );
        color: #ffffff;
        transform: translateX(8px) scale(1.02);
        box-shadow:
            0 10px 25px rgba(0, 0, 0, 0.15),
            inset 0 1px 0 rgba(255, 255, 255, 0.2);
    }

    .sidebar-nav a.active {
        background: linear-gradient(135deg,
            rgba(96, 165, 250, 0.3) 0%,
            rgba(52, 211, 153, 0.2) 50%,
            rgba(168, 85, 247, 0.3) 100%
            );
        color: #ffffff;
        font-weight: 700;
        box-shadow:
            0 15px 35px rgba(96, 165, 250, 0.2),
            inset 0 1px 0 rgba(255, 255, 255, 0.3);
        border: 1px solid rgba(255, 255, 255, 0.2);
    }

    .sidebar-nav a.active::after {
        height: 24px;
        background: linear-gradient(to bottom, #ffffff, #60a5fa);
    }

    .sidebar-nav a .fa-solid {
        width: 28px;
        text-align: center;
        font-size: 1.3rem;
        transition: all 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275);
        filter: drop-shadow(0 0 5px rgba(255, 255, 255, 0.1));
    }

    .sidebar-nav a:hover .fa-solid {
        transform: rotate(5deg) scale(1.15);
        filter: drop-shadow(0 0 15px rgba(96, 165, 250, 0.4));
    }

    .sidebar-nav a.active .fa-solid {
        transform: scale(1.1);
        filter: drop-shadow(0 0 10px rgba(255, 255, 255, 0.3));
    }

    /* PREMIUM HOVER EFFECTS */
    .sidebar-nav li:hover {
        filter: brightness(1.1);
    }

    .sidebar-nav .has-submenu .submenu {
        list-style: none;
        padding-left: 42px;
        margin-top: 4px;
        display: none;
    }

    .sidebar-nav .submenu li a {
        padding: 12px 18px;
        font-size: 0.95rem;
        opacity: 0.85;
        border-radius: 12px;
    }

    .sidebar-nav .submenu li a:hover {
        background: rgba(255, 255, 255, 0.12);
        opacity: 1;
        transform: translateX(6px);
    }

    .submenu-toggle .fa-chevron-down {
        transition: transform 0.3s ease;
    }

    .has-submenu.open > a .fa-chevron-down {
        transform: rotate(-180deg);
    }

    /* RESPONSIVE DESIGN */
    @media (max-width: 1200px) {
        .sidebar {
            width: 240px;
        }
    }

    .sidebar-toggle-btn {
        display: none !important;
        position: static !important;
        margin: 10px auto !important;
    }

    /* Chỉ hiển thị trên màn hình mobile < 992px */
    @media (max-width: 992px) {
        .sidebar-toggle-btn {
            display: flex !important;
            width: 46px;
            height: 46px;
            border-radius: 12px;
            background: rgba(255,255,255,0.1);
            border: 1px solid rgba(255,255,255,0.2);
            justify-content: center;
            align-items: center;
            cursor: pointer;
            backdrop-filter: blur(6px);
            transition: .3s ease;
        }

        .sidebar-toggle-btn i {
            color: #fff;
            font-size: 1.2rem;
            transition: transform .3s ease;
        }

        .sidebar.expanded .sidebar-toggle-btn i {
            transform: rotate(180deg);
        }
    }

    @media (max-width: 992px) {
        .sidebar {
            width: 76px;
            transition: width 0.3s ease;
        }

        .sidebar:hover {
            width: 260px;
        }

        .sidebar .sidebar-title {
            font-size: 1.4rem;
            padding: 18px 0;
            overflow: hidden;
            white-space: nowrap;
        }

        .sidebar-nav a span {
            opacity: 0;
            transition: opacity 0.3s ease;
        }

        .sidebar:hover .sidebar-nav a span {
            opacity: 1;
        }

        .sidebar-nav a {
            justify-content: flex-start;
            padding: 16px 12px;
            margin: 0 8px;
        }

        .sidebar:hover .sidebar-nav a {
            padding: 16px 24px;
            margin: 0 12px;
        }
    }

    @media (max-width: 576px) {
        .sidebar {
            width: 60px;
        }

        .sidebar:hover {
            width: 240px;
        }
    }
</style>

<nav class="sidebar p-0">
    <div class="sidebar-title text-center py-4 border-bottom border-secondary" style="cursor:pointer;"
         onclick="location.href = 'index.jsp'">
        <i class="fa-solid fa-cube me-2"></i>ICSS
    </div>

    <ul class="sidebar-nav mt-3">
        <li><a href="index.jsp" class="<%= currentPath.equals("index.jsp") ? "active" : "" %>">
                <i class="fa-solid fa-chart-line"></i><span>Dashboard</span></a></li>

        <li><a href="dsnhanvien" class="<%= currentPath.equals("employee.jsp") ? "active" : "" %>">
                <i class="fa-solid fa-users-gear"></i><span>Nhân sự</span></a></li>

        <li><a href="dsNhomduan" class="<%= currentPath.equals("nhomDuan.jsp") ? "active" : "" %>">
                <i class="fa-solid fa-diagram-project"></i><span>Dự án</span></a></li>

        <li><a href="dsCongviec" class="<%= currentPath.equals("task.jsp") ? "active" : "" %>">
                <i class="fa-solid fa-list-check"></i><span>Công việc</span></a></li>

        <li><a href="dsPhongban" class="<%= currentPath.equals("department.jsp") ? "active" : "" %>">
                <i class="fa-solid fa-building-user"></i><span>Phòng ban</span></a></li>

        <li><a href="dsTaiSan" class="<%= currentPath.equals("asset.jsp") ? "active" : "" %>">
            <i class="fa-solid fa-boxes-stacked"></i><span>Tài sản</span></a></li>

        <%
    // Kiểm tra xem trang hiện tại thuộc nhóm chấm công
    boolean isChamCongGroup =
            uri.contains("dsChamCong") ||
            uri.contains("userChamCong") ||
            currentPath.equals("attendance.jsp") ||
            currentPath.equals("chamcong.jsp");

    boolean isQLChamCong = uri.contains("dsChamCong") || currentPath.equals("attendance.jsp");
    boolean isUserChamCong = uri.contains("userChamCong") || currentPath.equals("chamcong.jsp");
        %>

        <li class="has-submenu <%= isChamCongGroup ? "open" : "" %>">

            <a href="#" class="submenu-toggle <%= isChamCongGroup ? "active" : "" %>">
                <i class="fa-solid fa-calendar-check"></i><span>Chấm công</span>
                <i class="fa-solid fa-chevron-down ms-auto small"></i>
            </a>

            <ul class="submenu" style="<%= isChamCongGroup ? "display:block;" : "display:none;" %>">

                <!-- Quản lý chấm công -->
                <li>
                    <a href="dsChamCong" class="<%= isQLChamCong ? "active" : "" %>">
                        <i class="fa-solid fa-list"></i><span>Quản lý chấm công</span>
                    </a>
                </li>

                <!-- Chấm công cá nhân -->
                <li>
                    <a href="userChamCong" class="<%= isUserChamCong ? "active" : "" %>">
                        <i class="fa-solid fa-calendar-check"></i><span>Chấm công</span>
                    </a>
                </li>

            </ul>
        </li>

        <%-- Nghỉ phép (với submenu giống Chấm công) --%>
        <%
            boolean isNghiPhepGroup = currentPath.equals("leave_management.jsp") || currentPath.equals("admin_leave.jsp") || currentPath.equals("admin_leave_statistics.jsp");
            boolean isQLNghiPhep = currentPath.equals("leave_management.jsp");
            boolean isAdminNghiPhep = currentPath.equals("admin_leave.jsp");
            boolean isLeaveStats = currentPath.equals("admin_leave_statistics.jsp");
        %>
        <li class="has-submenu <%= isNghiPhepGroup ? "open" : "" %>">
            <a href="#" class="submenu-toggle <%= isNghiPhepGroup ? "active" : "" %>">
                <i class="fa-solid fa-calendar-xmark"></i><span>Nghỉ phép</span>
                <i class="fa-solid fa-chevron-down ms-auto small"></i>
            </a>

            <ul class="submenu" style="<%= isNghiPhepGroup ? "display:block;" : "display:none;" %>">

                <!-- Quản lý nghỉ phép -->
                <li>
                    <a href="dsNghiPhep" class="<%= isQLNghiPhep ? "active" : "" %>">
                        <i class="fa-solid fa-list"></i><span>Quản lý nghỉ phép</span>
                    </a>
                </li>

                <!-- Thống kê ngày phép -->
                <li>
                    <a href="adminLeaveStats" class="<%= isLeaveStats ? "active" : "" %>">
                        <i class="fa-solid fa-chart-bar"></i><span>Thống kê ngày phép</span>
                    </a>
                </li>

                <!-- Nghỉ phép (Admin tạo đơn) -->
                <li>
                    <a href="adminNghiPhep" class="<%= isAdminNghiPhep ? "active" : "" %>">
                        <i class="fa-solid fa-calendar-xmark"></i><span>Nghỉ phép</span>
                    </a>
                </li>

            </ul>
        </li>

        <li><a href="dsLichtrinh" class="<%= currentPath.equals("calendar.jsp") ? "active" : "" %>">
                <i class="fa-solid fa-calendar-days"></i><span>Lịch trình</span></a></li>

        <li><a href="svBaocao" class="<%= currentPath.equals("report.jsp") ? "active" : "" %>">
                <i class="fa-solid fa-chart-column"></i><span>Báo cáo</span></a></li>

        <li><a href="dsTailieu" class="<%= currentPath.equals("documents.jsp") ? "active" : "" %>">
                <i class="fa-solid fa-folder-open"></i><span>Thư viện tài liệu</span></a></li>
        <li><a href="doiNuoc" class="<%= currentPath.equals("doi_nuoc.jsp") ? "active" : "" %>">
                <i class="fa-solid fa-droplet"></i><span>Đổi nước</span></a></li>
        <div class="sidebar-toggle-btn">
            <i class="fa-solid fa-chevron-right"></i>
        </div>
    </ul>
    <!-- responsive toggle button: moved down under the menu; visible only on small screens -->

</nav>
<script>
    $(document).on("click", ".submenu-toggle", function (e) {
        e.preventDefault();

        const parent = $(this).closest(".has-submenu");

        parent.toggleClass("open");
        parent.find(".submenu").slideToggle(250);
    });

    // toggle sidebar expansion on small screens when arrow clicked
    $(document).on('click', '.sidebar-toggle-btn', function (e) {
        e.stopPropagation();
        $('.sidebar').toggleClass('expanded');
    });

    // close when clicking outside (only on small screens)
    $(document).on('click touchstart', function (e) {
        if (window.innerWidth <= 992) {
            if (!$(e.target).closest('.sidebar').length) {
                $('.sidebar').removeClass('expanded');
            }
        }
    });
</script>
