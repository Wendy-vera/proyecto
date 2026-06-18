package controlador;

import dao.*;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import modelo.Producto;
import util.ArchivoUtil;
import util.SesionUtil;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.SQLException;

/**
 * Nirami — Controlador de edición de productos desde el panel Admin.
 * GET  /admin/productos/editar?id=X  → formulario
 * POST /admin/productos/editar       → guardar cambios
 */
@WebServlet("/admin/productos/editar")
@MultipartConfig(maxFileSize = 5_000_000)
public class AdminProductoEditServlet extends HttpServlet {

    private final ProductoDAO  productoDAO  = new ProductoDAO();
    private final CategoriaDAO categoriaDAO = new CategoriaDAO();
    private final NotificacionDAO notifDAO  = new NotificacionDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        try {
            if (!SesionUtil.requerirRol(req, res, "ADMIN")) return;
        } catch (Exception e) { throw new ServletException(e); }

        try {
            int idProducto = Integer.parseInt(req.getParameter("id"));
            Producto prod  = productoDAO.buscarPorId(idProducto);
            if (prod == null) { res.sendRedirect(req.getContextPath() + "/admin/productos"); return; }

            req.setAttribute("producto",   prod);
            req.setAttribute("categorias", categoriaDAO.listarTodas());
            req.getRequestDispatcher("/jsp/admin/productoFormAdmin.jsp").forward(req, res);
        } catch (NumberFormatException e) {
            res.sendRedirect(req.getContextPath() + "/admin/productos");
        } catch (SQLException e) {
            getServletContext().log("Error GET admin editar producto", e);
            req.setAttribute("error", "Error al cargar el producto.");
            req.getRequestDispatcher("/jsp/comun/error.jsp").forward(req, res);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        try {
            if (!SesionUtil.requerirRol(req, res, "ADMIN")) return;
        } catch (Exception e) { throw new ServletException(e); }

        try {
            int    idProducto  = Integer.parseInt(req.getParameter("idProducto"));
            String nombre      = req.getParameter("nombre");
            String descripcion = req.getParameter("descripcion");
            int    stock       = Integer.parseInt(req.getParameter("stock"));
            int    idCategoria = Integer.parseInt(req.getParameter("idCategoria"));
            String estado      = req.getParameter("estado");
            BigDecimal precio  = new BigDecimal(req.getParameter("precio"));

            Producto p = new Producto();
            p.setIdProducto(idProducto);
            p.setNombre(nombre);
            p.setDescripcion(descripcion);
            p.setPrecio(precio);
            p.setStock(stock);
            p.setIdCategoria(idCategoria);

            productoDAO.editarAdmin(p);
            productoDAO.cambiarEstado(idProducto, estado);

            // Nueva imagen si se subió
            Part imgPart = req.getPart("imagen");
            if (imgPart != null && imgPart.getSize() > 0) {
                String uploads = getServletContext().getRealPath("/uploads");
                String ruta = ArchivoUtil.guardar(imgPart, uploads, "productos");
                productoDAO.agregarImagen(idProducto, ruta, true);
            }

            int adminId = SesionUtil.getUsuario(req).getIdUsuario();
            notifDAO.info(adminId, "Producto #" + idProducto + " actualizado.");
            res.sendRedirect(req.getContextPath() + "/admin/productos?msg=ok");

        } catch (Exception e) {
            getServletContext().log("Error POST admin editar producto", e);
            req.setAttribute("error", "Error al guardar el producto: " + e.getMessage());
            try {
                req.setAttribute("categorias", categoriaDAO.listarTodas());
            } catch (SQLException ex) { /* ignore */ }
            req.getRequestDispatcher("/jsp/admin/productoFormAdmin.jsp").forward(req, res);
        }
    }
}
