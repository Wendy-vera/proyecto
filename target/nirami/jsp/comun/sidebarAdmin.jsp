<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%--
  Nirami — Sidebar del panel administrador (fragmento reutilizable).
  Uso: <%@ include file="/jsp/comun/sidebarAdmin.jsp" %>
  Requiere: variable "seccionActiva" en request scope (ej: "dashboard", "productos", etc.)
--%>
<aside class="sidebar">
  <div class="sidebar__title">Principal</div>
  <a class="sidebar__link ${seccionActiva == 'dashboard' ? 'active' : ''}"
     href="${pageContext.request.contextPath}/admin/dashboard">📊 Dashboard</a>

  <div class="sidebar__title">Catálogo</div>
  <a class="sidebar__link ${seccionActiva == 'productos' ? 'active' : ''}"
     href="${pageContext.request.contextPath}/admin/productos">📦 Productos</a>
  <a class="sidebar__link ${seccionActiva == 'pendientes' ? 'active' : ''}"
     href="${pageContext.request.contextPath}/admin/productos/pendientes">
    ⏳ Pendientes
    <c:if test="${not empty totalPendientes && totalPendientes > 0}">
      <span class="badge badge-pendiente" style="margin-left:auto">${totalPendientes}</span>
    </c:if>
  </a>
  <a class="sidebar__link ${seccionActiva == 'categorias' ? 'active' : ''}"
     href="${pageContext.request.contextPath}/admin/categorias">🏷️ Categorías</a>

  <div class="sidebar__title">Usuarios</div>
  <a class="sidebar__link ${seccionActiva == 'vendedores' ? 'active' : ''}"
     href="${pageContext.request.contextPath}/admin/vendedores">🎨 Vendedores</a>
  <a class="sidebar__link ${seccionActiva == 'clientes' ? 'active' : ''}"
     href="${pageContext.request.contextPath}/admin/clientes">🛒 Clientes</a>

  <div class="sidebar__title">Ventas</div>
  <a class="sidebar__link ${seccionActiva == 'ordenes' ? 'active' : ''}"
     href="${pageContext.request.contextPath}/admin/ordenes">💰 Órdenes</a>

  <div class="sidebar__title">Cuenta</div>
  <a class="sidebar__link" href="${pageContext.request.contextPath}/tienda"
     target="_blank">🏪 Ver tienda</a>
  <a class="sidebar__link" href="${pageContext.request.contextPath}/logout">🚪 Cerrar sesión</a>
</aside>
