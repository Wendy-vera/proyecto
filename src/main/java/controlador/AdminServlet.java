package controlador;

import dao.*;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import modelo.Categoria;
import modelo.Producto;
import util.ArchivoUtil;
import util.SesionUtil;

import java.io.IOException;
import java.sql.SQLException;

/**
 * Nirami — Controlador del Panel Administrador.
 * Rutas base: /admin/*
 */
@WebServlet("/admin/*")
@MultipartConfig(maxFileSize = 5_000_000)   // 5 MB por imagen
public class AdminServlet extends HttpServlet {

    private final UsuarioDAO    usuarioDAO    = new UsuarioDAO();
    private final ProductoDAO   productoDAO   = new ProductoDAO();
    private final CategoriaDAO  categoriaDAO  = new CategoriaDAO();
    private final OrdenDAO      ordenDAO      = new OrdenDAO();
    private final RevisionDAO   revisionDAO   = new RevisionDAO();
    private final NotificacionDAO notifDAO    = new NotificacionDAO();

    // ── GET ──────────────────────────────────────────────────

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        try {
            if (!SesionUtil.requerirRol(req, res, "ADMIN")) return;
        } catch (Exception e) { throw new ServletException(e); }

        String info = req.getPathInfo();       // ej. "/dashboard", "/productos"
        if (info == null) info = "/dashboard";

        try {
            switch (info) {
                case "/dashboard"            -> mostrarDashboard(req, res);
                case "/productos"            -> listarProductos(req, res);
                case "/productos/pendientes" -> listarPendientes(req, res);
                case "/productos/editar"     -> mostrarFormEditarProducto(req, res);
                case "/categorias"           -> listarCategorias(req, res);
                case "/categorias/nueva"     -> req.getRequestDispatcher("/jsp/admin/categoriaForm.jsp").forward(req, res);
                case "/categorias/editar"    -> editarCategoria(req, res);
                case "/vendedores"           -> listarVendedores(req, res);
                case "/clientes"             -> listarClientes(req, res);
                case "/ordenes"              -> listarOrdenes(req, res);
                default                      -> res.sendError(404);
            }
        } catch (SQLException e) {
            getServletContext().log("Error en AdminServlet GET", e);
            req.setAttribute("error", "Error al cargar datos.");
            req.getRequestDispatcher("/jsp/comun/error.jsp").forward(req, res);
        }
    }

    // ── POST ─────────────────────────────────────────────────

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        try {
            if (!SesionUtil.requerirRol(req, res, "ADMIN")) return;
        } catch (Exception e) { throw new ServletException(e); }

        String info = req.getPathInfo();
        if (info == null) info = "";

        try {
            switch (info) {
                case "/categorias/guardar"   -> guardarCategoria(req, res);
                case "/categorias/estado"    -> cambiarEstadoCategoria(req, res);
                case "/categorias/eliminar"  -> eliminarCategoria(req, res);
                case "/productos/revisar"    -> revisarProducto(req, res);
                case "/productos/guardar"    -> editarProductoAdmin(req, res);
                case "/productos/eliminar"   -> eliminarProducto(req, res);
                case "/productos/editarAdmin"-> editarProductoAdmin(req, res);
                case "/usuarios/estado"      -> cambiarEstadoUsuario(req, res);
                default                      -> res.sendError(404);
            }
        } catch (SQLException e) {
            getServletContext().log("Error en AdminServlet POST", e);
            req.setAttribute("error", "Error al procesar la solicitud.");
            req.getRequestDispatcher("/jsp/comun/error.jsp").forward(req, res);
        }
    }

    // ── Dashboard ─────────────────────────────────────────────

    private void mostrarDashboard(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, ServletException, IOException {
        req.setAttribute("totalVendedores", usuarioDAO.listarPorRol("VENDEDOR", null, null).size());
        req.setAttribute("totalClientes",   usuarioDAO.listarPorRol("CLIENTE", null, null).size());
        req.setAttribute("pendientes",      productoDAO.listarAdmin(0, "PENDIENTE", null));
        req.setAttribute("ordenesRecientes",ordenDAO.listarAdmin(null, null, null));
        req.getRequestDispatcher("/jsp/admin/dashboard.jsp").forward(req, res);
    }

    // ── Productos ─────────────────────────────────────────────

    private void listarProductos(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, ServletException, IOException {
        int    cat      = parsearInt(req.getParameter("cat"), 0);
        String estado   = req.getParameter("estado");
        String busqueda = req.getParameter("q");
        req.setAttribute("productos",  productoDAO.listarAdmin(cat, estado, busqueda));
        req.setAttribute("categorias", categoriaDAO.listarTodas());
        req.getRequestDispatcher("/jsp/admin/productos.jsp").forward(req, res);
    }

    private void listarPendientes(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, ServletException, IOException {
        req.setAttribute("productos", productoDAO.listarAdmin(0, "PENDIENTE", null));
        req.getRequestDispatcher("/jsp/admin/productosPendientes.jsp").forward(req, res);
    }

    private void revisarProducto(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, IOException {
        int    idProducto  = parsearInt(req.getParameter("idProducto"), 0);
        int    idModerador = SesionUtil.getUsuario(req).getIdUsuario();
        String accion      = req.getParameter("accion");      // APROBADO | RECHAZADO
        String observacion = req.getParameter("observacion");

        Producto prod = productoDAO.buscarPorId(idProducto);
        if (prod == null) { res.sendRedirect(req.getContextPath() + "/admin/productos/pendientes"); return; }

        productoDAO.cambiarEstado(idProducto, accion);
        revisionDAO.registrar(idProducto, idModerador, accion, observacion);

        String msgVendedor = "APROBADO".equals(accion)
            ? "✅ Tu producto \"" + prod.getNombre() + "\" fue aprobado y ya está visible en la tienda."
            : "❌ Tu producto \"" + prod.getNombre() + "\" fue rechazado. Motivo: " + observacion;
        // Notificación al vendedor requiere buscar id en orden_detalle (id_vendedor removido de productos)
        // notifDAO.info(prod.getIdVendedor(), msgVendedor);

        res.sendRedirect(req.getContextPath() + "/admin/productos/pendientes?msg=ok");
    }

    private void eliminarProducto(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, IOException {
        int idProducto = parsearInt(req.getParameter("idProducto"), 0);
        productoDAO.eliminar(idProducto);
        res.sendRedirect(req.getContextPath() + "/admin/productos?msg=eliminado");
    }

    private void mostrarFormEditarProducto(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, ServletException, IOException {
        int idProducto = parsearInt(req.getParameter("id"), 0);
        modelo.Producto prod = productoDAO.buscarPorId(idProducto);
        if (prod == null) { res.sendError(404); return; }
        req.setAttribute("producto",   prod);
        req.setAttribute("categorias", categoriaDAO.listarTodas());
        req.getRequestDispatcher("/jsp/admin/productoFormAdmin.jsp").forward(req, res);
    }

    private void editarProductoAdmin(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, IOException, ServletException {
        int    idProducto = parsearInt(req.getParameter("idProducto"), 0);
        String nombre      = req.getParameter("nombre");
        String descripcion = req.getParameter("descripcion");
        int    stock       = parsearInt(req.getParameter("stock"), 0);
        int    idCategoria = parsearInt(req.getParameter("idCategoria"), 0);
        String estadoProd  = req.getParameter("estadoProducto");
        java.math.BigDecimal precio;
        try {
            precio = new java.math.BigDecimal(req.getParameter("precio"));
        } catch (Exception e) {
            req.setAttribute("error", "Precio inválido.");
            req.setAttribute("categorias", categoriaDAO.listarTodas());
            req.setAttribute("producto", productoDAO.buscarPorId(idProducto));
            req.getRequestDispatcher("/jsp/admin/productoFormAdmin.jsp").forward(req, res);
            return;
        }

        modelo.Producto p = new modelo.Producto();
        p.setIdProducto(idProducto);
        p.setNombre(nombre);
        p.setDescripcion(descripcion);
        p.setPrecio(precio);
        p.setStock(stock);
        p.setIdCategoria(idCategoria);
        productoDAO.editarAdmin(p);

        // Cambiar estado si se indicó
        if (estadoProd != null && !estadoProd.isBlank()) {
            productoDAO.cambiarEstado(idProducto, estadoProd);
        }

        // Guardar imagen si se subió
        try {
            jakarta.servlet.http.Part imgPart = req.getPart("imagen");
            if (imgPart != null && imgPart.getSize() > 0) {
                String uploads = getServletContext().getRealPath("/uploads");
                String ruta = util.ArchivoUtil.guardar(imgPart, uploads, "productos");
                productoDAO.agregarImagen(idProducto, ruta, true);
            }
        } catch (IllegalArgumentException ex) { /* ignorar error de imagen opcional */ }

        int adminId = util.SesionUtil.getUsuario(req).getIdUsuario();
        notifDAO.info(adminId, "Producto #" + idProducto + " actualizado por el administrador.");
        res.sendRedirect(req.getContextPath() + "/admin/productos?msg=ok");
    }

    // ── Categorías ────────────────────────────────────────────

    private void listarCategorias(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, ServletException, IOException {
        req.setAttribute("categorias", categoriaDAO.listarTodas());
        req.getRequestDispatcher("/jsp/admin/categorias.jsp").forward(req, res);
    }

    private void editarCategoria(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, ServletException, IOException {
        int id = parsearInt(req.getParameter("id"), 0);
        req.setAttribute("categoria", categoriaDAO.buscarPorId(id));
        req.getRequestDispatcher("/jsp/admin/categoriaForm.jsp").forward(req, res);
    }

    private void guardarCategoria(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, IOException, ServletException {
        String nombre      = req.getParameter("nombre");
        String descripcion = req.getParameter("descripcion");
        int    idCat       = parsearInt(req.getParameter("idCategoria"), 0);

        String rutaImagen = null;
        try {
            Part imgPart = req.getPart("imagen");
            if (imgPart != null && imgPart.getSize() > 0) {
                String uploads = getServletContext().getRealPath("/uploads");
                rutaImagen = ArchivoUtil.guardar(imgPart, uploads, "categorias");
            }
        } catch (IllegalArgumentException e) {
            req.setAttribute("error", e.getMessage());
            req.getRequestDispatcher("/jsp/admin/categoriaForm.jsp").forward(req, res);
            return;
        }

        Categoria c = new Categoria();
        c.setNombre(nombre);
        c.setDescripcion(descripcion);
        c.setImagen(rutaImagen);
        c.setIdCategoria(idCat);

        int adminId = SesionUtil.getUsuario(req).getIdUsuario();
        if (idCat == 0) {
            int id = categoriaDAO.crear(c);
            if (id == -1) {
                req.setAttribute("error", "Ya existe una categoría con ese nombre.");
                req.getRequestDispatcher("/jsp/admin/categoriaForm.jsp").forward(req, res);
                return;
            }
            notifDAO.exito(adminId, "Categoría \"" + nombre + "\" creada correctamente.");
        } else {
            categoriaDAO.editar(c);
            notifDAO.info(adminId, "Categoría \"" + nombre + "\" actualizada.");
        }
        res.sendRedirect(req.getContextPath() + "/admin/categorias?msg=ok");
    }

    private void cambiarEstadoCategoria(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, IOException {
        int    id     = parsearInt(req.getParameter("id"), 0);
        String estado = req.getParameter("estado");
        categoriaDAO.cambiarEstado(id, estado);
        res.sendRedirect(req.getContextPath() + "/admin/categorias?msg=ok");
    }

    private void eliminarCategoria(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, IOException {
        int id = parsearInt(req.getParameter("id"), 0);
        int resultado = categoriaDAO.eliminar(id);
        String msg = resultado == 0 ? "eliminado" : "tiene_productos";
        res.sendRedirect(req.getContextPath() + "/admin/categorias?msg=" + msg);
    }

    // ── Usuarios ──────────────────────────────────────────────

    private void listarVendedores(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, ServletException, IOException {
        String estado   = req.getParameter("estado");
        String busqueda = req.getParameter("q");
        req.setAttribute("usuarios", usuarioDAO.listarPorRol("VENDEDOR", estado, busqueda));
        req.setAttribute("rolVista", "VENDEDOR");
        req.getRequestDispatcher("/jsp/admin/usuarios.jsp").forward(req, res);
    }

    private void listarClientes(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, ServletException, IOException {
        String estado   = req.getParameter("estado");
        String busqueda = req.getParameter("q");
        req.setAttribute("usuarios", usuarioDAO.listarPorRol("CLIENTE", estado, busqueda));
        req.setAttribute("rolVista", "CLIENTE");
        req.getRequestDispatcher("/jsp/admin/usuarios.jsp").forward(req, res);
    }

    private void cambiarEstadoUsuario(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, IOException {
        int    id     = parsearInt(req.getParameter("id"), 0);
        String estado = req.getParameter("estado");
        String redir  = req.getParameter("redir");
        usuarioDAO.cambiarEstado(id, estado);
        notifDAO.advertencia(id, "El estado de tu cuenta fue actualizado a: " + estado);
        res.sendRedirect(req.getContextPath() + "/admin/" + (redir != null ? redir : "vendedores"));
    }

    // ── Órdenes ───────────────────────────────────────────────

    private void listarOrdenes(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, ServletException, IOException {
        String estado     = req.getParameter("estado");
        String desde      = req.getParameter("desde");
        String hasta      = req.getParameter("hasta");
        req.setAttribute("ordenes", ordenDAO.listarAdmin(estado, desde, hasta));
        req.getRequestDispatcher("/jsp/admin/ordenes.jsp").forward(req, res);
    }

    // ── Util ──────────────────────────────────────────────────

    private int parsearInt(String val, int defecto) {
        try { return val != null ? Integer.parseInt(val) : defecto; }
        catch (NumberFormatException e) { return defecto; }
    }
}
