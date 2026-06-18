package controlador;

import dao.*;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import util.SesionUtil;

import java.io.IOException;
import java.sql.SQLException;

/**
 * Nirami — Controlador público de la Tienda.
 * Rutas: /tienda  /producto  /notificaciones
 */
@WebServlet(urlPatterns = {"/tienda", "/producto", "/notificaciones"})
public class TiendaServlet extends HttpServlet {

    private final ProductoDAO     productoDAO = new ProductoDAO();
    private final CategoriaDAO    catDAO      = new CategoriaDAO();
    private final FavoritoDAO     favoritoDAO = new FavoritoDAO();
    private final HistorialDAO    histDAO     = new HistorialDAO();
    private final NotificacionDAO notifDAO    = new NotificacionDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        String path = req.getServletPath();
        try {
            switch (path) {
                case "/tienda"         -> mostrarTienda(req, res);
                case "/producto"       -> mostrarProducto(req, res);
                case "/notificaciones" -> mostrarNotificaciones(req, res);
            }
        } catch (SQLException e) {
            getServletContext().log("Error en TiendaServlet", e);
            req.setAttribute("error", "Error al cargar la tienda.");
            req.getRequestDispatcher("/jsp/comun/error.jsp").forward(req, res);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        if ("/notificaciones".equals(req.getServletPath())) {
            try {
                var u = SesionUtil.getUsuario(req);
                if (u != null) notifDAO.marcarTodasLeidas(u.getIdUsuario());
                res.setContentType("application/json");
                res.getWriter().write("{\"ok\":true}");
            } catch (SQLException e) {
                res.getWriter().write("{\"ok\":false}");
            }
        }
    }

    // ── Landing / Catálogo ────────────────────────────────────

    private void mostrarTienda(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, ServletException, IOException {
        int    cat      = parsearInt(req.getParameter("cat"), 0);
        String busqueda = req.getParameter("q");
        String orden    = req.getParameter("orden");

        req.setAttribute("categorias",  catDAO.listarActivas());
        req.setAttribute("productos",   productoDAO.listarCatalogo(cat, busqueda, orden));
        req.setAttribute("masVistos",   productoDAO.listarMasVistos(8));
        req.setAttribute("catSeleccionada", cat);
        req.setAttribute("busqueda",    busqueda);
        req.setAttribute("orden",       orden);

        req.getRequestDispatcher("/jsp/cliente/tienda.jsp").forward(req, res);
    }

    // ── Detalle de producto ───────────────────────────────────

    private void mostrarProducto(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, ServletException, IOException {
        int idProducto = parsearInt(req.getParameter("id"), 0);
        if (idProducto == 0) { res.sendRedirect(req.getContextPath() + "/tienda"); return; }

        var producto = productoDAO.buscarPorId(idProducto);
        if (producto == null || !producto.isAprobado()) {
            res.sendRedirect(req.getContextPath() + "/tienda"); return;
        }

        producto.setImagenes(productoDAO.listarImagenes(idProducto));
        req.setAttribute("producto", producto);

        // Productos relacionados (misma categoría)
        req.setAttribute("relacionados",
            productoDAO.listarCatalogo(producto.getIdCategoria(), null, "popular"));

        // Registrar en historial y marcar favorito si hay sesión
        var usuario = SesionUtil.getUsuario(req);
        if (usuario != null && "CLIENTE".equals(usuario.getRol())) {
            histDAO.registrarVista(usuario.getIdUsuario(), idProducto);
            req.setAttribute("esFavorito",
                favoritoDAO.esFavorito(usuario.getIdUsuario(), idProducto));
        }

        req.getRequestDispatcher("/jsp/cliente/productoDetalle.jsp").forward(req, res);
    }

    // ── Notificaciones ────────────────────────────────────────

    private void mostrarNotificaciones(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, ServletException, IOException {
        var usuario = SesionUtil.getUsuario(req);
        if (usuario == null) { res.sendRedirect(req.getContextPath() + "/login"); return; }
        req.setAttribute("notificaciones", notifDAO.listarTodas(usuario.getIdUsuario()));
        req.getRequestDispatcher("/jsp/comun/notificaciones.jsp").forward(req, res);
    }

    private int parsearInt(String val, int defecto) {
        try { return val != null ? Integer.parseInt(val) : defecto; }
        catch (NumberFormatException e) { return defecto; }
    }
}
