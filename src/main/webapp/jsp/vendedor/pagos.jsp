<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Mis pagos — Nirami</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/nirami.css">
</head>
<body>
<%@ include file="/jsp/comun/header.jsp" %>
<div class="layout">
  <aside class="sidebar">
    <div class="sidebar__title">Mi tienda</div>
    <a class="sidebar__link" href="${ctx}/vendedor/dashboard">📊 Dashboard</a>
    <a class="sidebar__link" href="${ctx}/vendedor/productos">🧶 Mis productos</a>
    <a class="sidebar__link" href="${ctx}/vendedor/productos/nuevo">➕ Nuevo producto</a>
    <div class="sidebar__title">Ventas</div>
    <a class="sidebar__link" href="${ctx}/vendedor/ventas">📋 Historial de ventas</a>
    <a class="sidebar__link active" href="${ctx}/vendedor/pagos">💳 Mis pagos</a>
    <div class="sidebar__title">Cuenta</div>
    <a class="sidebar__link" href="${ctx}/vendedor/perfil">👤 Mi perfil</a>
    <a class="sidebar__link" href="${ctx}/logout">🚪 Cerrar sesión</a>
  </aside>
  <main class="content">
    <h1 style="margin-bottom:1.5rem">💳 Mis pagos</h1>

    <div class="card" style="margin-bottom:1.5rem;display:flex;align-items:center;justify-content:space-between;flex-wrap:wrap;gap:1rem">
      <div>
        <p style="font-size:.85rem;color:#888;margin-bottom:.2rem">Total pendiente de cobro</p>
        <p style="font-size:2rem;font-weight:700;color:var(--azul)">
          <fmt:formatNumber value="${totalPendiente}" type="currency" currencyCode="COP" maxFractionDigits="0"/>
        </p>
      </div>
      <div style="display:flex;gap:.5rem">
        <a href="${ctx}/vendedor/pagos" class="btn btn-sm ${empty param.estado ? 'btn-primary' : 'btn-outline'}">Todos</a>
        <a href="${ctx}/vendedor/pagos?estado=PENDIENTE" class="btn btn-sm ${param.estado == 'PENDIENTE' ? 'btn-primary' : 'btn-outline'}">Pendientes</a>
        <a href="${ctx}/vendedor/pagos?estado=PAGADO"    class="btn btn-sm ${param.estado == 'PAGADO'    ? 'btn-primary' : 'btn-outline'}">Pagados</a>
      </div>
    </div>

    <div class="table-wrap">
      <table>
        <thead>
          <tr><th>Orden</th><th>Cliente</th><th>Monto</th><th>Estado</th><th>Generado</th></tr>
        </thead>
        <tbody>
          <c:forEach var="p" items="${pagos}">
          <tr>
            <td>#${p.idOrden}</td>
            <td>${p.clienteNombre}</td>
            <td style="font-weight:600;color:var(--azul)">
              <fmt:formatNumber value="${p.monto}" type="currency" currencyCode="COP" maxFractionDigits="0"/>
            </td>
            <td>
              <span class="badge ${p.estado == 'PAGADO' ? 'badge-aprobado' : 'badge-pendiente'}">
                ${p.estado}
              </span>
            </td>
            <td style="font-size:.82rem">
              <fmt:formatDate value="${p.fechaGenerado}" pattern="dd/MM/yyyy"/>
            </td>
          </tr>
          </c:forEach>
          <c:if test="${empty pagos}">
            <tr><td colspan="5" style="text-align:center;color:#888;padding:2rem">No hay pagos registrados.</td></tr>
          </c:if>
        </tbody>
      </table>
    </div>
  </main>
</div>
<script src="${pageContext.request.contextPath}/js/nirami.js"></script>
</body>
</html>
