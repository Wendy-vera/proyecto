<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Mi Carrito — Nirami</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/nirami.css">
</head>
<body>
<%@ include file="/jsp/comun/header.jsp" %>
<div class="container" style="padding-top:2rem;padding-bottom:3rem">
  <h1 style="margin-bottom:1.5rem">🛒 Mi carrito</h1>

  <c:if test="${param.msg == 'vacio'}">
    <div class="alert alert-warning">Tu carrito está vacío. ¡Agrega productos primero!</div>
  </c:if>

  <c:choose>
    <c:when test="${empty items}">
      <div class="card" style="text-align:center;padding:4rem;color:#888">
        <p style="font-size:3rem">🛒</p>
        <p style="margin:.5rem 0">Tu carrito está vacío.</p>
        <a href="${ctx}/tienda" class="btn btn-primary" style="margin-top:1rem">Explorar tienda</a>
      </div>
    </c:when>
    <c:otherwise>
      <div style="display:grid;grid-template-columns:1fr 320px;gap:2rem;align-items:start">

        <%-- Lista de items --%>
        <div style="display:flex;flex-direction:column;gap:1rem">
          <c:forEach var="item" items="${items}">
          <div class="card" style="display:grid;grid-template-columns:90px 1fr auto;gap:1rem;align-items:center">
            <c:choose>
              <c:when test="${not empty item.producto.imagenPrincipal}">
                <img src="${ctx}/${item.producto.imagenPrincipal}" alt="${item.producto.nombre}"
                     style="width:90px;height:90px;object-fit:cover;border-radius:8px">
              </c:when>
              <c:otherwise>
                <div style="width:90px;height:90px;background:var(--gris);border-radius:8px;display:grid;place-items:center;font-size:2rem">🧶</div>
              </c:otherwise>
            </c:choose>

            <div>
              <h3 style="font-size:.95rem">${item.producto.nombre}</h3>
              <p style="font-size:.82rem;color:#888">por ${item.producto.vendedorNombre}</p>
              <p style="font-weight:600;color:var(--azul);margin-top:.3rem">
                <fmt:formatNumber value="${item.producto.precio}" type="currency" currencyCode="COP" maxFractionDigits="0"/>
              </p>
            </div>

            <div style="display:flex;flex-direction:column;align-items:flex-end;gap:.5rem">
              <%-- Control cantidad --%>
              <form method="post" action="${ctx}/cliente/carrito/actualizar"
                    style="display:flex;align-items:center;gap:.3rem">
                <input type="hidden" name="idProducto" value="${item.producto.idProducto}">
                <button type="submit" name="cantidad" value="${item.cantidad - 1}"
                        class="btn btn-outline btn-sm" style="padding:.2rem .6rem">−</button>
                <span style="font-weight:600;min-width:24px;text-align:center">${item.cantidad}</span>
                <button type="submit" name="cantidad" value="${item.cantidad + 1}"
                        class="btn btn-outline btn-sm"
                        ${item.cantidad >= item.producto.stock ? 'disabled' : ''}
                        style="padding:.2rem .6rem">+</button>
              </form>
              <p style="font-size:.85rem;color:#888">
                Sub: <fmt:formatNumber value="${item.subtotal}" type="currency" currencyCode="COP" maxFractionDigits="0"/>
              </p>
              <form method="post" action="${ctx}/cliente/carrito/quitar">
                <input type="hidden" name="idProducto" value="${item.producto.idProducto}">
                <button class="btn btn-danger btn-sm">🗑️ Quitar</button>
              </form>
            </div>
          </div>
          </c:forEach>
        </div>

        <%-- Resumen --%>
        <div class="card" style="position:sticky;top:80px">
          <h2 style="margin-bottom:1rem">Resumen</h2>

          <%-- Calcular total en JSP --%>
          <c:set var="totalCarrito" value="0"/>
          <c:forEach var="item" items="${items}">
            <c:set var="totalCarrito" value="${totalCarrito + item.subtotal}"/>
          </c:forEach>
          <c:set var="ivaCarrito" value="${totalCarrito * 0.19}"/>
          <c:set var="granTotal"  value="${totalCarrito + ivaCarrito}"/>

          <div style="display:flex;justify-content:space-between;margin-bottom:.5rem;font-size:.9rem">
            <span>Subtotal</span>
            <span><fmt:formatNumber value="${totalCarrito}" type="currency" currencyCode="COP" maxFractionDigits="0"/></span>
          </div>
          <div style="display:flex;justify-content:space-between;margin-bottom:.5rem;font-size:.9rem">
            <span>IVA (19%)</span>
            <span><fmt:formatNumber value="${ivaCarrito}" type="currency" currencyCode="COP" maxFractionDigits="0"/></span>
          </div>
          <hr style="margin:.75rem 0;border:none;border-top:2px solid var(--gris)">
          <div style="display:flex;justify-content:space-between;font-weight:700;font-size:1.1rem;margin-bottom:1.5rem">
            <span>TOTAL</span>
            <span style="color:var(--azul)">
              <fmt:formatNumber value="${granTotal}" type="currency" currencyCode="COP" maxFractionDigits="0"/>
            </span>
          </div>

          <a href="${ctx}/cliente/checkout" class="btn btn-primary btn-full"
             style="font-size:1rem;padding:.75rem">
            🛒 Proceder al pago
          </a>
          <a href="${ctx}/tienda" class="btn btn-outline btn-full"
             style="margin-top:.75rem;justify-content:center">
            Seguir comprando
          </a>
        </div>
      </div>
    </c:otherwise>
  </c:choose>
</div>
<script src="${pageContext.request.contextPath}/js/nirami.js"></script>
</body>
</html>
