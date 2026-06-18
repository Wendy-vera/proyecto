<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%--
  Nirami — Sidebar del panel vendedor (fragmento reutilizable).
  Requiere: variable "seccionActiva" en request scope.
--%>
<aside class="sidebar">
  <div class="sidebar__title">Mi tienda</div>
  <a class="sidebar__link ${seccionActiva == 'dashboard' ? 'active' : ''}"
     href="${pageContext.request.contextPath}/vendedor/dashboard">📊 Dashboard</a>
  <a class="sidebar__link ${seccionActiva == 'productos' ? 'active' : ''}"
     href="${pageContext.request.contextPath}/vendedor/productos">🧶 Mis productos</a>
  <a class="sidebar__link ${seccionActiva == 'nuevo' ? 'active' : ''}"
     href="${pageContext.request.contextPath}/vendedor/productos/nuevo">➕ Nuevo producto</a>

  <div class="sidebar__title">Ventas</div>
  <a class="sidebar__link ${seccionActiva == 'ventas' ? 'active' : ''}"
     href="${pageContext.request.contextPath}/vendedor/ventas">📋 Historial de ventas</a>
  <a class="sidebar__link ${seccionActiva == 'pagos' ? 'active' : ''}"
     href="${pageContext.request.contextPath}/vendedor/pagos">💳 Mis pagos</a>

  <div class="sidebar__title">Cuenta</div>
  <a class="sidebar__link ${seccionActiva == 'perfil' ? 'active' : ''}"
     href="${pageContext.request.contextPath}/vendedor/perfil">👤 Mi perfil</a>
  <a class="sidebar__link" href="${pageContext.request.contextPath}/tienda" target="_blank">🏪 Ver tienda</a>
  <a class="sidebar__link" href="${pageContext.request.contextPath}/logout">🚪 Cerrar sesión</a>
</aside>
