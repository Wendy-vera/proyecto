package controlador.filtros;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.*;
import modelo.Usuario;
import util.SesionUtil;

import java.io.IOException;

/**
 * Nirami — Filtro de autenticación y autorización por rol.
 * Protege /admin/*, /vendedor/*, /cliente/*
 */
public class AuthFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest  req = (HttpServletRequest)  request;
        HttpServletResponse res = (HttpServletResponse) response;

        Usuario usuario = SesionUtil.getUsuario(req);
        String  path    = req.getRequestURI().substring(req.getContextPath().length());

        if (usuario == null) {
            res.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        // Verificar rol según ruta
        if (path.startsWith("/admin")    && !"ADMIN".equals(usuario.getRol())) {
            res.sendRedirect(req.getContextPath() + "/acceso-denegado");
            return;
        }
        if (path.startsWith("/vendedor") && !"VENDEDOR".equals(usuario.getRol())) {
            res.sendRedirect(req.getContextPath() + "/acceso-denegado");
            return;
        }
        if (path.startsWith("/cliente")  && !"CLIENTE".equals(usuario.getRol())) {
            res.sendRedirect(req.getContextPath() + "/acceso-denegado");
            return;
        }

        chain.doFilter(request, response);
    }
}
