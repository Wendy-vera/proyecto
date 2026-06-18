<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Productos — Admin Nirami</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/nirami.css">
</head>
<body>
<%@ include file="/jsp/comun/header.jsp" %>
<div class="layout">

  <aside class="sidebar">
    <div class="sidebar__title">Principal</div>
    <a class="sidebar__link" href="${ctx}/admin/dashboard">📊 Dashboard</a>
    <div class="sidebar__title">Catálogo</div>
    <a class="sidebar__link active" href="${ctx}/admin/productos">📦 Productos</a>
    <a class="sidebar__link" href="${ctx}/admin/productos/pendientes">⏳ Pendientes</a>
    <a class="sidebar__link" href="${ctx}/admin/categorias">🏷️ Categorías</a>
    <div class="sidebar__title">Usuarios</div>
    <a class="sidebar__link" href="${ctx}/admin/vendedores">🎨 Vendedores</a>
    <a class="sidebar__link" href="${ctx}/admin/clientes">🛒 Clientes</a>
    <div class="sidebar__title">Ventas</div>
    <a class="sidebar__link" href="${ctx}/admin/ordenes">💰 Órdenes</a>
    <div class="sidebar__title">Cuenta</div>
    <a class="sidebar__link" href="${ctx}/logout">🚪 Cerrar sesión</a>
  </aside>

  <main class="content">
    <h1 style="margin-bottom:1.5rem">📦 Todos los productos
      <span style="font-size:.9rem;font-weight:400;color:#888">(${productos.size()})</span>
    </h1>

    <%-- Filtros --%>
    <form method="get" action="${ctx}/admin/productos"
          style="display:flex;gap:.75rem;flex-wrap:wrap;margin-bottom:1.5rem">
      <input type="text" name="q" value="${param.q}" class="form-control"
             placeholder="Buscar producto o vendedor…" style="max-width:260px">
      <select name="cat" class="form-control" style="width:auto">
        <option value="0">Todas las categorías</option>
        <c:forEach var="cat" items="${categorias}">
          <option value="${cat.idCategoria}"
            ${param.cat == cat.idCategoria ? 'selected' : ''}>${cat.nombre}</option>
        </c:forEach>
      </select>
      <select name="estado" class="form-control" style="width:auto">
        <option value="">Todos los estados</option>
        <option value="PENDIENTE"  ${param.estado == 'PENDIENTE'  ? 'selected' : ''}>Pendiente</option>
        <option value="APROBADO"   ${param.estado == 'APROBADO'   ? 'selected' : ''}>Aprobado</option>
        <option value="RECHAZADO"  ${param.estado == 'RECHAZADO'  ? 'selected' : ''}>Rechazado</option>
        <option value="SUSPENDIDO" ${param.estado == 'SUSPENDIDO' ? 'selected' : ''}>Suspendido</option>
      </select>
      <button type="submit" class="btn btn-secondary">🔍 Filtrar</button>
      <a href="${ctx}/admin/productos" class="btn btn-outline">Limpiar</a>
    </form>

    <div class="table-wrap">
      <table>
        <thead>
          <tr>
            <th>Img</th><th>Nombre</th><th>Vendedor</th><th>Categoría</th>
            <th>Precio</th><th>Stock</th><th>Estado</th><th>Fecha</th><th>Acciones</th>
          </tr>
        </thead>
        <tbody>
          <c:forEach var="prod" items="${productos}">
          <tr>
            <td>
              <c:choose>
                <c:when test="${not empty prod.imagenPrincipal}">
                  <img src="${ctx}/${prod.imagenPrincipal}" alt="${prod.nombre}"
                       style="width:44px;height:44px;object-fit:cover;border-radius:6px">
                </c:when>
                <c:otherwise>
                  <div style="width:44px;height:44px;background:var(--gris);border-radius:6px;display:grid;place-items:center">🧶</div>
                </c:otherwise>
              </c:choose>
            </td>
            <td style="max-width:160px">
              <strong>${prod.nombre}</strong>
              <br><small style="color:#888">${prod.vistas} vistas</small>
            </td>
            <td>${prod.vendedorNombre}</td>
            <td>${prod.categoriaNombre}</td>
            <td style="font-weight:600;color:var(--azul)">
              <fmt:formatNumber value="${prod.precio}" type="currency"
                                currencyCode="COP" maxFractionDigits="0"/>
            </td>
            <td style="text-align:center">
              <span class="${prod.stock <= 5 ? 'badge badge-pendiente' : ''}">
                ${prod.stock}
              </span>
            </td>
            <td>
              <span class="badge badge-${prod.estado == 'APROBADO' ? 'aprobado' :
                                         prod.estado == 'PENDIENTE' ? 'pendiente' :
                                         prod.estado == 'RECHAZADO' ? 'rechazado' : 'suspendido'}">
                ${prod.estado}
              </span>
            </td>
            <td style="font-size:.8rem;white-space:nowrap">
              <fmt:formatDate value="${prod.fechaCreacion}" pattern="dd/MM/yyyy"/>
            </td>
            <td>
              <div style="display:flex;gap:.4rem;flex-wrap:wrap">
                <a href="${ctx}/producto?id=${prod.idProducto}" target="_blank"
                   class="btn btn-outline btn-sm">👁</a>
                <a href="${ctx}/admin/productos/editar?id=${prod.idProducto}"
                   class="btn btn-secondary btn-sm">✏️</a>
                <form method="post" action="${ctx}/admin/productos/eliminar"
                      data-confirm="¿Eliminar '${prod.nombre}'? Esta acción es irreversible.">
                  <input type="hidden" name="idProducto" value="${prod.idProducto}">
                  <button class="btn btn-danger btn-sm">🗑️</button>
                </form>
              </div>
            </td>
          </tr>
          </c:forEach>
          <c:if test="${empty productos}">
            <tr><td colspan="9" style="text-align:center;color:#888;padding:2rem">No hay productos con esos filtros.</td></tr>
          </c:if>
        </tbody>
      </table>
    </div>
  </main>
</div>
<script src="${pageContext.request.contextPath}/js/nirami.js"></script>
</body>
</html>
