<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Notificaciones — Nirami</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/nirami.css">
</head>
<body>
<%@ include file="/jsp/comun/header.jsp" %>
<div class="container" style="padding-top:2rem;padding-bottom:3rem;max-width:720px">
  <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:1.5rem">
    <h1>🔔 Notificaciones</h1>
    <button onclick="marcarTodas()" class="btn btn-outline btn-sm">✅ Marcar todas como leídas</button>
  </div>

  <c:choose>
    <c:when test="${empty notificaciones}">
      <div class="card" style="text-align:center;padding:3rem;color:#888">
        <p style="font-size:2.5rem">🔔</p>
        <p>No tienes notificaciones.</p>
      </div>
    </c:when>
    <c:otherwise>
      <div style="display:flex;flex-direction:column;gap:.6rem">
        <c:forEach var="n" items="${notificaciones}">
        <div class="card" style="padding:1rem 1.2rem;
             border-left:4px solid ${n.tipo == 'EXITO' ? 'var(--turquesa)' :
                                     n.tipo == 'ERROR' ? '#e74c3c' :
                                     n.tipo == 'ADVERTENCIA' ? '#ffc107' : 'var(--azul)'};
             opacity:${n.leida ? '0.6' : '1'}">
          <div style="display:flex;justify-content:space-between;gap:1rem;align-items:flex-start">
            <p style="font-size:.9rem">${n.mensaje}</p>
            <span style="font-size:.78rem;color:#aaa;white-space:nowrap">
              <fmt:formatDate value="${n.fecha}" pattern="dd/MM HH:mm"/>
            </span>
          </div>
          <c:if test="${not n.leida}">
            <span style="display:inline-block;width:8px;height:8px;border-radius:50%;background:var(--azul);margin-top:.3rem"></span>
          </c:if>
        </div>
        </c:forEach>
      </div>
    </c:otherwise>
  </c:choose>
</div>
<script src="${pageContext.request.contextPath}/js/nirami.js"></script>
<script>
async function marcarTodas() {
    const ctx = '${pageContext.request.contextPath}';
    await fetch(ctx + '/notificaciones', { method: 'POST' });
    location.reload();
}
</script>
</body>
</html>
