<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Panel Administrador — Nirami</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/nirami.css">
</head>
<body>
<%@ include file="/jsp/comun/header.jsp" %>
<div class="layout">

  <%-- Sidebar --%>
  <aside class="sidebar">
    <div class="sidebar__title">Principal</div>
    <a class="sidebar__link active" href="${ctx}/admin/dashboard">📊 Dashboard</a>

    <div class="sidebar__title">Catálogo</div>
    <a class="sidebar__link" href="${ctx}/admin/productos">📦 Productos</a>
    <a class="sidebar__link" href="${ctx}/admin/productos/pendientes">
      ⏳ Pendientes
      <c:if test="${pendientes.size() > 0}">
        <span class="badge badge-pendiente" style="margin-left:auto">${pendientes.size()}</span>
      </c:if>
    </a>
    <a class="sidebar__link" href="${ctx}/admin/categorias">🏷️ Categorías</a>

    <div class="sidebar__title">Usuarios</div>
    <a class="sidebar__link" href="${ctx}/admin/vendedores">🎨 Vendedores</a>
    <a class="sidebar__link" href="${ctx}/admin/clientes">🛒 Clientes</a>

    <div class="sidebar__title">Ventas</div>
    <a class="sidebar__link" href="${ctx}/admin/ordenes">💰 Órdenes</a>

    <div class="sidebar__title">Cuenta</div>
    <a class="sidebar__link" href="${ctx}/logout">🚪 Cerrar sesión</a>
  </aside>

  <%-- Contenido --%>
  <main class="content">
    <h1 style="margin-bottom:1.5rem">
      Dashboard
      <span style="font-size:.9rem;font-weight:400;color:#888">
        Bienvenido, ${sessionScope.usuarioSesion.nombre}
      </span>
    </h1>

    <%-- Stats --%>
    <div class="stats-grid">
      <div class="stat-card">
        <span class="stat-card__value">${totalVendedores}</span>
        <span class="stat-card__label">🎨 Vendedores</span>
      </div>
      <div class="stat-card stat-card--azul">
        <span class="stat-card__value">${totalClientes}</span>
        <span class="stat-card__label">🛒 Clientes</span>
      </div>
      <div class="stat-card stat-card--turq">
        <span class="stat-card__value">${pendientes.size()}</span>
        <span class="stat-card__label">⏳ Productos pendientes</span>
      </div>
      <div class="stat-card stat-card--gris">
        <span class="stat-card__value">${ordenesRecientes.size()}</span>
        <span class="stat-card__label">💰 Órdenes totales</span>
      </div>
    </div>

    <%-- Productos pendientes de revisión --%>
    <c:if test="${not empty pendientes}">
    <div class="card" style="margin-bottom:2rem">
      <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:1rem">
        <h2>⏳ Productos pendientes de revisión</h2>
        <a href="${ctx}/admin/productos/pendientes" class="btn btn-secondary btn-sm">Ver todos</a>
      </div>
      <div class="table-wrap">
        <table>
          <thead>
            <tr><th>Producto</th><th>Vendedor</th><th>Categoría</th><th>Precio</th><th>Fecha</th><th>Acciones</th></tr>
          </thead>
          <tbody>
            <c:forEach var="prod" items="${pendientes}" end="4">
            <tr>
              <td><strong>${prod.nombre}</strong></td>
              <td>${prod.vendedorNombre}</td>
              <td>${prod.categoriaNombre}</td>
              <td>
                <fmt:formatNumber value="${prod.precio}" type="currency"
                                  currencyCode="COP" maxFractionDigits="0"/>
              </td>
              <td><fmt:formatDate value="${prod.fechaCreacion}" pattern="dd/MM/yyyy"/></td>
              <td style="display:flex;gap:.4rem">
                <form method="post" action="${ctx}/admin/productos/revisar">
                  <input type="hidden" name="idProducto" value="${prod.idProducto}">
                  <input type="hidden" name="accion" value="APROBADO">
                  <button type="submit" class="btn btn-secondary btn-sm">✅ Aprobar</button>
                </form>
                <a href="${ctx}/admin/productos/pendientes?ver=${prod.idProducto}"
                   class="btn btn-outline btn-sm">Ver</a>
              </td>
            </tr>
            </c:forEach>
          </tbody>
        </table>
      </div>
    </div>
    </c:if>

    <%-- Órdenes recientes --%>
    <div class="card">
      <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:1rem">
        <h2>💰 Órdenes recientes</h2>
        <a href="${ctx}/admin/ordenes" class="btn btn-secondary btn-sm">Ver todas</a>
      </div>
      <c:choose>
        <c:when test="${empty ordenesRecientes}">
          <p style="color:#888;text-align:center;padding:2rem">Aún no hay órdenes registradas.</p>
        </c:when>
        <c:otherwise>
          <div class="table-wrap">
            <table>
              <thead>
                <tr><th>#</th><th>Cliente</th><th>Total</th><th>Estado</th><th>Fecha</th><th></th></tr>
              </thead>
              <tbody>
                <c:forEach var="o" items="${ordenesRecientes}" end="9">
                <tr>
                  <td>#${o.idOrden}</td>
                  <td>${o.clienteNombre}</td>
                  <td>
                    <fmt:formatNumber value="${o.total}" type="currency"
                                      currencyCode="COP" maxFractionDigits="0"/>
                  </td>
                  <td><span class="badge badge-aprobado">${o.estado}</span></td>
                  <td><fmt:formatDate value="${o.fechaOrden}" pattern="dd/MM/yyyy HH:mm"/></td>
                  <td><a href="${ctx}/recibo?orden=${o.idOrden}" target="_blank"
                         class="btn btn-outline btn-sm">🧾 Recibo</a></td>
                </tr>
                </c:forEach>
              </tbody>
            </table>
          </div>
        </c:otherwise>
      </c:choose>
    </div>

  </main>
</div>

<script src="${pageContext.request.contextPath}/js/nirami.js"></script>
</body>
</html>
