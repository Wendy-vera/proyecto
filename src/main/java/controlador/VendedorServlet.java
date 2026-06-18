package controlador;

import dao.*;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import modelo.Producto;
import modelo.Usuario;
import util.ArchivoUtil;
import util.SesionUtil;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.SQLException;
import java.util.List;

/**
 * Nirami — Controlador del Panel Vendedor.
 * Rutas base: /vendedor/*
 */
@WebServlet("/vendedor/*")
@MultipartConfig(maxFileSize = 5_000_000)
public class VendedorServlet extends HttpServlet {

    private final ProductoDAO      productoDAO   = new ProductoDAO();
    private final CategoriaDAO     categoriaDAO  = new CategoriaDAO();
    private final OrdenDAO         ordenDAO      = new OrdenDAO();
    private final PagoVendedorDAO  pagoDAO       = new PagoVendedorDAO();
    private final NotificacionDAO  notifDAO      = new NotificacionDAO();
    private final UsuarioDAO       usuarioDAO    = new UsuarioDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        try {
            if (!SesionUtil.requerirRol(req, res, "VENDEDOR")) return;
        } catch (Exception e) { throw new ServletException(e); }

        String info = req.getPathInfo();
        if (info == null) info = "/dashboard";

        try {
            switch (info) {
                case "/dashboard"        -> mostrarDashboard(req, res);
                case "/productos"        -> listarProductos(req, res);
                case "/productos/nuevo"  -> mostrarFormProducto(req, res, 0);
                case "/productos/editar" -> mostrarFormProducto(req, res,
                                               parsearInt(req.getParameter("id"), 0));
                case "/ventas"           -> listarVentas(req, res);
                case "/pagos"            -> listarPagos(req, res);
                case "/perfil"           -> mostrarPerfil(req, res);
                default                  -> res.sendError(404);
            }
        } catch (SQLException e) {
            getServletContext().log("Error en VendedorServlet GET", e);
            req.setAttribute("error", "Error al cargar datos.");
            req.getRequestDispatcher("/jsp/comun/error.jsp").forward(req, res);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        try {
            if (!SesionUtil.requerirRol(req, res, "VENDEDOR")) return;
        } catch (Exception e) { throw new ServletException(e); }

        String info = req.getPathInfo();
        if (info == null) info = "";

        try {
            switch (info) {
                case "/productos/guardar"  -> guardarProducto(req, res);
                case "/productos/eliminar" -> eliminarProducto(req, res);
                case "/perfil/actualizar"  -> actualizarPerfil(req, res);
                default                    -> res.sendError(404);
            }
        } catch (SQLException e) {
            getServletContext().log("Error en VendedorServlet POST", e);
            req.setAttribute("error", "Error al procesar solicitud.");
            req.getRequestDispatcher("/jsp/comun/error.jsp").forward(req, res);
        }
    }

    // ── Dashboard ─────────────────────────────────────────────

    private void mostrarDashboard(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, ServletException, IOException {
        int idVendedor = SesionUtil.getUsuario(req).getIdUsuario();
        List<Producto> misProductos = productoDAO.listarPorVendedor(idVendedor, null);
        long aprobados  = misProductos.stream().filter(Producto::isAprobado).count();
        long pendientes = misProductos.stream().filter(Producto::isPendiente).count();
        long rechazados = misProductos.stream().filter(Producto::isRechazado).count();

        req.setAttribute("totalProductos", misProductos.size());
        req.setAttribute("aprobados",  aprobados);
        req.setAttribute("pendientes", pendientes);
        req.setAttribute("rechazados", rechazados);
        req.setAttribute("ventasRecientes", ordenDAO.historialVendedor(idVendedor));
        req.setAttribute("totalPendiente",  pagoDAO.totalPendiente(idVendedor));
        req.getRequestDispatcher("/jsp/vendedor/dashboard.jsp").forward(req, res);
    }

    // ── Productos ─────────────────────────────────────────────

    private void listarProductos(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, ServletException, IOException {
        int    idVendedor = SesionUtil.getUsuario(req).getIdUsuario();
        String estado     = req.getParameter("estado");
        req.setAttribute("productos",  productoDAO.listarPorVendedor(idVendedor, estado));
        req.setAttribute("categorias", categoriaDAO.listarActivas());
        req.getRequestDispatcher("/jsp/vendedor/productos.jsp").forward(req, res);
    }

    private void mostrarFormProducto(HttpServletRequest req, HttpServletResponse res, int idProducto)
            throws SQLException, ServletException, IOException {
        req.setAttribute("categorias", categoriaDAO.listarActivas());
        if (idProducto > 0) {
            Producto prod = productoDAO.buscarPorId(idProducto);
            // Verificar que pertenezca al vendedor
            if (prod != null) {
                prod.setImagenes(productoDAO.listarImagenes(idProducto));
                req.setAttribute("producto", prod);
            }
        }
        req.getRequestDispatcher("/jsp/vendedor/productoForm.jsp").forward(req, res);
    }

    private void guardarProducto(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, IOException, ServletException {
        int    idVendedor  = SesionUtil.getUsuario(req).getIdUsuario();
        int    idProducto  = parsearInt(req.getParameter("idProducto"), 0);
        String nombre      = req.getParameter("nombre");
        String descripcion = req.getParameter("descripcion");
        int    stock       = parsearInt(req.getParameter("stock"), 0);
        int    idCategoria = parsearInt(req.getParameter("idCategoria"), 0);
        BigDecimal precio;

        try {
            precio = new BigDecimal(req.getParameter("precio"));
        } catch (Exception e) {
            req.setAttribute("error", "Precio inválido.");
            req.setAttribute("categorias", categoriaDAO.listarActivas());
            req.getRequestDispatcher("/jsp/vendedor/productoForm.jsp").forward(req, res);
            return;
        }

        Producto p = new Producto();
        p.setNombre(nombre);
        p.setDescripcion(descripcion);
        p.setPrecio(precio);
        p.setStock(stock);
        p.setIdCategoria(idCategoria);
        p.setIdProducto(idProducto);
        p.setIdVendedor(idVendedor);

        int idGuardado;
        if (idProducto == 0) {
            idGuardado = productoDAO.crear(p);
            notifDAO.exito(idVendedor, "Producto \"" + nombre + "\" creado y enviado a revisión.");
        } else {
            productoDAO.editar(p);
            idGuardado = idProducto;
            notifDAO.info(idVendedor, "Producto \"" + nombre + "\" actualizado y enviado a revisión.");
        }

        // Guardar imagen si se subió
        try {
            Part imgPart = req.getPart("imagen");
            if (imgPart != null && imgPart.getSize() > 0) {
                String uploads = getServletContext().getRealPath("/uploads");
                String ruta = ArchivoUtil.guardar(imgPart, uploads, "productos");
                productoDAO.agregarImagen(idGuardado, ruta, true);
            }
        } catch (IllegalArgumentException e) {
            req.setAttribute("error", e.getMessage());
        }

        res.sendRedirect(req.getContextPath() + "/vendedor/productos?msg=ok");
    }

    private void eliminarProducto(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, IOException {
        int idVendedor = SesionUtil.getUsuario(req).getIdUsuario();
        int idProducto = parsearInt(req.getParameter("idProducto"), 0);
        Producto p = productoDAO.buscarPorId(idProducto);
        if (p != null) {
            productoDAO.eliminar(idProducto);
            notifDAO.info(idVendedor, "Producto \"" + p.getNombre() + "\" eliminado.");
        }
        res.sendRedirect(req.getContextPath() + "/vendedor/productos?msg=eliminado");
    }

    // ── Ventas y pagos ────────────────────────────────────────

    private void listarVentas(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, ServletException, IOException {
        int idVendedor = SesionUtil.getUsuario(req).getIdUsuario();
        req.setAttribute("ventas", ordenDAO.historialVendedor(idVendedor));
        req.getRequestDispatcher("/jsp/vendedor/ventas.jsp").forward(req, res);
    }

    private void listarPagos(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, ServletException, IOException {
        int    idVendedor = SesionUtil.getUsuario(req).getIdUsuario();
        String estado     = req.getParameter("estado");
        req.setAttribute("pagos",          pagoDAO.listarPorVendedor(idVendedor, estado));
        req.setAttribute("totalPendiente", pagoDAO.totalPendiente(idVendedor));
        req.getRequestDispatcher("/jsp/vendedor/pagos.jsp").forward(req, res);
    }

    // ── Perfil ────────────────────────────────────────────────

    private void mostrarPerfil(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, ServletException, IOException {
        int id = SesionUtil.getUsuario(req).getIdUsuario();
        req.setAttribute("perfil", usuarioDAO.buscarPorId(id));
        req.getRequestDispatcher("/jsp/vendedor/perfil.jsp").forward(req, res);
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

        // Actualizar sesión
        Usuario actualizado = usuarioDAO.buscarPorId(id);
        SesionUtil.iniciarSesion(req, actualizado);
        notifDAO.info(id, "Tu perfil fue actualizado correctamente.");
        res.sendRedirect(req.getContextPath() + "/vendedor/perfil?msg=ok");
    }

    private int parsearInt(String val, int defecto) {
        try { return val != null ? Integer.parseInt(val) : defecto; }
        catch (NumberFormatException e) { return defecto; }
    }
}
