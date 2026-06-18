package controlador;

import dao.NotificacionDAO;
import dao.UsuarioDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import modelo.Usuario;
import util.PasswordUtil;
import util.SesionUtil;

import java.io.IOException;
import java.sql.SQLException;

/**
 * Nirami — Controlador de Autenticación.
 * Rutas: /login  /registro  /logout
 */
@WebServlet(urlPatterns = {"/login", "/registro", "/logout"})
public class AuthServlet extends HttpServlet {

    private final UsuarioDAO usuarioDAO = new UsuarioDAO();
    private final NotificacionDAO notifDAO = new NotificacionDAO();

    // ── GET ──────────────────────────────────────────────────

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        String path = req.getServletPath();

        if ("/logout".equals(path)) {
            SesionUtil.cerrarSesion(req);
            res.sendRedirect(req.getContextPath() + "/login?msg=logout");
            return;
        }

        // Si ya está logueado, redirigir al panel correspondiente
        if (SesionUtil.estaAutenticado(req)) {
            redirigirPorRol(req, res);
            return;
        }

        String jsp = "/login".equals(path)
            ? "/jsp/comun/login.jsp"
            : "/jsp/comun/registro.jsp";

        req.getRequestDispatcher(jsp).forward(req, res);
    }

    // ── POST ─────────────────────────────────────────────────

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String path = req.getServletPath();

        if ("/login".equals(path)) {
            procesarLogin(req, res);
        } else if ("/registro".equals(path)) {
            procesarRegistro(req, res);
        }
    }

    // ── Login ─────────────────────────────────────────────────

    private void procesarLogin(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        String correo     = req.getParameter("correo");
        String contrasena = req.getParameter("contrasena");

        if (correo == null || correo.isBlank() || contrasena == null || contrasena.isBlank()) {
            setError(req, "Completa todos los campos.");
            req.getRequestDispatcher("/jsp/comun/login.jsp").forward(req, res);
            return;
        }

        try {
            Usuario usuario = usuarioDAO.buscarPorCorreo(correo.trim());

            if (usuario == null) {
                setError(req, "Correo o contraseña incorrectos.");
                req.getRequestDispatcher("/jsp/comun/login.jsp").forward(req, res);
                return;
            }

            if ("BLOQUEADO".equals(usuario.getEstado())) {
                setError(req, "Tu cuenta ha sido bloqueada. Contacta al administrador.");
                req.getRequestDispatcher("/jsp/comun/login.jsp").forward(req, res);
                return;
            }

            if ("SUSPENDIDO".equals(usuario.getEstado())) {
                setError(req, "Tu cuenta está suspendida temporalmente.");
                req.getRequestDispatcher("/jsp/comun/login.jsp").forward(req, res);
                return;
            }

            if (!PasswordUtil.verificar(contrasena, usuario.getContrasenaHash())) {
                usuarioDAO.registrarIntentoFallido(usuario.getIdUsuario());
                setError(req, "Correo o contraseña incorrectos.");
                req.getRequestDispatcher("/jsp/comun/login.jsp").forward(req, res);
                return;
            }

            // Login exitoso
            usuarioDAO.registrarLoginExitoso(usuario.getIdUsuario());
            SesionUtil.iniciarSesion(req, usuario);
            redirigirPorRol(req, res);

        } catch (SQLException e) {
            getServletContext().log("Error en login", e);
            setError(req, "Error interno. Intenta de nuevo.");
            req.getRequestDispatcher("/jsp/comun/login.jsp").forward(req, res);
        }
    }

    // ── Registro ──────────────────────────────────────────────

    private void procesarRegistro(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        String nombre            = req.getParameter("nombre");
        String correo            = req.getParameter("correo");
        String telefono          = req.getParameter("telefono");
        String contrasena        = req.getParameter("contrasena");
        String confirmar         = req.getParameter("confirmar");
        String rolStr            = req.getParameter("rol"); // "2"=VENDEDOR "3"=CLIENTE

        // Validaciones básicas
        if (nombre == null || nombre.isBlank() || correo == null || correo.isBlank()
                || contrasena == null || contrasena.isBlank()) {
            setError(req, "Completa todos los campos obligatorios.");
            req.getRequestDispatcher("/jsp/comun/registro.jsp").forward(req, res);
            return;
        }

        if (!contrasena.equals(confirmar)) {
            setError(req, "Las contraseñas no coinciden.");
            req.getRequestDispatcher("/jsp/comun/registro.jsp").forward(req, res);
            return;
        }

        String errorPass = PasswordUtil.validarPolitica(contrasena);
        if (errorPass != null) {
            setError(req, errorPass);
            req.getRequestDispatcher("/jsp/comun/registro.jsp").forward(req, res);
            return;
        }

        int idRol;
        try {
            idRol = Integer.parseInt(rolStr);
            if (idRol != 2 && idRol != 3) throw new NumberFormatException();
        } catch (NumberFormatException e) {
            setError(req, "Rol inválido.");
            req.getRequestDispatcher("/jsp/comun/registro.jsp").forward(req, res);
            return;
        }

        try {
            Usuario u = new Usuario();
            u.setNombre(nombre.trim());
            u.setCorreo(correo.trim().toLowerCase());
            u.setTelefono(telefono);
            u.setContrasenaHash(PasswordUtil.hashear(contrasena));
            u.setIdRol(idRol);

            int id = usuarioDAO.registrar(u);
            if (id == -1) {
                setError(req, "El correo ya está registrado.");
                req.getRequestDispatcher("/jsp/comun/registro.jsp").forward(req, res);
                return;
            }

            notifDAO.exito(id, "¡Bienvenido a Nirami! Tu cuenta fue creada exitosamente.");
            res.sendRedirect(req.getContextPath() + "/login?msg=registro_ok");

        } catch (SQLException e) {
            getServletContext().log("Error en registro", e);
            setError(req, "Error interno. Intenta de nuevo.");
            req.getRequestDispatcher("/jsp/comun/registro.jsp").forward(req, res);
        }
    }

    // ── Helpers ───────────────────────────────────────────────

    private void redirigirPorRol(HttpServletRequest req, HttpServletResponse res)
            throws IOException {
        Usuario u = SesionUtil.getUsuario(req);
        String ctx = req.getContextPath();
        switch (u.getRol()) {
            case "ADMIN"    -> res.sendRedirect(ctx + "/admin/dashboard");
            case "VENDEDOR" -> res.sendRedirect(ctx + "/vendedor/dashboard");
            default         -> res.sendRedirect(ctx + "/tienda");
        }
    }

    private void setError(HttpServletRequest req, String msg) {
        req.setAttribute("error", msg);
    }
}
