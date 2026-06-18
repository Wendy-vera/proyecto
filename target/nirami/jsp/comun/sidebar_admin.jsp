<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%--
  Nirami — Sidebar del Admin (fragmento reutilizable)
  Uso: <%@ include file="/jsp/comun/sidebar_admin.jsp" %>
  Parámetro: pageActiva (String) — nombre de la página activa p.ej. "dashboard"
--%>
<aside class="sidebar">
  <div class="sidebar__title">Principal</div>
  <a class="sidebar__link ${pageActiva == 'dashboard' ? 'active' : ''}"
     href="${pageContext.request.contextPath}/admin/dashboard">📊 Dashboard</a>

  <div class="sidebar__title">Catálogo</div>
  <a class="sidebar__link ${pageActiva == 'productos' ? 'active' : ''}"
     href="${pageContext.request.contextPath}/admin/productos">📦 Productos</a>
  <a class="sidebar__link ${pageActiva == 'pendientes' ? 'active' : ''}"
     href="${pageContext.request.contextPath}/admin/productos/pendientes">
    ⏳ Pendientes
    <c:if test="${nPendientes > 0}">
      <span class="badge badge-pendiente" style="margin-left:auto">${nPendientes}</span>
    </c:if>
  </a>
  <a class="sidebar__link ${pageActiva == 'categorias' ? 'active' : ''}"
     href="${pageContext.request.contextPath}/admin/categorias">🏷️ Categorías</a>

  <div class="sidebar__title">Usuarios</div>
  <a class="sidebar__link ${pageActiva == 'vendedores' ? 'active' : ''}"
     href="${pageContext.request.contextPath}/admin/vendedores">🎨 Vendedores</a>
  <a class="sidebar__link ${pageActiva == 'clientes' ? 'active' : ''}"
     href="${pageContext.request.contextPath}/admin/clientes">🛒 Clientes</a>

  <div class="sidebar__title">Ventas</div>
  <a class="sidebar__link ${pageActiva == 'ordenes' ? 'active' : ''}"
     href="${pageContext.request.contextPath}/admin/ordenes">💰 Órdenes</a>

  <div class="sidebar__title">Cuenta</div>
  <a class="sidebar__link" href="${pageContext.request.contextPath}/logout">🚪 Cerrar sesión</a>
</aside>
