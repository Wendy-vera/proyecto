package controlador;

import dao.*;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import modelo.*;
import util.ArchivoUtil;
import util.SesionUtil;

import java.io.IOException;
import java.sql.SQLException;

/**
 * Nirami — Controlador del área Cliente (perfil, favoritos, carrito, compra, historial).
 * Rutas base: /cliente/*
 */
@WebServlet("/cliente/*")
@MultipartConfig(maxFileSize = 3_000_000)
public class ClienteServlet extends HttpServlet {

    private final UsuarioDAO    usuarioDAO  = new UsuarioDAO();
    private final FavoritoDAO   favoritoDAO = new FavoritoDAO();
    private final CarritoDAO    carritoDAO  = new CarritoDAO();
    private final OrdenDAO      ordenDAO    = new OrdenDAO();
    private final ProductoDAO   productoDAO = new ProductoDAO();
    private final CategoriaDAO  catDAO      = new CategoriaDAO();
    private final HistorialDAO  histDAO     = new HistorialDAO();
    private final NotificacionDAO notifDAO  = new NotificacionDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        try {
            if (!SesionUtil.requerirRol(req, res, "CLIENTE")) return;
        } catch (Exception e) { throw new ServletException(e); }

        String info = req.getPathInfo();
        if (info == null) info = "/perfil";

        try {
            switch (info) {
                case "/perfil"            -> mostrarPerfil(req, res);
                case "/favoritos"         -> listarFavoritos(req, res);
                case "/carrito"           -> mostrarCarrito(req, res);
                case "/recientes"         -> mostrarRecientes(req, res);
                case "/compras"           -> historialCompras(req, res);
                case "/checkout"          -> mostrarCheckout(req, res);
                default                   -> res.sendError(404);
            }
        } catch (SQLException e) {
            getServletContext().log("Error en ClienteServlet GET", e);
            req.setAttribute("error", "Error al cargar datos.");
            req.getRequestDispatcher("/jsp/comun/error.jsp").forward(req, res);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        try {
            if (!SesionUtil.requerirRol(req, res, "CLIENTE")) return;
        } catch (Exception e) { throw new ServletException(e); }

        String info = req.getPathInfo();
        if (info == null) info = "";

        try {
            switch (info) {
                case "/perfil/actualizar"  -> actualizarPerfil(req, res);
                case "/favoritos/toggle"   -> toggleFavorito(req, res);
                case "/carrito/agregar"    -> agregarCarrito(req, res);
                case "/carrito/actualizar" -> actualizarCarrito(req, res);
                case "/carrito/quitar"     -> quitarCarrito(req, res);
                case "/comprar"            -> procesarCompra(req, res);
                default                    -> res.sendError(404);
            }
        } catch (SQLException e) {
            getServletContext().log("Error en ClienteServlet POST", e);
            req.setAttribute("error", "Error al procesar solicitud.");
            req.getRequestDispatcher("/jsp/comun/error.jsp").forward(req, res);
        }
    }

    // ── Perfil ────────────────────────────────────────────────

    private void mostrarPerfil(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, ServletException, IOException {
        int id = SesionUtil.getUsuario(req).getIdUsuario();
        req.setAttribute("perfil", usuarioDAO.buscarPorId(id));
        req.getRequestDispatcher("/jsp/cliente/perfil.jsp").forward(req, res);
    }

    private void actualizarPerfil(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, IOException, ServletException {
        int    id       = SesionUtil.getUsuario(req).getIdUsuario();
        String nombre   = req.getParameter("nombre");
        String telefono = req.getParameter("telefono");
        String rutaFoto = null;
        try {
            Part fotoPart = req.getPart("foto");
            if (fotoPart != null && fotoPart.getSize() > 0) {
                String uploads = getServletContext().getRealPath("/uploads");
                rutaFoto = ArchivoUtil.guardar(fotoPart, uploads, "perfiles");
            }
        } catch (IllegalArgumentException e) {
            req.setAttribute("error", e.getMessage());
            mostrarPerfil(req, res);
            return;
        }
        usuarioDAO.actualizarPerfil(id, nombre, telefono, rutaFoto);
        Usuario actualizado = usuarioDAO.buscarPorId(id);
        SesionUtil.iniciarSesion(req, actualizado);
        notifDAO.info(id, "Perfil actualizado correctamente.");
        res.sendRedirect(req.getContextPath() + "/cliente/perfil?msg=ok");
    }

    // ── Favoritos ─────────────────────────────────────────────

    private void listarFavoritos(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, ServletException, IOException {
        int id = SesionUtil.getUsuario(req).getIdUsuario();
        req.setAttribute("favoritos", favoritoDAO.listarFavoritos(id));
        req.getRequestDispatcher("/jsp/cliente/favoritos.jsp").forward(req, res);
    }

    private void toggleFavorito(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, IOException {
        int idUsuario  = SesionUtil.getUsuario(req).getIdUsuario();
        int idProducto = parsearInt(req.getParameter("idProducto"), 0);
        boolean esFav  = favoritoDAO.esFavorito(idUsuario, idProducto);
        if (esFav) favoritoDAO.quitar(idUsuario, idProducto);
        else       favoritoDAO.agregar(idUsuario, idProducto);
        // Respuesta JSON ligera para fetch/AJAX
        res.setContentType("application/json");
        res.getWriter().write("{\"favorito\":" + !esFav + "}");
    }

    // ── Carrito ───────────────────────────────────────────────

    private void mostrarCarrito(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, ServletException, IOException {
        int id = SesionUtil.getUsuario(req).getIdUsuario();
        req.setAttribute("items", carritoDAO.listar(id));
        req.getRequestDispatcher("/jsp/cliente/carrito.jsp").forward(req, res);
    }

    private void agregarCarrito(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, IOException {
        int idUsuario  = SesionUtil.getUsuario(req).getIdUsuario();
        int idProducto = parsearInt(req.getParameter("idProducto"), 0);
        int cantidad   = parsearInt(req.getParameter("cantidad"), 1);
        carritoDAO.agregar(idUsuario, idProducto, cantidad);
        notifDAO.exito(idUsuario, "Producto añadido al carrito.");
        String redir = req.getParameter("redir");
        res.sendRedirect(redir != null ? redir : req.getContextPath() + "/cliente/carrito");
    }

    private void actualizarCarrito(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, IOException {
        int idUsuario  = SesionUtil.getUsuario(req).getIdUsuario();
        int idProducto = parsearInt(req.getParameter("idProducto"), 0);
        int cantidad   = parsearInt(req.getParameter("cantidad"), 1);
        if (cantidad <= 0) carritoDAO.eliminar(idUsuario, idProducto);
        else               carritoDAO.actualizar(idUsuario, idProducto, cantidad);
        res.sendRedirect(req.getContextPath() + "/cliente/carrito");
    }

    private void quitarCarrito(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, IOException {
        int idUsuario  = SesionUtil.getUsuario(req).getIdUsuario();
        int idProducto = parsearInt(req.getParameter("idProducto"), 0);
        carritoDAO.eliminar(idUsuario, idProducto);
        res.sendRedirect(req.getContextPath() + "/cliente/carrito");
    }

    // ── Checkout y compra ─────────────────────────────────────

    private void mostrarCheckout(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, ServletException, IOException {
        int id = SesionUtil.getUsuario(req).getIdUsuario();
        var items = carritoDAO.listar(id);
        if (items.isEmpty()) {
            res.sendRedirect(req.getContextPath() + "/cliente/carrito?msg=vacio");
            return;
        }
        req.setAttribute("items", items);
        req.getRequestDispatcher("/jsp/cliente/checkout.jsp").forward(req, res);
    }

    private void procesarCompra(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, IOException {
        int idCliente = SesionUtil.getUsuario(req).getIdUsuario();
        var items     = carritoDAO.listar(idCliente);
        if (items.isEmpty()) { res.sendRedirect(req.getContextPath() + "/cliente/carrito"); return; }

        // Construir orden
        java.math.BigDecimal subtotal = java.math.BigDecimal.ZERO;
        for (var item : items) subtotal = subtotal.add(item.getSubtotal());
        java.math.BigDecimal iva   = subtotal.multiply(new java.math.BigDecimal("0.19"))
                                             .setScale(2, java.math.RoundingMode.HALF_UP);
        java.math.BigDecimal total = subtotal.add(iva);

        Orden orden = new Orden();
        orden.setIdCliente(idCliente);
        orden.setSubtotal(subtotal);
        orden.setIva(iva);
        orden.setTotal(total);

        java.util.List<OrdenDetalle> detalles = new java.util.ArrayList<>();
        for (var item : items) {
            OrdenDetalle d = new OrdenDetalle();
            d.setIdProducto(item.getProducto().getIdProducto());
            // Obtiene el id del vendedor desde la tabla vendedor_productos
            int idVend = productoDAO.obtenerIdVendedor(item.getProducto().getIdProducto());
            d.setIdVendedor(idVend);
            d.setCantidad(item.getCantidad());
            d.setPrecioUnitario(item.getProducto().getPrecio());
            d.setSubtotalLinea(item.getSubtotal());
            detalles.add(d);
        }
        orden.setDetalles(detalles);

        int idOrden = ordenDAO.registrarOrden(orden);
        if (idOrden > 0) {
            carritoDAO.vaciar(idCliente);
            notifDAO.exito(idCliente, "¡Compra realizada con éxito! Orden #" + idOrden);
            res.sendRedirect(req.getContextPath() + "/cliente/compras?orden=" + idOrden);
        } else {
            res.sendRedirect(req.getContextPath() + "/cliente/checkout?error=fallo");
        }
    }

    // ── Historial ─────────────────────────────────────────────

    private void historialCompras(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, ServletException, IOException {
        int id = SesionUtil.getUsuario(req).getIdUsuario();
        req.setAttribute("ordenes", ordenDAO.listarPorCliente(id));
        // Si viene de una compra recién hecha, cargar esa orden
        String idOrdenStr = req.getParameter("orden");
        if (idOrdenStr != null) {
            Orden ordenActual = ordenDAO.buscarPorId(parsearInt(idOrdenStr, 0));
            req.setAttribute("ordenActual", ordenActual);
        }
        req.getRequestDispatcher("/jsp/cliente/compras.jsp").forward(req, res);
    }

    private void mostrarRecientes(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, ServletException, IOException {
        int id = SesionUtil.getUsuario(req).getIdUsuario();
        req.setAttribute("recientes", new HistorialDAO().listar(id));
        req.getRequestDispatcher("/jsp/cliente/recientes.jsp").forward(req, res);
    }

    private int parsearInt(String val, int defecto) {
        try { return val != null ? Integer.parseInt(val) : defecto; }
        catch (NumberFormatException e) { return defecto; }
    }
}
