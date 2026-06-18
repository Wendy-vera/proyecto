<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Productos pendientes — Admin Nirami</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/nirami.css">
</head>
<body>
<%@ include file="/jsp/comun/header.jsp" %>
<div class="layout">

  <aside class="sidebar">
    <div class="sidebar__title">Principal</div>
    <a class="sidebar__link" href="${ctx}/admin/dashboard">📊 Dashboard</a>
    <div class="sidebar__title">Catálogo</div>
    <a class="sidebar__link" href="${ctx}/admin/productos">📦 Productos</a>
    <a class="sidebar__link active" href="${ctx}/admin/productos/pendientes">⏳ Pendientes</a>
    <a class="sidebar__link" href="${ctx}/admin/categorias">🏷️ Categorías</a>
    <div class="sidebar__title">Usuarios</div>
    <a class="sidebar__link" href="${ctx}/admin/vendedores">🎨 Vendedores</a>
    <a class="sidebar__link" href="${ctx}/admin/clientes">🛒 Clientes</a>
    <div class="sidebar__title">Ventas</div>
    <a class="sidebar__link" href="${ctx}/admin/ordenes">💰 Órdenes</a>
    <div class="sidebar__title">Cuenta</div>
    <a class="sidebar__link" href="${ctx}/logout">🚪 Cerrar sesión</a>
  </aside>

  <main class="content">
    <h1 style="margin-bottom:1.5rem">⏳ Productos pendientes de revisión
      <span style="font-size:.9rem;font-weight:400;color:#888">(${productos.size()})</span>
    </h1>

    <c:if test="${param.msg == 'ok'}">
      <div class="alert alert-success">✅ Revisión registrada correctamente.</div>
    </c:if>

    <c:choose>
      <c:when test="${empty productos}">
        <div class="card" style="text-align:center;padding:4rem;color:#888">
          <p style="font-size:3rem">🎉</p>
          <p>¡No hay productos pendientes de revisión!</p>
        </div>
      </c:when>
      <c:otherwise>
        <div style="display:grid;gap:1.5rem">
          <c:forEach var="prod" items="${productos}">
          <div class="card" style="display:grid;grid-template-columns:120px 1fr;gap:1.5rem;align-items:start">

            <%-- Imagen --%>
            <div>
              <c:choose>
                <c:when test="${not empty prod.imagenPrincipal}">
                  <img src="${ctx}/${prod.imagenPrincipal}" alt="${prod.nombre}"
                       style="width:120px;height:120px;object-fit:cover;border-radius:10px">
                </c:when>
                <c:otherwise>
                  <div style="width:120px;height:120px;background:var(--gris);border-radius:10px;display:grid;place-items:center;font-size:2.5rem">🧶</div>
                </c:otherwise>
              </c:choose>
            </div>

            <%-- Info y acciones --%>
            <div>
              <div style="display:flex;justify-content:space-between;align-items:start;flex-wrap:wrap;gap:.5rem">
                <div>
                  <h3>${prod.nombre}</h3>
                  <p style="color:#888;font-size:.85rem">
                    por <strong>${prod.vendedorNombre}</strong> ·
                    Categoría: ${prod.categoriaNombre} ·
                    <fmt:formatDate value="${prod.fechaCreacion}" pattern="dd/MM/yyyy"/>
                  </p>
                </div>
                <span class="badge badge-pendiente">PENDIENTE</span>
              </div>

              <p style="margin:.75rem 0;font-size:.9rem;color:#555">${prod.descripcion}</p>

              <div style="display:flex;gap:1.5rem;margin-bottom:1rem;font-size:.9rem">
                <span>💰 <strong>
                  <fmt:formatNumber value="${prod.precio}" type="currency"
                                    currencyCode="COP" maxFractionDigits="0"/>
                </strong></span>
                <span>📦 Stock: <strong>${prod.stock}</strong></span>
              </div>

              <%-- Formulario de revisión --%>
              <details style="margin-top:.5rem">
                <summary style="cursor:pointer;color:var(--azul);font-weight:500;font-size:.9rem">
                  📝 Rechazar con observación
                </summary>
                <form method="post" action="${ctx}/admin/productos/revisar"
                      style="margin-top:.75rem;display:flex;flex-direction:column;gap:.75rem">
                  <input type="hidden" name="idProducto" value="${prod.idProducto}">
                  <input type="hidden" name="accion" value="RECHAZADO">
                  <textarea name="observacion" class="form-control" rows="3"
                            placeholder="Indica el motivo del rechazo para notificar al vendedor..."
                            required></textarea>
                  <button type="submit" class="btn btn-danger btn-sm" style="align-self:start">
                    ❌ Rechazar producto
                  </button>
                </form>
              </details>

              <form method="post" action="${ctx}/admin/productos/revisar"
                    style="margin-top:.75rem">
                <input type="hidden" name="idProducto" value="${prod.idProducto}">
                <input type="hidden" name="accion" value="APROBADO">
                <button type="submit" class="btn btn-secondary">
                  ✅ Aprobar y publicar
                </button>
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
