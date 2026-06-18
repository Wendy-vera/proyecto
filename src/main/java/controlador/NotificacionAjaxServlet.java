package controlador;

import dao.NotificacionDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import modelo.Notificacion;
import modelo.Usuario;
import util.SesionUtil;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

/**
 * Nirami — Endpoint AJAX para notificaciones.
 * GET  /api/notificaciones        → JSON lista de no leídas
 * POST /api/notificaciones/leer   → marcar todas leídas
 * POST /api/notificaciones/leer/ID → marcar una leída
 */
@WebServlet("/api/notificaciones/*")
public class NotificacionAjaxServlet extends HttpServlet {

    private final NotificacionDAO notifDAO = new NotificacionDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        res.setContentType("application/json;charset=UTF-8");
        Usuario u = SesionUtil.getUsuario(req);
        if (u == null) { res.getWriter().write("{\"error\":\"no autenticado\"}"); return; }

        try {
            List<Notificacion> lista = notifDAO.listarNoLeidas(u.getIdUsuario());
            int total = notifDAO.contarNoLeidas(u.getIdUsuario());
            StringBuilder sb = new StringBuilder("{\"total\":" + total + ",\"items\":[");
            for (int i = 0; i < lista.size(); i++) {
                Notificacion n = lista.get(i);
                if (i > 0) sb.append(",");
                sb.append("{\"id\":").append(n.getIdNotif())
                  .append(",\"mensaje\":\"").append(escJson(n.getMensaje())).append("\"")
                  .append(",\"tipo\":\"").append(n.getTipo()).append("\"")
                  .append(",\"leida\":").append(n.isLeida())
                  .append("}");
            }
            sb.append("]}");
            res.getWriter().write(sb.toString());
        } catch (SQLException e) {
            res.getWriter().write("{\"error\":\"db\"}");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        res.setContentType("application/json;charset=UTF-8");
        Usuario u = SesionUtil.getUsuario(req);
        if (u == null) { res.getWriter().write("{\"ok\":false}"); return; }

        String info = req.getPathInfo(); // null, "/leer", "/leer/123"
        try {
            if (info == null || "/leer".equals(info)) {
                notifDAO.marcarTodasLeidas(u.getIdUsuario());
            } else if (info.startsWith("/leer/")) {
                int id = Integer.parseInt(info.substring(6));
                notifDAO.marcarLeida(id);
            }
            res.getWriter().write("{\"ok\":true}");
        } catch (SQLException | NumberFormatException e) {
            res.getWriter().write("{\"ok\":false}");
        }
    }

    private String escJson(String s) {
        if (s == null) return "";
        return s.replace("\\","\\\\").replace("\"","\\\"")
                .replace("\n","\\n").replace("\r","\\r");
    }
}
