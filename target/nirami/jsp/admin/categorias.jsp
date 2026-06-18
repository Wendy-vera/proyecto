<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Categorías — Admin Nirami</title>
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
    <a class="sidebar__link" href="${ctx}/admin/productos/pendientes">⏳ Pendientes</a>
    <a class="sidebar__link active" href="${ctx}/admin/categorias">🏷️ Categorías</a>
    <div class="sidebar__title">Usuarios</div>
    <a class="sidebar__link" href="${ctx}/admin/vendedores">🎨 Vendedores</a>
    <a class="sidebar__link" href="${ctx}/admin/clientes">🛒 Clientes</a>
    <div class="sidebar__title">Ventas</div>
    <a class="sidebar__link" href="${ctx}/admin/ordenes">💰 Órdenes</a>
    <div class="sidebar__title">Cuenta</div>
    <a class="sidebar__link" href="${ctx}/logout">🚪 Cerrar sesión</a>
  </aside>

  <main class="content">
    <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:1.5rem">
      <h1>🏷️ Categorías</h1>
      <a href="${ctx}/admin/categorias/nueva" class="btn btn-primary">+ Nueva categoría</a>
    </div>

    <c:if test="${param.msg == 'ok'}">
      <div class="alert alert-success">✅ Operación realizada correctamente.</div>
    </c:if>
    <c:if test="${param.msg == 'tiene_productos'}">
      <div class="alert alert-warning">⚠️ No se puede eliminar: la categoría tiene productos asociados. Puedes suspenderla.</div>
    </c:if>
    <c:if test="${param.msg == 'eliminado'}">
      <div class="alert alert-success">🗑️ Categoría eliminada.</div>
    </c:if>

    <div class="table-wrap">
      <table>
        <thead>
          <tr>
            <th>#</th><th>Imagen</th><th>Nombre</th><th>Descripción</th>
            <th>Productos</th><th>Estado</th><th>Creada</th><th>Acciones</th>
          </tr>
        </thead>
        <tbody>
          <c:forEach var="cat" items="${categorias}">
          <tr>
            <td>${cat.idCategoria}</td>
            <td>
              <c:choose>
                <c:when test="${not empty cat.imagen}">
                  <img src="${ctx}/${cat.imagen}" alt="${cat.nombre}"
                       style="width:48px;height:48px;object-fit:cover;border-radius:8px">
                </c:when>
                <c:otherwise>
                  <div style="width:48px;height:48px;background:var(--gris);border-radius:8px;display:grid;place-items:center">🏷️</div>
                </c:otherwise>
              </c:choose>
            </td>
            <td><strong>${cat.nombre}</strong></td>
            <td style="max-width:200px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">${cat.descripcion}</td>
            <td style="text-align:center">
              <span class="badge ${cat.totalProductos > 0 ? 'badge-aprobado' : 'badge-info'}">
                ${cat.totalProductos}
              </span>
            </td>
            <td>
              <span class="badge ${cat.estado == 'ACTIVA' ? 'badge-activo' : 'badge-suspendido'}">
                ${cat.estado}
              </span>
            </td>
            <td style="white-space:nowrap;font-size:.82rem;color:#888">
              <fmt:formatDate value="${cat.fechaCreacion}" pattern="dd/MM/yyyy"/>
            </td>
            <td>
              <div style="display:flex;gap:.4rem;flex-wrap:wrap">
                <a href="${ctx}/admin/categorias/editar?id=${cat.idCategoria}"
                   class="btn btn-outline btn-sm">✏️ Editar</a>

                <%-- Suspender / Activar --%>
                <form method="post" action="${ctx}/admin/categorias/estado">
                  <input type="hidden" name="id"     value="${cat.idCategoria}">
                  <input type="hidden" name="estado" value="${cat.estado == 'ACTIVA' ? 'SUSPENDIDA' : 'ACTIVA'}">
                  <button class="btn btn-sm ${cat.estado == 'ACTIVA' ? 'btn-danger' : 'btn-secondary'}">
                    ${cat.estado == 'ACTIVA' ? '⏸ Suspender' : '▶ Activar'}
                  </button>
                </form>

                <%-- Eliminar solo si no tiene productos --%>
                <c:if test="${cat.totalProductos == 0}">
                  <form method="post" action="${ctx}/admin/categorias/eliminar"
                        data-confirm="¿Eliminar la categoría '${cat.nombre}'? Esta acción no se puede deshacer.">
                    <input type="hidden" name="id" value="${cat.idCategoria}">
                    <button class="btn btn-danger btn-sm">🗑️ Eliminar</button>
                  </form>
                </c:if>
              </div>
            </td>
          </tr>
          </c:forEach>
          <c:if test="${empty categorias}">
            <tr><td colspan="8" style="text-align:center;color:#888;padding:2rem">No hay categorías creadas.</td></tr>
          </c:if>
        </tbody>
      </table>
    </div>
  </main>
</div>
<script src="${pageContext.request.contextPath}/js/nirami.js"></script>
</body>
</html>
