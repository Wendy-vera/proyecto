package controlador;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

/**
 * Nirami — Servlet para ruta /acceso-denegado.
 */
@WebServlet("/acceso-denegado")
public class AccesoDenegadoServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        res.setStatus(HttpServletResponse.SC_FORBIDDEN);
        req.getRequestDispatcher("/jsp/comun/403.jsp").forward(req, res);
    }
}
