<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Mis favoritos — Nirami</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/nirami.css">
</head>
<body>
<%@ include file="/jsp/comun/header.jsp" %>
<div class="container" style="padding-top:2rem;padding-bottom:3rem">
  <h1 style="margin-bottom:1.5rem">❤️ Mis favoritos
    <span style="font-size:.9rem;font-weight:400;color:#888">(${favoritos.size()})</span>
  </h1>
  <c:choose>
    <c:when test="${empty favoritos}">
      <div class="card" style="text-align:center;padding:4rem;color:#888">
        <p style="font-size:3rem">🤍</p>
        <p>No tienes productos guardados como favoritos.</p>
        <a href="${ctx}/tienda" class="btn btn-primary" style="margin-top:1rem">Explorar tienda</a>
      </div>
    </c:when>
    <c:otherwise>
      <div class="productos-grid">
        <c:forEach var="p" items="${favoritos}">
          <c:set var="prod" value="${p}" scope="request"/>
          <%@ include file="/jsp/comun/productoCard.jsp" %>
        </c:forEach>
      </div>
    </c:otherwise>
  </c:choose>
</div>
<script src="${pageContext.request.contextPath}/js/nirami.js"></script>
</body>
</html>
