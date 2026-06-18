package util;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import modelo.Usuario;

/**
 * Nirami — Utilidad de sesión con soporte para múltiples logins simultáneos.
 *
 * Cada rol tiene su propio atributo de sesión:
 *   ADMIN    → "sesion_ADMIN"
 *   VENDEDOR → "sesion_VENDEDOR"
 *   CLIENTE  → "sesion_CLIENTE"
 *
 * Esto permite que distintos usuarios con distintos roles puedan estar
 * logueados al mismo tiempo en el mismo navegador (por ejemplo, durante
 * pruebas o demos con múltiples pestañas).
 */
public class SesionUtil {

    private static final String PREFIX = "sesion_";

    // ── Iniciar / cerrar sesión ───────────────────────────────

    /** Guarda el usuario en el slot de sesión correspondiente a su rol. */
    public static void iniciarSesion(HttpServletRequest req, Usuario usuario) {
        HttpSession session = req.getSession(true);
        session.setAttribute(attrPara(usuario.getRol()), usuario);
        session.setMaxInactiveInterval(60 * 30); // 30 minutos
    }

    /** Cierra solo la sesión del rol activo en la petición actual. */
    public static void cerrarSesion(HttpServletRequest req) {
        HttpSession session = req.getSession(false);
        if (session == null) return;
        // Cierra el usuario cuyo rol coincide con la ruta actual
        Usuario u = getUsuario(req);
        if (u != null) {
            session.removeAttribute(attrPara(u.getRol()));
        }
        // Si ya no queda ningún usuario logueado, destruye la sesión completa
        if (!hayAlguienLogueado(session)) {
            session.invalidate();
        }
    }

    /** Cierra todos los roles activos y destruye la sesión. */
    public static void cerrarSesionTotal(HttpServletRequest req) {
        HttpSession session = req.getSession(false);
        if (session != null) session.invalidate();
    }

    // ── Obtener usuario ───────────────────────────────────────

    /**
     * Devuelve el usuario autenticado para la ruta actual.
     * Prioridad: la ruta /admin/* devuelve ADMIN,
     *            /vendedor/* devuelve VENDEDOR,
     *            el resto devuelve CLIENTE (o el primer rol activo que exista).
     */
    public static Usuario getUsuario(HttpServletRequest req) {
        HttpSession session = req.getSession(false);
        if (session == null) return null;

        String path = req.getServletPath();
        if (path != null) {
            if (path.startsWith("/admin"))    return (Usuario) session.getAttribute(PREFIX + "ADMIN");
            if (path.startsWith("/vendedor")) return (Usuario) session.getAttribute(PREFIX + "VENDEDOR");
        }

        // Para rutas comunes (/tienda, /login, etc.) devolvemos cualquier usuario activo
        // en orden de prioridad: CLIENTE > VENDEDOR > ADMIN
        for (String rol : new String[]{"CLIENTE", "VENDEDOR", "ADMIN"}) {
            Usuario u = (Usuario) session.getAttribute(PREFIX + rol);
            if (u != null) return u;
        }
        return null;
    }

    /** Devuelve el usuario de un rol específico, o null si no está logueado. */
    public static Usuario getUsuarioPorRol(HttpServletRequest req, String rol) {
        HttpSession session = req.getSession(false);
        if (session == null) return null;
        return (Usuario) session.getAttribute(attrPara(rol));
    }

    // ── Verificaciones ────────────────────────────────────────

    public static boolean estaAutenticado(HttpServletRequest req) {
        return getUsuario(req) != null;
    }

    public static boolean tieneRol(HttpServletRequest req, String rol) {
        Usuario u = getUsuarioPorRol(req, rol);
        return u != null;
    }

    /**
     * Redirige al login si no está autenticado o no tiene el rol requerido.
     * Devuelve true si se permitió el acceso.
     */
    public static boolean requerirRol(HttpServletRequest req,
                                      HttpServletResponse res,
                                      String... rolesPermitidos)
            throws Exception {
        HttpSession session = req.getSession(false);
        if (session != null) {
            for (String rol : rolesPermitidos) {
                if (session.getAttribute(attrPara(rol)) != null) return true;
            }
        }
        // No tiene ninguno de los roles requeridos
        if (!estaAutenticado(req)) {
            res.sendRedirect(req.getContextPath() + "/login");
        } else {
            res.sendRedirect(req.getContextPath() + "/acceso-denegado");
        }
        return false;
    }

    // ── Helpers ───────────────────────────────────────────────

    private static String attrPara(String rol) {
        return PREFIX + (rol == null ? "DESCONOCIDO" : rol.toUpperCase());
    }

    private static boolean hayAlguienLogueado(HttpSession session) {
        for (String rol : new String[]{"ADMIN", "VENDEDOR", "CLIENTE"}) {
            if (session.getAttribute(PREFIX + rol) != null) return true;
        }
        return false;
    }
}
