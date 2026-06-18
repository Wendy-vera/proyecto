<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Órdenes — Admin Nirami</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/nirami.css">
</head>
<body>
<%@ include file="/jsp/comun/header.jsp" %>
<div class="layout">

  <aside class="sidebar">
    <div class="sidebar__title">Principal</div>
    <a class="sidebar__link" href="${ctx}/admin/dashboard">📊 Dashboard</a>
    <div class="sidebar__title">Catálogo</div>
    <a class="sidebar__link" href="${ctx}/admin/productos">📦 Productos</a>
    <a class="sidebar__link" href="${ctx}/admin/productos/pendientes">⏳ Pendientes</a>
    <a class="sidebar__link" href="${ctx}/admin/categorias">🏷️ Categorías</a>
    <div class="sidebar__title">Usuarios</div>
    <a class="sidebar__link" href="${ctx}/admin/vendedores">🎨 Vendedores</a>
    <a class="sidebar__link" href="${ctx}/admin/clientes">🛒 Clientes</a>
    <div class="sidebar__title">Ventas</div>
    <a class="sidebar__link active" href="${ctx}/admin/ordenes">💰 Órdenes</a>
    <div class="sidebar__title">Cuenta</div>
    <a class="sidebar__link" href="${ctx}/logout">🚪 Cerrar sesión</a>
  </aside>

  <main class="content">
    <h1 style="margin-bottom:1.5rem">💰 Órdenes de venta
      <span style="font-size:.9rem;font-weight:400;color:#888">(${ordenes.size()})</span>
    </h1>

    <%-- Filtros --%>
    <form method="get" action="${ctx}/admin/ordenes"
          style="display:flex;gap:.75rem;flex-wrap:wrap;margin-bottom:1.5rem">
      <select name="estado" class="form-control" style="width:auto">
        <option value="">Todos los estados</option>
        <option value="CONFIRMADA" ${param.estado == 'CONFIRMADA' ? 'selected' : ''}>Confirmada</option>
        <option value="CANCELADA"  ${param.estado == 'CANCELADA'  ? 'selected' : ''}>Cancelada</option>
        <option value="ENTREGADA"  ${param.estado == 'ENTREGADA'  ? 'selected' : ''}>Entregada</option>
      </select>
      <div style="display:flex;align-items:center;gap:.4rem">
        <label style="font-size:.85rem;white-space:nowrap">Desde:</label>
        <input type="date" name="desde" value="${param.desde}" class="form-control" style="width:auto">
      </div>
      <div style="display:flex;align-items:center;gap:.4rem">
        <label style="font-size:.85rem;white-space:nowrap">Hasta:</label>
        <input type="date" name="hasta" value="${param.hasta}" class="form-control" style="width:auto">
      </div>
      <button type="submit" class="btn btn-secondary">🔍 Filtrar</button>
      <a href="${ctx}/admin/ordenes" class="btn btn-outline">Limpiar</a>
    </form>

    <div class="table-wrap">
      <table>
        <thead>
          <tr>
            <th># Orden</th><th>Cliente</th><th>Subtotal</th>
            <th>IVA</th><th>Total</th><th>Estado</th><th>Fecha</th><th>Recibo</th>
          </tr>
        </thead>
        <tbody>
          <c:forEach var="o" items="${ordenes}">
          <tr>
            <td><strong>#${o.idOrden}</strong></td>
            <td>${o.clienteNombre}</td>
            <td>
              <fmt:formatNumber value="${o.subtotal}" type="currency"
                                currencyCode="COP" maxFractionDigits="0"/>
            </td>
            <td>
              <fmt:formatNumber value="${o.iva}" type="currency"
                                currencyCode="COP" maxFractionDigits="0"/>
            </td>
            <td style="font-weight:700;color:var(--azul)">
              <fmt:formatNumber value="${o.total}" type="currency"
                                currencyCode="COP" maxFractionDigits="0"/>
            </td>
            <td>
              <span class="badge ${o.estado == 'CONFIRMADA' ? 'badge-aprobado' :
                                   o.estado == 'CANCELADA'  ? 'badge-rechazado' : 'badge-info'}">
                ${o.estado}
              </span>
            </td>
            <td style="font-size:.82rem;white-space:nowrap">
              <fmt:formatDate value="${o.fechaOrden}" pattern="dd/MM/yyyy HH:mm"/>
            </td>
            <td>
              <a href="${ctx}/recibo?orden=${o.idOrden}" target="_blank"
                 class="btn btn-outline btn-sm">🧾 Ver</a>
            </td>
          </tr>
          </c:forEach>
          <c:if test="${empty ordenes}">
            <tr><td colspan="8" style="text-align:center;color:#888;padding:2rem">No hay órdenes con esos filtros.</td></tr>
          </c:if>
        </tbody>
      </table>
    </div>
  </main>
</div>
<script src="${pageContext.request.contextPath}/js/nirami.js"></script>
</body>
</html>
