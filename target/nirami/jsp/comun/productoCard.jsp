<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%--
  Tarjeta de producto reutilizable.
  Requiere variable "p" (o "prod") de tipo Producto en scope.
  Si no hay 'p', usa 'prod'.
--%>
<c:if test="${empty p}"><c:set var="p" value="${prod}"/></c:if>

<article class="producto-card">
  <a href="${pageContext.request.contextPath}/producto?id=${p.idProducto}">
    <c:choose>
      <c:when test="${not empty p.imagenPrincipal}">
        <img class="producto-card__img"
             src="${pageContext.request.contextPath}/${p.imagenPrincipal}"
             alt="${p.nombre}" loading="lazy">
      </c:when>
      <c:otherwise>
        <div class="producto-card__img-placeholder">🧶</div>
      </c:otherwise>
    </c:choose>
  </a>

  <div class="producto-card__body">
    <span class="producto-card__cat">${p.categoriaNombre}</span>
    <a href="${pageContext.request.contextPath}/producto?id=${p.idProducto}">
      <h3 class="producto-card__name">${p.nombre}</h3>
    </a>
    <p class="producto-card__vend">por ${p.vendedorNombre}</p>
    <p class="producto-card__precio">
      <fmt:formatNumber value="${p.precio}" type="currency" currencyCode="COP"
                        maxFractionDigits="0"/>
    </p>
  </div>

  <div class="producto-card__actions">
    <a href="${pageContext.request.contextPath}/producto?id=${p.idProducto}"
       class="btn btn-secondary btn-sm" style="flex:1;justify-content:center">
      Ver detalle
    </a>
    <c:if test="${sessionScope.usuarioSesion.rol == 'CLIENTE'}">
      <button class="btn btn-outline btn-sm btn-favorito"
              data-id="${p.idProducto}"
              data-ctx="${pageContext.request.contextPath}"
              title="Añadir a favoritos"
              style="padding:.35rem .7rem">
        ❤️
      </button>
    </c:if>
  </div>
</article>
