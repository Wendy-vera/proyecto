package controlador;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.*;
import java.nio.file.*;

/**
 * Nirami — Servlet para servir imágenes subidas (uploads/).
 * Ruta: /uploads/*  →  sirve archivos desde el directorio uploads/
 *
 * Esto permite que las imágenes persistan aunque el WAR sea redesplegado,
 * siempre que se use una ruta absoluta configurable fuera del WAR.
 *
 * Para desarrollo: sirve desde ${contextPath}/uploads/ en el mismo WAR.
 * Para producción: cambiar BASE_DIR a una ruta externa.
 */
@WebServlet("/uploads/*")
public class ImagenServlet extends HttpServlet {

    private static final long MAX_AGE_SEGUNDOS = 60 * 60 * 24 * 7L; // 7 días cache

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {

        String pathInfo = req.getPathInfo(); // ej: /productos/uuid.jpg
        if (pathInfo == null || pathInfo.equals("/")) {
            res.sendError(404); return;
        }

        // Seguridad: evitar path traversal
        if (pathInfo.contains("..") || pathInfo.contains("//")) {
            res.sendError(400, "Ruta inválida"); return;
        }

        // Buscar primero dentro del contexto web (desarrollo)
        String realPath = getServletContext().getRealPath("/uploads" + pathInfo);
        File archivo = realPath != null ? new File(realPath) : null;

        if (archivo == null || !archivo.exists() || !archivo.isFile()) {
            res.sendError(404); return;
        }

        String nombre = archivo.getName().toLowerCase();
        String contentType;
        if      (nombre.endsWith(".jpg") || nombre.endsWith(".jpeg")) contentType = "image/jpeg";
        else if (nombre.endsWith(".png"))  contentType = "image/png";
        else if (nombre.endsWith(".webp")) contentType = "image/webp";
        else if (nombre.endsWith(".gif"))  contentType = "image/gif";
        else { res.sendError(415); return; }

        res.setContentType(contentType);
        res.setContentLengthLong(archivo.length());
        res.setHeader("Cache-Control", "public, max-age=" + MAX_AGE_SEGUNDOS);
        res.setHeader("X-Content-Type-Options", "nosniff");

        try (InputStream in = new FileInputStream(archivo);
             OutputStream out = res.getOutputStream()) {
            byte[] buf = new byte[8192];
            int n;
            while ((n = in.read(buf)) != -1) out.write(buf, 0, n);
        }
    }
}
