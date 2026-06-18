<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%-- ======================================================
     Nirami — Header global (incluir en todas las páginas)
     Uso: <%@ include file="/jsp/comun/header.jsp" %>
     ====================================================== --%>

<%
    // Notificaciones no leídas
    int nNotif = 0;
    int nCarrito = 0;
    if (session != null && session.getAttribute("usuarioSesion") != null) {
        modelo.Usuario _u = (modelo.Usuario) session.getAttribute("usuarioSesion");
        try {
            dao.NotificacionDAO nd = new dao.NotificacionDAO();
            nNotif = nd.contarNoLeidas(_u.getIdUsuario());
        } catch (Exception ignored) {}
        if ("CLIENTE".equals(_u.getRol())) {
            try {
                dao.CarritoDAO cd = new dao.CarritoDAO();
                nCarrito = cd.contarItems(_u.getIdUsuario());
            } catch (Exception ignored) {}
        }
    }
    pageContext.setAttribute("nNotif",   nNotif);
    pageContext.setAttribute("nCarrito", nCarrito);
    String ctx = request.getContextPath();
    pageContext.setAttribute("ctx", ctx);
%>

<header class="header">
  <div class="header__inner">

    <%-- Logo --%>
    <a href="${ctx}/tienda" class="header__logo">nira<span>mi</span></a>

    <%-- Búsqueda --%>
    <form class="header__search" action="${ctx}/tienda" method="get">
      <input type="text" name="q" placeholder="Buscar artesanías…"
             value="${param.q}" autocomplete="off">
      <button type="submit" aria-label="Buscar">🔍</button>
    </form>

    <%-- Nav --%>
    <nav class="header__nav">
      <a href="${ctx}/tienda"><i>🏪</i> <span>Tienda</span></a>

      <c:choose>
        <c:when test="${sessionScope.usuarioSesion == null}">
          <a href="${ctx}/login"    class="btn-primary">Ingresar</a>
          <a href="${ctx}/registro">Registrarse</a>
        </c:when>

        <c:when test="${sessionScope.usuarioSesion.rol == 'CLIENTE'}">
          <a href="${ctx}/cliente/favoritos">❤️ <span>Favoritos</span></a>
          <a href="${ctx}/cliente/carrito">
            🛒 <span>Carrito</span>
            <c:if test="${nCarrito > 0}">
              <span class="cart-badge">${nCarrito}</span>
            </c:if>
          </a>
          <a href="${ctx}/notificaciones" class="notif-badge"
             data-ctx="${ctx}">
            🔔 <span>Notifs</span>
            <c:if test="${nNotif > 0}">
              <span class="notif-badge__count">${nNotif}</span>
            </c:if>
          </a>
          <a href="${ctx}/cliente/perfil">👤 <span>${sessionScope.usuarioSesion.nombre}</span></a>
          <a href="${ctx}/logout">Salir</a>
        </c:when>

        <c:when test="${sessionScope.usuarioSesion.rol == 'VENDEDOR'}">
          <a href="${ctx}/vendedor/dashboard">📊 <span>Mi panel</span></a>
          <a href="${ctx}/notificaciones" class="notif-badge" data-ctx="${ctx}">
            🔔
            <c:if test="${nNotif > 0}">
              <span class="notif-badge__count">${nNotif}</span>
            </c:if>
          </a>
          <a href="${ctx}/logout">Salir</a>
        </c:when>

        <c:when test="${sessionScope.usuarioSesion.rol == 'ADMIN'}">
          <a href="${ctx}/admin/dashboard">⚙️ <span>Admin</span></a>
          <a href="${ctx}/logout">Salir</a>
        </c:when>
      </c:choose>
    </nav>

    <button class="header__burger" aria-label="Menú">☰</button>
  </div>
</header>
