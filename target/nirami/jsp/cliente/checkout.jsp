<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Confirmar compra — Nirami</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/nirami.css">
</head>
<body>
<%@ include file="/jsp/comun/header.jsp" %>
<div class="container" style="padding-top:2rem;padding-bottom:3rem;max-width:700px">
  <h1 style="margin-bottom:1.5rem">🛒 Confirmar compra</h1>

  <c:if test="${param.error == 'fallo'}">
    <div class="alert alert-danger">❌ Hubo un problema al procesar tu compra. Intenta de nuevo.</div>
  </c:if>

  <div class="card" style="margin-bottom:1.5rem">
    <h2 style="margin-bottom:1rem">Productos en tu pedido</h2>
    <div class="table-wrap">
      <table>
        <thead>
          <tr><th>Producto</th><th>Vendedor</th><th>Cant.</th><th>P. Unit.</th><th>Subtotal</th></tr>
        </thead>
        <tbody>
          <c:set var="totalBase" value="0"/>
          <c:forEach var="item" items="${items}">
            <c:set var="totalBase" value="${totalBase + item.subtotal}"/>
          <tr>
            <td>
              <div style="display:flex;align-items:center;gap:.5rem">
                <c:if test="${not empty item.producto.imagenPrincipal}">
                  <img src="${ctx}/${item.producto.imagenPrincipal}"
                       style="width:36px;height:36px;object-fit:cover;border-radius:4px">
                </c:if>
                ${item.producto.nombre}
              </div>
            </td>
            <td style="font-size:.85rem">${item.producto.vendedorNombre}</td>
            <td style="text-align:center">${item.cantidad}</td>
            <td><fmt:formatNumber value="${item.producto.precio}" type="currency" currencyCode="COP" maxFractionDigits="0"/></td>
            <td style="font-weight:600">
              <fmt:formatNumber value="${item.subtotal}" type="currency" currencyCode="COP" maxFractionDigits="0"/>
            </td>
          </tr>
          </c:forEach>
        </tbody>
      </table>
    </div>
  </div>

  <div class="card" style="margin-bottom:1.5rem">
    <h2 style="margin-bottom:1rem">Resumen de pago</h2>
    <c:set var="ivaChk"   value="${totalBase * 0.19}"/>
    <c:set var="totalChk" value="${totalBase + ivaChk}"/>
    <div style="display:flex;justify-content:space-between;margin-bottom:.5rem">
      <span>Subtotal</span>
      <span><fmt:formatNumber value="${totalBase}" type="currency" currencyCode="COP" maxFractionDigits="0"/></span>
    </div>
    <div style="display:flex;justify-content:space-between;margin-bottom:.5rem">
      <span>IVA (19%)</span>
      <span><fmt:formatNumber value="${ivaChk}" type="currency" currencyCode="COP" maxFractionDigits="0"/></span>
    </div>
    <hr style="margin:.75rem 0;border:none;border-top:2px solid var(--gris)">
    <div style="display:flex;justify-content:space-between;font-weight:700;font-size:1.2rem">
      <span>TOTAL</span>
      <span style="color:var(--azul)">
        <fmt:formatNumber value="${totalChk}" type="currency" currencyCode="COP" maxFractionDigits="0"/>
      </span>
    </div>
  </div>

  <div style="display:flex;gap:1rem;flex-wrap:wrap">
    <form method="post" action="${ctx}/cliente/comprar">
      <button type="submit" class="btn btn-primary"
              style="font-size:1rem;padding:.75rem 2rem">
        ✅ Confirmar y pagar
      </button>
    </form>
    <a href="${ctx}/cliente/carrito" class="btn btn-outline"
       style="padding:.75rem 2rem">
      Volver al carrito
    </a>
  </div>
</div>
<script src="${pageContext.request.contextPath}/js/nirami.js"></script>
</body>
</html>
