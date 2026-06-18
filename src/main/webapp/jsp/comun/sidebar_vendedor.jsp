<%@ page contentType="text/html;charset=UTF-8" %>
<%--
  Nirami — Sidebar del Vendedor (fragmento reutilizable)
  Uso: <%@ include file="/jsp/comun/sidebar_vendedor.jsp" %>
  Parámetro: pageActiva (String)
--%>
<aside class="sidebar">
  <div class="sidebar__title">Mi tienda</div>
  <a class="sidebar__link ${pageActiva == 'dashboard' ? 'active' : ''}"
     href="${pageContext.request.contextPath}/vendedor/dashboard">📊 Dashboard</a>
  <a class="sidebar__link ${pageActiva == 'productos' ? 'active' : ''}"
     href="${pageContext.request.contextPath}/vendedor/productos">🧶 Mis productos</a>
  <a class="sidebar__link ${pageActiva == 'nuevo' ? 'active' : ''}"
     href="${pageContext.request.contextPath}/vendedor/productos/nuevo">➕ Nuevo producto</a>

  <div class="sidebar__title">Ventas</div>
  <a class="sidebar__link ${pageActiva == 'ventas' ? 'active' : ''}"
     href="${pageContext.request.contextPath}/vendedor/ventas">📋 Historial de ventas</a>
  <a class="sidebar__link ${pageActiva == 'pagos' ? 'active' : ''}"
     href="${pageContext.request.contextPath}/vendedor/pagos">💳 Mis pagos</a>

  <div class="sidebar__title">Cuenta</div>
  <a class="sidebar__link ${pageActiva == 'perfil' ? 'active' : ''}"
     href="${pageContext.request.contextPath}/vendedor/perfil">👤 Mi perfil</a>
  <a class="sidebar__link" href="${pageContext.request.contextPath}/tienda"
     target="_blank">🏪 Ver tienda</a>
  <a class="sidebar__link" href="${pageContext.request.contextPath}/logout">🚪 Cerrar sesión</a>
</aside>
