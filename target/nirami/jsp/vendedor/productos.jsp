<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Mis productos — Nirami</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/nirami.css">
</head>
<body>
<%@ include file="/jsp/comun/header.jsp" %>
<div class="layout">

  <aside class="sidebar">
    <div class="sidebar__title">Mi tienda</div>
    <a class="sidebar__link" href="${ctx}/vendedor/dashboard">📊 Dashboard</a>
    <a class="sidebar__link active" href="${ctx}/vendedor/productos">🧶 Mis productos</a>
    <a class="sidebar__link" href="${ctx}/vendedor/productos/nuevo">➕ Nuevo producto</a>
    <div class="sidebar__title">Ventas</div>
    <a class="sidebar__link" href="${ctx}/vendedor/ventas">📋 Historial de ventas</a>
    <a class="sidebar__link" href="${ctx}/vendedor/pagos">💳 Mis pagos</a>
    <div class="sidebar__title">Cuenta</div>
    <a class="sidebar__link" href="${ctx}/vendedor/perfil">👤 Mi perfil</a>
    <a class="sidebar__link" href="${ctx}/logout">🚪 Cerrar sesión</a>
  </aside>

  <main class="content">
    <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:1.5rem;flex-wrap:wrap;gap:1rem">
      <h1>🧶 Mis productos <span style="font-size:.9rem;font-weight:400;color:#888">(${productos.size()})</span></h1>
      <a href="${ctx}/vendedor/productos/nuevo" class="btn btn-primary">➕ Nuevo producto</a>
    </div>

    <c:if test="${param.msg == 'ok'}">
      <div class="alert alert-success">✅ Producto guardado y enviado a revisión.</div>
    </c:if>
    <c:if test="${param.msg == 'eliminado'}">
      <div class="alert alert-success">🗑️ Producto eliminado.</div>
    </c:if>

    <%-- Filtro por estado --%>
    <div style="display:flex;gap:.5rem;flex-wrap:wrap;margin-bottom:1.5rem">
      <a href="${ctx}/vendedor/productos"
         class="btn btn-sm ${empty param.estado ? 'btn-primary' : 'btn-outline'}">Todos</a>
      <a href="${ctx}/vendedor/productos?estado=APROBADO"
         class="btn btn-sm ${param.estado == 'APROBADO' ? 'btn-primary' : 'btn-outline'}">✅ Aprobados</a>
      <a href="${ctx}/vendedor/productos?estado=PENDIENTE"
         class="btn btn-sm ${param.estado == 'PENDIENTE' ? 'btn-primary' : 'btn-outline'}">⏳ Pendientes</a>
      <a href="${ctx}/vendedor/productos?estado=RECHAZADO"
         class="btn btn-sm ${param.estado == 'RECHAZADO' ? 'btn-primary' : 'btn-outline'}">❌ Rechazados</a>
    </div>

    <c:choose>
      <c:when test="${empty productos}">
        <div class="card" style="text-align:center;padding:4rem;color:#888">
          <p style="font-size:3rem">🧶</p>
          <p>No tienes productos en esta categoría.</p>
          <a href="${ctx}/vendedor/productos/nuevo" class="btn btn-primary" style="margin-top:1rem">
            Crear primer producto
          </a>
        </div>
      </c:when>
      <c:otherwise>
        <div style="display:grid;gap:1rem">
          <c:forEach var="prod" items="${productos}">
          <div class="card" style="display:grid;grid-template-columns:100px 1fr auto;gap:1.2rem;align-items:center">

            <%-- Imagen --%>
            <c:choose>
              <c:when test="${not empty prod.imagenPrincipal}">
                <img src="${ctx}/${prod.imagenPrincipal}" alt="${prod.nombre}"
                     style="width:100px;height:100px;object-fit:cover;border-radius:10px">
              </c:when>
              <c:otherwise>
                <div style="width:100px;height:100px;background:var(--gris);border-radius:10px;display:grid;place-items:center;font-size:2rem">🧶</div>
              </c:otherwise>
            </c:choose>

            <%-- Info --%>
            <div>
              <div style="display:flex;align-items:center;gap:.6rem;flex-wrap:wrap">
                <strong>${prod.nombre}</strong>
                <span class="badge badge-${prod.estado == 'APROBADO' ? 'aprobado' :
                                           prod.estado == 'PENDIENTE' ? 'pendiente' :
                                           prod.estado == 'RECHAZADO' ? 'rechazado' : 'suspendido'}">
                  ${prod.estado}
                </span>
              </div>
              <p style="font-size:.82rem;color:#888;margin:.3rem 0">
                ${prod.categoriaNombre} · Stock: ${prod.stock} unidades ·
                <fmt:formatNumber value="${prod.precio}" type="currency"
                                  currencyCode="COP" maxFractionDigits="0"/>
              </p>
              <%-- Observación del moderador si fue rechazado --%>
              <c:if test="${prod.estado == 'RECHAZADO' && not empty prod.observacionModerador}">
                <div class="alert alert-danger" style="margin-top:.5rem;padding:.5rem .75rem;font-size:.82rem">
                  ❌ Motivo: ${prod.observacionModerador}
                </div>
              </c:if>
            </div>

            <%-- Acciones --%>
            <div style="display:flex;flex-direction:column;gap:.5rem;min-width:120px">
              <a href="${ctx}/vendedor/productos/editar?id=${prod.idProducto}"
                 class="btn btn-outline btn-sm" style="justify-content:center">✏️ Editar</a>
              <form method="post" action="${ctx}/vendedor/productos/eliminar"
                    data-confirm="¿Eliminar '${prod.nombre}'?">
                <input type="hidden" name="idProducto" value="${prod.idProducto}">
                <button class="btn btn-danger btn-sm btn-full">🗑️ Eliminar</button>
              </form>
            </div>

          </div>
          </c:forEach>
        </div>
      </c:otherwise>
    </c:choose>
  </main>
</div>
<script src="${pageContext.request.contextPath}/js/nirami.js"></script>
</body>
</html>
