<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1">
  <title>${producto.nombre} — Nirami</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/nirami.css">
</head>
<body>
<%@ include file="/jsp/comun/header.jsp" %>

<div class="container" style="padding-top:2rem;padding-bottom:3rem">

  <%-- Breadcrumb --%>
  <nav style="font-size:.85rem;color:#888;margin-bottom:1.5rem">
    <a href="${ctx}/tienda" style="color:var(--azul)">Tienda</a>
    › <a href="${ctx}/tienda?cat=${producto.idCategoria}" style="color:var(--azul)">${producto.categoriaNombre}</a>
    › ${producto.nombre}
  </nav>

  <%-- Layout detalle --%>
  <div style="display:grid;grid-template-columns:1fr 1fr;gap:3rem;align-items:start">

    <%-- Galería de imágenes --%>
    <div>
      <c:choose>
        <c:when test="${not empty producto.imagenPrincipal}">
          <img id="imgPrincipal" src="${ctx}/${producto.imagenPrincipal}"
               alt="${producto.nombre}"
               style="width:100%;aspect-ratio:1;object-fit:cover;border-radius:var(--radio-lg);box-shadow:var(--sombra-md)">
        </c:when>
        <c:otherwise>
          <div style="width:100%;aspect-ratio:1;background:var(--gris);border-radius:var(--radio-lg);display:grid;place-items:center;font-size:4rem">🧶</div>
        </c:otherwise>
      </c:choose>

      <%-- Miniaturas --%>
      <c:if test="${not empty producto.imagenes && producto.imagenes.size() > 1}">
        <div style="display:flex;gap:.5rem;margin-top:.75rem;flex-wrap:wrap">
          <c:forEach var="img" items="${producto.imagenes}">
            <img src="${ctx}/${img}" alt=""
                 onclick="document.getElementById('imgPrincipal').src=this.src"
                 style="width:64px;height:64px;object-fit:cover;border-radius:8px;border:2px solid var(--gris);cursor:pointer;transition:border-color .2s"
                 onmouseover="this.style.borderColor='var(--naranja)'"
                 onmouseout="this.style.borderColor='var(--gris)'">
          </c:forEach>
        </div>
      </c:if>
    </div>

    <%-- Información y compra --%>
    <div>
      <span class="badge badge-info">${producto.categoriaNombre}</span>
      <h1 style="margin:.6rem 0 .3rem">${producto.nombre}</h1>
      <p style="color:#888;font-size:.9rem;margin-bottom:1rem">
        Creado por <strong>${producto.vendedorNombre}</strong> ·
        ${producto.vistas} vistas
      </p>

      <p style="font-size:2rem;font-weight:700;color:var(--azul);margin-bottom:1rem">
        <fmt:formatNumber value="${producto.precio}" type="currency"
                          currencyCode="COP" maxFractionDigits="0"/>
      </p>

      <%-- Stock --%>
      <p style="font-size:.88rem;margin-bottom:1.5rem;color:${producto.stock <= 5 ? '#e74c3c' : '#555'}">
        <c:choose>
          <c:when test="${producto.stock == 0}">❌ Sin stock disponible</c:when>
          <c:when test="${producto.stock <= 5}">⚠️ ¡Últimas ${producto.stock} unidades!</c:when>
          <c:otherwise>✅ En stock (${producto.stock} disponibles)</c:otherwise>
        </c:choose>
      </p>

      <%-- Descripción --%>
      <div style="background:var(--blanco);border-radius:var(--radio-sm);padding:1rem;margin-bottom:1.5rem;font-size:.92rem;line-height:1.7">
        ${producto.descripcion}
      </div>

      <%-- Acciones cliente autenticado --%>
      <c:choose>
        <c:when test="${sessionScope.usuarioSesion.rol == 'CLIENTE' && producto.stock > 0}">
          <%-- Selector de cantidad --%>
          <div style="display:flex;align-items:center;gap:.75rem;margin-bottom:1rem">
            <label style="font-weight:500">Cantidad:</label>
            <button id="qty-minus" class="btn btn-outline btn-sm" style="padding:.3rem .8rem">−</button>
            <input id="qty-input" type="number" value="1" min="1" max="${producto.stock}"
                   style="width:60px;text-align:center;border:2px solid var(--gris);border-radius:8px;padding:.4rem">
            <button id="qty-plus" class="btn btn-outline btn-sm" style="padding:.3rem .8rem">+</button>
          </div>

          <div style="display:flex;gap:.75rem;flex-wrap:wrap;margin-bottom:1rem">
            <form method="post" action="${ctx}/cliente/carrito/agregar" id="formCarrito">
              <input type="hidden" name="idProducto" value="${producto.idProducto}">
              <input type="hidden" name="redir"      value="${ctx}/cliente/carrito">
              <input type="hidden" id="cantidadInput" name="cantidad" value="1">
              <button type="submit" class="btn btn-primary"
                      style="font-size:1rem;padding:.7rem 1.5rem">
                🛒 Añadir al carrito
              </button>
            </form>

            <button class="btn btn-outline btn-favorito ${esFavorito ? 'activo' : ''}"
                    data-id="${producto.idProducto}"
                    data-ctx="${ctx}"
                    style="font-size:1rem;padding:.7rem 1rem"
                    title="${esFavorito ? 'Quitar de favoritos' : 'Añadir a favoritos'}">
              ${esFavorito ? '❤️' : '🤍'}
            </button>
          </div>

          <%-- Compra directa --%>
          <form method="post" action="${ctx}/cliente/carrito/agregar"
                id="formCompraDirecta">
            <input type="hidden" name="idProducto" value="${producto.idProducto}">
            <input type="hidden" name="redir"      value="${ctx}/cliente/checkout">
            <input type="hidden" id="cantidadDirecta" name="cantidad" value="1">
            <button type="submit" class="btn btn-secondary btn-full"
                    style="font-size:.95rem;padding:.7rem">
              ⚡ Comprar ahora
            </button>
          </form>
        </c:when>
        <c:when test="${empty sessionScope.usuarioSesion}">
          <a href="${ctx}/login" class="btn btn-primary btn-full"
             style="font-size:1rem;padding:.75rem;justify-content:center">
            Inicia sesión para comprar
          </a>
        </c:when>
        <c:when test="${producto.stock == 0}">
          <button class="btn btn-outline btn-full" disabled
                  style="font-size:1rem;padding:.75rem;justify-content:center;opacity:.5">
            Sin stock disponible
          </button>
        </c:when>
      </c:choose>
    </div>
  </div>

  <%-- Productos relacionados --%>
  <c:if test="${not empty relacionados}">
    <section style="margin-top:3rem">
      <h2 style="margin-bottom:1.5rem">También te puede gustar</h2>
      <div class="productos-grid">
        <c:forEach var="p" items="${relacionados}" end="3">
          <c:if test="${p.idProducto != producto.idProducto}">
            <c:set var="prod" value="${p}" scope="request"/>
            <%@ include file="/jsp/comun/productoCard.jsp" %>
          </c:if>
        </c:forEach>
      </div>
    </section>
  </c:if>
</div>

<%
    try {
        dao.CategoriaDAO _cdf = new dao.CategoriaDAO();
        pageContext.setAttribute("categoriaFooter", _cdf.listarActivas());
    } catch (Exception ignored) {}
%>
<%@ include file="/jsp/comun/footer.jsp" %>

<script src="${pageContext.request.contextPath}/js/nirami.js"></script>
const qtyInput = document.getElementById('qty-input');
if (qtyInput) {
    qtyInput.addEventListener('input', () => {
        const v = Math.max(1, Math.min(parseInt(qtyInput.value) || 1, parseInt(qtyInput.max)));
        qtyInput.value = v;
        const ci = document.getElementById('cantidadInput');
        const cd = document.getElementById('cantidadDirecta');
        if (ci) ci.value = v;
        if (cd) cd.value = v;
    });
    // Reutilizar qty-minus / qty-plus del nirami.js y disparar el event
    ['qty-minus','qty-plus'].forEach(id => {
        const btn = document.getElementById(id);
        if (btn) btn.addEventListener('click', () => {
            setTimeout(() => qtyInput.dispatchEvent(new Event('input')), 0);
        });
    });
}
</script>
</body>
</html>
<script>
// Sincronizar cantidad con los inputs ocultos
const qtyInput = document.getElementById('qty-input');
if (qtyInput) {
    qtyInput.addEventListener('input', () => {
        const v = Math.max(1, Math.min(parseInt(qtyInput.value) || 1, parseInt(qtyInput.max)));
        qtyInput.value = v;
        const ci = document.getElementById('cantidadInput');
        const cd = document.getElementById('cantidadDirecta');
        if (ci) ci.value = v;
        if (cd) cd.value = v;
    });
    ['qty-minus','qty-plus'].forEach(id => {
        const btn = document.getElementById(id);
        if (btn) btn.addEventListener('click', () => {
            setTimeout(() => qtyInput.dispatchEvent(new Event('input')), 0);
        });
    });
}
</script>
</body>
</html>
