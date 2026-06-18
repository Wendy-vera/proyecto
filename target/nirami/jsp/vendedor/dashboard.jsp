<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Mi Panel — Nirami Vendedor</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/nirami.css">
</head>
<body>
<%@ include file="/jsp/comun/header.jsp" %>
<div class="layout">

  <aside class="sidebar">
    <div class="sidebar__title">Mi tienda</div>
    <a class="sidebar__link active" href="${ctx}/vendedor/dashboard">📊 Dashboard</a>
    <a class="sidebar__link" href="${ctx}/vendedor/productos">🧶 Mis productos</a>
    <a class="sidebar__link" href="${ctx}/vendedor/productos/nuevo">➕ Nuevo producto</a>
    <div class="sidebar__title">Ventas</div>
    <a class="sidebar__link" href="${ctx}/vendedor/ventas">📋 Historial de ventas</a>
    <a class="sidebar__link" href="${ctx}/vendedor/pagos">💳 Mis pagos</a>
    <div class="sidebar__title">Cuenta</div>
    <a class="sidebar__link" href="${ctx}/vendedor/perfil">👤 Mi perfil</a>
    <a class="sidebar__link" href="${ctx}/logout">🚪 Cerrar sesión</a>
  </aside>

  <main class="content">
    <h1 style="margin-bottom:1.5rem">
      ¡Hola, ${sessionScope.usuarioSesion.nombre}! 👋
    </h1>

    <%-- Stats --%>
    <div class="stats-grid">
      <div class="stat-card">
        <span class="stat-card__value">${totalProductos}</span>
        <span class="stat-card__label">📦 Mis productos</span>
      </div>
      <div class="stat-card stat-card--turq">
        <span class="stat-card__value">${aprobados}</span>
        <span class="stat-card__label">✅ Aprobados</span>
      </div>
      <div class="stat-card stat-card--gris">
        <span class="stat-card__value">${pendientes}</span>
        <span class="stat-card__label">⏳ En revisión</span>
      </div>
      <div class="stat-card" style="border-top-color:#e74c3c">
        <span class="stat-card__value">${rechazados}</span>
        <span class="stat-card__label">❌ Rechazados</span>
      </div>
    </div>

    <%-- Pago pendiente --%>
    <div class="card" style="margin-bottom:1.5rem;display:flex;align-items:center;justify-content:space-between;flex-wrap:wrap;gap:1rem">
      <div>
        <p style="font-size:.85rem;color:#888;margin-bottom:.2rem">💰 Total pendiente de pago</p>
        <p style="font-size:1.8rem;font-weight:700;color:var(--azul)">
          <fmt:formatNumber value="${totalPendiente}" type="currency"
                            currencyCode="COP" maxFractionDigits="0"/>
        </p>
      </div>
      <a href="${ctx}/vendedor/pagos" class="btn btn-primary">Ver mis pagos</a>
    </div>

    <%-- Ventas recientes --%>
    <div class="card">
      <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:1rem">
        <h2>📋 Ventas recientes</h2>
        <a href="${ctx}/vendedor/ventas" class="btn btn-secondary btn-sm">Ver todas</a>
      </div>
      <c:choose>
        <c:when test="${empty ventasRecientes}">
          <p style="text-align:center;color:#888;padding:2rem">
            Aún no tienes ventas. <a href="${ctx}/vendedor/productos/nuevo" style="color:var(--azul)">Crea tu primer producto</a>
          </p>
        </c:when>
        <c:otherwise>
          <div class="table-wrap">
            <table>
              <thead>
                <tr><th>Producto</th><th>Cantidad</th><th>Subtotal</th><th></th></tr>
              </thead>
              <tbody>
                <c:forEach var="v" items="${ventasRecientes}" end="4">
                <tr>
                  <td>${v.productoNombre}</td>
                  <td style="text-align:center">${v.cantidad}</td>
                  <td>
                    <fmt:formatNumber value="${v.subtotalLinea}" type="currency"
                                      currencyCode="COP" maxFractionDigits="0"/>
                  </td>
                  <td>
                    <a href="${ctx}/recibo?orden=${v.idOrden}" target="_blank"
                       class="btn btn-outline btn-sm">🧾</a>
                  </td>
                </tr>
                </c:forEach>
              </tbody>
            </table>
          </div>
        </c:otherwise>
      </c:choose>
    </div>

    <%-- CTA nuevo producto --%>
    <div style="margin-top:1.5rem;text-align:center">
      <a href="${ctx}/vendedor/productos/nuevo" class="btn btn-primary"
         style="font-size:1rem;padding:.75rem 2rem">
        ➕ Publicar nuevo producto
      </a>
    </div>
  </main>
</div>
<script src="${pageContext.request.contextPath}/js/nirami.js"></script>
</body>
</html>
