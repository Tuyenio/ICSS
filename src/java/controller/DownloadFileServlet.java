package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.*;
import java.net.URLDecoder;
import java.net.URLEncoder;

public class DownloadFileServlet extends HttpServlet {

    private static String getUploadDir() {
        // Ưu tiên lấy từ biến môi trường (server)
        String dir = System.getenv("ICSS_UPLOAD_DIR");
        if (dir == null || dir.trim().isEmpty()) {
            dir = "D:/uploads"; // fallback local
        }
        return dir;
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");

        // Lấy tên file từ request
        String rawFileName = req.getParameter("file");
        if (rawFileName == null || rawFileName.trim().isEmpty()) {
            resp.setContentType("text/plain;charset=UTF-8");
            resp.getWriter().println("❌ Tên file không hợp lệ.");
            return;
        }

        // Decode UTF-8 tên file từ URL
        String fileName = URLDecoder.decode(rawFileName, "UTF-8");

        // 🔒 Chống path traversal (vd file=../../../../etc/passwd):
        // Upload luôn lưu phẳng trong thư mục upload, nên chỉ lấy phần tên file cuối cùng.
        // Giá trị cũ trong DB dạng "D:/uploads/abc.docx" hay "uploads\abc.docx" vẫn tải được.
        String baseName = fileName.substring(Math.max(fileName.lastIndexOf('/'), fileName.lastIndexOf('\\')) + 1).trim();
        if (baseName.isEmpty() || baseName.equals(".") || baseName.equals("..") || baseName.indexOf('\0') >= 0) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            resp.setContentType("text/plain;charset=UTF-8");
            resp.getWriter().println("❌ Tên file không hợp lệ.");
            return;
        }

        // Lấy thư mục upload đúng theo môi trường
        File uploadDir = new File(getUploadDir()).getCanonicalFile();
        File file = new File(uploadDir, baseName).getCanonicalFile();

        // Lớp bảo vệ thứ 2: file thực sự phải nằm ngay trong thư mục upload (chặn cả symlink ra ngoài)
        if (!uploadDir.equals(file.getParentFile())) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            resp.setContentType("text/plain;charset=UTF-8");
            resp.getWriter().println("❌ Tên file không hợp lệ.");
            return;
        }

        if (!file.exists() || !file.isFile()) {
            resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
            resp.setContentType("text/plain;charset=UTF-8");
            // Không lộ đường dẫn tuyệt đối trên server
            resp.getWriter().println("❌ File không tồn tại: " + baseName);
            return;
        }

        // Thiết lập header tải file (hỗ trợ tiếng Việt và ký tự đặc biệt)
        resp.setContentType("application/octet-stream");
        String utf8Name = file.getName();
        // RFC 5987: encode đầy đủ để hỗ trợ tên file Unicode
        String encodedName = java.net.URLEncoder.encode(utf8Name, "UTF-8").replaceAll("\\+", "%20");
        // HTTP header chỉ cho phép ASCII: thay các ký tự non-ASCII bằng _ làm fallback cho trình duyệt cũ
        String asciiFallback = utf8Name.replaceAll("[^\\x20-\\x7E]", "_");
        resp.setHeader("Content-Disposition",
                "attachment; filename=\"" + asciiFallback + "\"; filename*=UTF-8''" + encodedName);
        resp.setContentLengthLong(file.length());

        try (BufferedInputStream bis = new BufferedInputStream(new FileInputStream(file));
             BufferedOutputStream bos = new BufferedOutputStream(resp.getOutputStream())) {

            byte[] buffer = new byte[8192];
            int bytesRead;
            while ((bytesRead = bis.read(buffer)) != -1) {
                bos.write(buffer, 0, bytesRead);
            }
        }
    }
}
