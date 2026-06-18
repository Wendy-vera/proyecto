<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%--
  Nirami — Footer global.
  Uso: <%@ include file="/jsp/comun/footer.jsp" %>
--%>
<footer style="background:var(--oscuro);color:#aaa;padding:3rem 1.5rem 2rem;margin-top:3rem">
  <div style="max-width:1280px;margin:auto;display:grid;grid-template-columns:repeat(auto-fit,minmax(200px,1fr));gap:2rem">

    <div>
      <p style="font-family:'Suez One',serif;font-size:1.5rem;color:var(--naranja);margin-bottom:.5rem">nirami</p>
      <p style="font-size:.85rem;line-height:1.6">Apoyando el arte artesanal colombiano, un tejido a la vez. 🇨🇴</p>
    </div>

    <div>
      <p style="font-weight:600;color:var(--blanco);margin-bottom:.75rem;font-size:.9rem">Tienda</p>
      <ul style="display:flex;flex-direction:column;gap:.4rem;font-size:.85rem">
        <li><a href="${pageContext.request.contextPath}/tienda" style="color:#aaa;transition:color .2s" onmouseover="this.style.color='var(--naranja)'" onmouseout="this.style.color='#aaa'">Todos los productos</a></li>
        <c:forEach var="cat" items="${categoriaFooter}">
          <li><a href="${pageContext.request.contextPath}/tienda?cat=${cat.idCategoria}" style="color:#aaa;transition:color .2s" onmouseover="this.style.color='var(--naranja)'" onmouseout="this.style.color='#aaa'">${cat.nombre}</a></li>
        </c:forEach>
      </ul>
    </div>

    <div>
      <p style="font-weight:600;color:var(--blanco);margin-bottom:.75rem;font-size:.9rem">Mi cuenta</p>
      <ul style="display:flex;flex-direction:column;gap:.4rem;font-size:.85rem">
        <c:choose>
          <c:when test="${empty sessionScope.usuarioSesion}">
            <li><a href="${pageContext.request.contextPath}/login"    style="color:#aaa;transition:color .2s" onmouseover="this.style.color='var(--naranja)'" onmouseout="this.style.color='#aaa'">Iniciar sesión</a></li>
            <li><a href="${pageContext.request.contextPath}/registro"  style="color:#aaa;transition:color .2s" onmouseover="this.style.color='var(--naranja)'" onmouseout="this.style.color='#aaa'">Crear cuenta</a></li>
          </c:when>
          <c:when test="${sessionScope.usuarioSesion.rol == 'CLIENTE'}">
            <li><a href="${pageContext.request.contextPath}/cliente/perfil"    style="color:#aaa;transition:color .2s" onmouseover="this.style.color='var(--naranja)'" onmouseout="this.style.color='#aaa'">Mi perfil</a></li>
            <li><a href="${pageContext.request.contextPath}/cliente/compras"   style="color:#aaa;transition:color .2s" onmouseover="this.style.color='var(--naranja)'" onmouseout="this.style.color='#aaa'">Mis compras</a></li>
            <li><a href="${pageContext.request.contextPath}/cliente/favoritos" style="color:#aaa;transition:color .2s" onmouseover="this.style.color='var(--naranja)'" onmouseout="this.style.color='#aaa'">Favoritos</a></li>
          </c:when>
          <c:when test="${sessionScope.usuarioSesion.rol == 'VENDEDOR'}">
            <li><a href="${pageContext.request.contextPath}/vendedor/dashboard" style="color:#aaa;transition:color .2s" onmouseover="this.style.color='var(--naranja)'" onmouseout="this.style.color='#aaa'">Mi panel</a></li>
            <li><a href="${pageContext.request.contextPath}/vendedor/productos" style="color:#aaa;transition:color .2s" onmouseover="this.style.color='var(--naranja)'" onmouseout="this.style.color='#aaa'">Mis productos</a></li>
            <li><a href="${pageContext.request.contextPath}/vendedor/ventas"    style="color:#aaa;transition:color .2s" onmouseover="this.style.color='var(--naranja)'" onmouseout="this.style.color='#aaa'">Mis ventas</a></li>
          </c:when>
        </c:choose>
      </ul>
    </div>

    <div>
      <p style="font-weight:600;color:var(--blanco);margin-bottom:.75rem;font-size:.9rem">¿Eres artesano?</p>
      <p style="font-size:.85rem;line-height:1.6;margin-bottom:.75rem">Vende tus creaciones en Nirami y llega a miles de personas que valoran el arte hecho a mano.</p>
      <c:if test="${empty sessionScope.usuarioSesion}">
        <a href="${pageContext.request.contextPath}/registro"
           style="display:inline-block;padding:.45rem 1rem;background:var(--naranja);color:#fff;border-radius:999px;font-size:.85rem;font-weight:600">
          Empieza gratis →
        </a>
      </c:if>
    </div>

  </div>

  <hr style="border:none;border-top:1px solid rgba(255,255,255,.08);margin:2rem 0">
  <p style="text-align:center;font-size:.78rem;color:#555">
    © 2024 Nirami · Artesanías colombianas hechas a mano · Todos los derechos reservados
  </p>
</footer>
