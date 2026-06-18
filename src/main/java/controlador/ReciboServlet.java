package controlador;

import dao.NotificacionDAO;
import dao.OrdenDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import modelo.Orden;
import modelo.OrdenDetalle;
import util.SesionUtil;

import java.io.*;
import java.sql.SQLException;
import java.time.format.DateTimeFormatter;

/**
 * Nirami — Servlet para descarga de recibo de compra en HTML imprimible.
 * Ruta: /recibo?orden=ID
 *
 * Nota: Para generar PDF real en producción agregar la dependencia
 *       iText 7 o Flying Saucer e invocar desde aquí.
 *       Para el proyecto académico se genera HTML con estilos @media print.
 */
@WebServlet("/recibo")
public class ReciboServlet extends HttpServlet {

    private final OrdenDAO ordenDAO = new OrdenDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {

        var usuario = SesionUtil.getUsuario(req);
        if (usuario == null) { res.sendRedirect(req.getContextPath() + "/login"); return; }

        int idOrden = 0;
        try { idOrden = Integer.parseInt(req.getParameter("orden")); }
        catch (NumberFormatException ignored) {}

        if (idOrden == 0) { res.sendError(400); return; }

        Orden orden = null;
        try {
            orden = ordenDAO.buscarPorId(idOrden);
        } catch (SQLException e) {
            res.sendError(500); return;
        }

        // Verificar que la orden pertenezca al cliente (o sea admin)
        if (orden == null
            || (!"ADMIN".equals(usuario.getRol())
                && orden.getIdCliente() != usuario.getIdUsuario())) {
            res.sendError(403); return;
        }

        // Generar HTML imprimible
        res.setContentType("text/html;charset=UTF-8");
        PrintWriter out = res.getWriter();
        DateTimeFormatter fmt = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");

        out.println("<!DOCTYPE html><html lang='es'><head>");
        out.println("<meta charset='UTF-8'>");
        out.println("<title>Recibo Nirami #" + orden.getIdOrden() + "</title>");
        out.println("<link rel='preconnect' href='https://fonts.googleapis.com'>");
        out.println("<link href='https://fonts.googleapis.com/css2?family=Poppins:wght@400;600;700&display=swap' rel='stylesheet'>");
        out.println("<style>");
        out.println("*{box-sizing:border-box;margin:0;padding:0}");
        out.println("body{font-family:'Poppins',sans-serif;background:#F5F5F5;color:#303242;padding:2rem}");
        out.println(".recibo{max-width:700px;margin:auto;background:#fff;border-radius:12px;padding:2.5rem;box-shadow:0 4px 20px rgba(0,0,0,.08)}");
        out.println(".logo{font-size:2rem;font-weight:700;color:#F78F1E;letter-spacing:-1px}");
        out.println(".logo span{color:#303242}");
        out.println("h2{margin:1.5rem 0 .5rem;color:#4586FF;font-size:1rem;text-transform:uppercase;letter-spacing:.05em}");
        out.println("table{width:100%;border-collapse:collapse;margin:1rem 0}");
        out.println("th{background:#303242;color:#F5F5F5;padding:.6rem .8rem;text-align:left;font-size:.85rem}");
        out.println("td{padding:.6rem .8rem;border-bottom:1px solid #D5DAEB;font-size:.9rem}");
        out.println(".total-row{font-weight:600;background:#f9f9f9}");
        out.println(".badge{display:inline-block;padding:.2rem .7rem;border-radius:999px;font-size:.75rem;font-weight:600;background:#01ECD5;color:#303242}");
        out.println(".footer{margin-top:2rem;text-align:center;color:#aaa;font-size:.8rem}");
        out.println(".btn-print{display:block;width:100%;margin-top:1.5rem;padding:.8rem;background:#F78F1E;color:#fff;border:none;border-radius:8px;font-size:1rem;font-weight:600;cursor:pointer;font-family:inherit}");
        out.println("@media print{.btn-print{display:none}body{background:#fff;padding:0}.recibo{box-shadow:none}}");
        out.println("</style></head><body>");
        out.println("<div class='recibo'>");
        out.println("  <div class='logo'>nira<span>mi</span></div>");
        out.println("  <p style='color:#888;font-size:.85rem;margin-top:.2rem'>Artesanías colombianas hechas a mano</p>");
        out.println("  <hr style='margin:1.2rem 0;border:none;border-top:1px solid #D5DAEB'>");
        out.println("  <h2>Recibo de Compra</h2>");
        out.println("  <p><strong>Orden #:</strong> " + orden.getIdOrden() + "</p>");
        out.println("  <p><strong>Cliente:</strong> " + esc(orden.getClienteNombre()) + "</p>");
        out.println("  <p><strong>Fecha:</strong> " + (orden.getFechaOrden() != null ? orden.getFechaOrden().format(fmt) : "-") + "</p>");
        out.println("  <p><strong>Estado:</strong> <span class='badge'>" + orden.getEstado() + "</span></p>");

        out.println("  <h2>Productos</h2>");
        out.println("  <table><thead><tr><th>Producto</th><th>Vendedor</th><th>Cant.</th><th>P. Unit.</th><th>Subtotal</th></tr></thead><tbody>");
        if (orden.getDetalles() != null) {
            for (OrdenDetalle d : orden.getDetalles()) {
                out.println("<tr>");
                out.println("  <td>" + esc(d.getProductoNombre()) + "</td>");
                out.println("  <td>" + esc(d.getVendedorNombre()) + "</td>");
                out.println("  <td>" + d.getCantidad() + "</td>");
                out.printf("  <td>$%,.0f</td>%n", d.getPrecioUnitario());
                out.printf("  <td>$%,.0f</td>%n", d.getSubtotalLinea());
                out.println("</tr>");
            }
        }
        out.println("  </tbody></table>");

        out.println("  <table style='width:280px;margin-left:auto'>");
        out.printf("  <tr><td>Subtotal</td><td style='text-align:right'>$%,.0f</td></tr>%n", orden.getSubtotal());
        out.printf("  <tr><td>IVA (19%%)</td><td style='text-align:right'>$%,.0f</td></tr>%n", orden.getIva());
        out.printf("  <tr class='total-row'><td>TOTAL</td><td style='text-align:right'>$%,.0f</td></tr>%n", orden.getTotal());
        out.println("  </table>");

        out.println("  <div class='footer'>Gracias por apoyar el arte artesanal colombiano 🇨🇴<br>nirami.co</div>");
        out.println("  <button class='btn-print' onclick='window.print()'>🖨️ Imprimir / Guardar como PDF</button>");
        out.println("</div></body></html>");
    }

    private String esc(String s) {
        if (s == null) return "";
        return s.replace("&","&amp;").replace("<","&lt;").replace(">","&gt;");
    }
}
