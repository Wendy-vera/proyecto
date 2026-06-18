<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Nirami — Artesanías colombianas</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/nirami.css">
</head>
<body>

<%@ include file="/jsp/comun/header.jsp" %>

<%-- ── Hero ────────────────────────────────────────────── --%>
<section class="hero">
  <h1>Arte colombiano hecho a mano</h1>
  <p>Descubre tejidos, bordados, manillas, llaveros y mucho más, creados por artesanos de todo el país.</p>
  <div class="hero__btns">
    <a href="#catalogo" class="btn btn-primary" style="font-size:1rem;padding:.7rem 2rem">
      Ver catálogo
    </a>
    <c:if test="${sessionScope.usuarioSesion == null}">
      <a href="${ctx}/registro" class="btn btn-outline"
         style="color:#fff;border-color:#fff;font-size:1rem;padding:.7rem 2rem">
        Vender mis artesanías
      </a>
    </c:if>
  </div>
</section>

<%-- ── Categorías ────────────────────────────────────────── --%>
<section style="background:#fff;padding:3rem 0">
  <div class="container">
    <h2 style="margin-bottom:1.5rem">Categorías</h2>
    <div style="display:flex;gap:1rem;flex-wrap:wrap">
      <a href="${ctx}/tienda" class="btn ${empty catSeleccionada || catSeleccionada == 0 ? 'btn-primary' : 'btn-outline'}">
        Todas
      </a>
      <c:forEach var="cat" items="${categorias}">
        <a href="${ctx}/tienda?cat=${cat.idCategoria}"
           class="btn ${catSeleccionada == cat.idCategoria ? 'btn-primary' : 'btn-outline'}">
          ${cat.nombre}
          <span style="font-size:.75rem;opacity:.7">(${cat.totalProductos})</span>
        </a>
      </c:forEach>
    </div>
  </div>
</section>

<%-- ── Más vistos (sección landing) ─────────────────────── --%>
<c:if test="${empty busqueda && (empty catSeleccionada || catSeleccionada == 0)}">
<section style="padding:3rem 0;background:var(--blanco)">
  <div class="container">
    <h2 style="margin-bottom:1.5rem">🔥 Más populares</h2>
    <div class="productos-grid">
      <c:forEach var="p" items="${masVistos}">
        <%@ include file="/jsp/comun/productoCard.jsp" %>
      </c:forEach>
    </div>
  </div>
</section>
</c:if>

<%-- ── Catálogo completo ──────────────────────────────────── --%>
<section id="catalogo" style="padding:3rem 0">
  <div class="container">

    <%-- Filtros --%>
    <div style="display:flex;align-items:center;justify-content:space-between;flex-wrap:wrap;gap:1rem;margin-bottom:1.5rem">
      <h2>
        <c:choose>
          <c:when test="${not empty busqueda}">Resultados para "${busqueda}"</c:when>
          <c:otherwise>Catálogo</c:otherwise>
        </c:choose>
        <span style="font-size:1rem;font-weight:400;color:#888">(${productos.size()} productos)</span>
      </h2>

      <form method="get" action="${ctx}/tienda" style="display:flex;gap:.5rem;align-items:center">
        <c:if test="${not empty catSeleccionada && catSeleccionada != 0}">
          <input type="hidden" name="cat" value="${catSeleccionada}">
        </c:if>
        <c:if test="${not empty busqueda}">
          <input type="hidden" name="q" value="${busqueda}">
        </c:if>
        <select name="orden" class="form-control" style="width:auto" onchange="this.form.submit()">
          <option value=""          ${empty orden ? 'selected' : ''}>Más reciente</option>
          <option value="popular"   ${orden == 'popular'    ? 'selected' : ''}>Más popular</option>
          <option value="precio_asc"  ${orden == 'precio_asc'  ? 'selected' : ''}>Precio: menor a mayor</option>
          <option value="precio_desc" ${orden == 'precio_desc' ? 'selected' : ''}>Precio: mayor a menor</option>
        </select>
      </form>
    </div>

    <%-- Grid --%>
    <c:choose>
      <c:when test="${empty productos}">
        <div style="text-align:center;padding:4rem;color:#888">
          <p style="font-size:3rem">🧶</p>
          <p>No hay productos disponibles con estos filtros.</p>
          <a href="${ctx}/tienda" class="btn btn-primary" style="margin-top:1rem">Ver todo</a>
        </div>
      </c:when>
      <c:otherwise>
        <div class="productos-grid">
          <c:forEach var="p" items="${productos}">
            <c:set var="prod" value="${p}" scope="request"/>
            <%@ include file="/jsp/comun/productoCard.jsp" %>
          </c:forEach>
        </div>
      </c:otherwise>
    </c:choose>

  </div>
</section>

<%-- Footer --%>
<%
    try {
        dao.CategoriaDAO _cd = new dao.CategoriaDAO();
        pageContext.setAttribute("categoriaFooter", _cd.listarActivas());
    } catch (Exception ignored) {}
%>
<%@ include file="/jsp/comun/footer.jsp" %>

<script src="${pageContext.request.contextPath}/js/nirami.js"></script>
</body>
</html>
