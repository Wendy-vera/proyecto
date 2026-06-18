<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Historial de ventas — Nirami</title>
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
    <a class="sidebar__link active" href="${ctx}/vendedor/ventas">📋 Historial de ventas</a>
    <a class="sidebar__link" href="${ctx}/vendedor/pagos">💳 Mis pagos</a>
    <div class="sidebar__title">Cuenta</div>
    <a class="sidebar__link" href="${ctx}/vendedor/perfil">👤 Mi perfil</a>
    <a class="sidebar__link" href="${ctx}/logout">🚪 Cerrar sesión</a>
  </aside>
  <main class="content">
    <h1 style="margin-bottom:1.5rem">📋 Historial de ventas</h1>
    <div class="table-wrap">
      <table>
        <thead>
          <tr><th>Orden</th><th>Producto</th><th>Cantidad</th><th>P. Unitario</th><th>Subtotal</th><th>Recibo</th></tr>
        </thead>
        <tbody>
          <c:forEach var="v" items="${ventas}">
          <tr>
            <td>#${v.idOrden}</td>
            <td>
              <div style="display:flex;align-items:center;gap:.5rem">
                <c:if test="${not empty v.imagenProducto}">
                  <img src="${ctx}/${v.imagenProducto}" style="width:36px;height:36px;object-fit:cover;border-radius:4px">
                </c:if>
                ${v.productoNombre}
              </div>
            </td>
            <td style="text-align:center">${v.cantidad}</td>
            <td><fmt:formatNumber value="${v.precioUnitario}" type="currency" currencyCode="COP" maxFractionDigits="0"/></td>
            <td style="font-weight:600;color:var(--azul)">
              <fmt:formatNumber value="${v.subtotalLinea}" type="currency" currencyCode="COP" maxFractionDigits="0"/>
            </td>
            <td><a href="${ctx}/recibo?orden=${v.idOrden}" target="_blank" class="btn btn-outline btn-sm">🧾</a></td>
          </tr>
          </c:forEach>
          <c:if test="${empty ventas}">
            <tr><td colspan="6" style="text-align:center;color:#888;padding:2rem">No tienes ventas registradas aún.</td></tr>
          </c:if>
        </tbody>
      </table>
    </div>
  </main>
</div>
<script src="${pageContext.request.contextPath}/js/nirami.js"></script>
</body>
</html>
