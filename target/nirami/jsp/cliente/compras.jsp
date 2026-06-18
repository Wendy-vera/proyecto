<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Mis compras — Nirami</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/nirami.css">
</head>
<body>
<%@ include file="/jsp/comun/header.jsp" %>
<div class="container" style="padding-top:2rem;padding-bottom:3rem">
  <h1 style="margin-bottom:1.5rem">📦 Mis compras</h1>

  <%-- Compra recién realizada --%>
  <c:if test="${not empty ordenActual}">
    <div class="card" style="margin-bottom:2rem;border-left:4px solid var(--turquesa)">
      <div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:1rem">
        <div>
          <h2 style="color:var(--turquesa)">🎉 ¡Compra realizada con éxito!</h2>
          <p style="color:#888;font-size:.88rem;margin-top:.3rem">
            Orden <strong>#${ordenActual.idOrden}</strong> ·
            <fmt:formatDate value="${ordenActual.fechaOrden}" pattern="dd/MM/yyyy HH:mm"/>
          </p>
          <p style="font-size:.88rem;margin-top:.25rem">
            Total:
            <strong style="color:var(--azul)">
              <fmt:formatNumber value="${ordenActual.total}" type="currency"
                                currencyCode="COP" maxFractionDigits="0"/>
            </strong>
          </p>
        </div>
        <a href="${ctx}/recibo?orden=${ordenActual.idOrden}" target="_blank"
           class="btn btn-primary">🧾 Descargar recibo (PDF)</a>
      </div>
    </div>
  </c:if>

  <c:choose>
    <c:when test="${empty ordenes}">
      <div class="card" style="text-align:center;padding:4rem;color:#888">
        <p style="font-size:3rem">📦</p>
        <p>No tienes compras realizadas aún.</p>
        <a href="${ctx}/tienda" class="btn btn-primary" style="margin-top:1rem">Explorar tienda</a>
      </div>
    </c:when>
    <c:otherwise>
      <div style="display:flex;flex-direction:column;gap:1.2rem">
        <c:forEach var="o" items="${ordenes}">
        <div class="card">
          <div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:.5rem;margin-bottom:.75rem">
            <div>
              <strong>Orden #${o.idOrden}</strong>
              <span class="badge badge-${o.estado == 'CONFIRMADA' ? 'aprobado' : o.estado == 'CANCELADA' ? 'rechazado' : 'info'}"
                    style="margin-left:.5rem">${o.estado}</span>
            </div>
            <div style="font-size:.85rem;color:#888">
              <fmt:formatDate value="${o.fechaOrden}" pattern="dd/MM/yyyy HH:mm"/>
            </div>
          </div>
          <div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:.75rem">
            <p style="font-size:.9rem;color:#555">
              Total:
              <strong style="color:var(--azul)">
                <fmt:formatNumber value="${o.total}" type="currency" currencyCode="COP" maxFractionDigits="0"/>
              </strong>
            </p>
            <a href="${ctx}/recibo?orden=${o.idOrden}" target="_blank"
               class="btn btn-outline btn-sm">🧾 Ver recibo</a>
          </div>
        </div>
        </c:forEach>
      </div>
    </c:otherwise>
  </c:choose>
</div>
<script src="${pageContext.request.contextPath}/js/nirami.js"></script>
</body>
</html>
