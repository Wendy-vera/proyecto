<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Editar Producto — Admin Nirami</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/nirami.css">
</head>
<body>
<%@ include file="/jsp/comun/header.jsp" %>
<div class="layout">
  <aside class="sidebar">
    <div class="sidebar__title">Principal</div>
    <a class="sidebar__link" href="${ctx}/admin/dashboard">📊 Dashboard</a>
    <div class="sidebar__title">Catálogo</div>
    <a class="sidebar__link active" href="${ctx}/admin/productos">📦 Productos</a>
    <a class="sidebar__link" href="${ctx}/admin/productos/pendientes">⏳ Pendientes</a>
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
    <div style="display:flex;align-items:center;gap:1rem;margin-bottom:1.5rem">
      <a href="${ctx}/admin/productos" class="btn btn-outline btn-sm">← Volver</a>
      <h1>✏️ Editar producto</h1>
    </div>

    <c:if test="${not empty error}">
      <div class="alert alert-danger">${error}</div>
    </c:if>

    <div class="card" style="max-width:700px">
      <form method="post" action="${ctx}/admin/productos/editarAdmin"
            enctype="multipart/form-data">
        <input type="hidden" name="idProducto" value="${producto.idProducto}">

        <div style="display:grid;grid-template-columns:1fr 1fr;gap:1rem">
          <div class="form-group" style="grid-column:1/-1">
            <label>Nombre *</label>
            <input type="text" name="nombre" class="form-control"
                   value="${producto.nombre}" required maxlength="150">
          </div>
          <div class="form-group" style="grid-column:1/-1">
            <label>Descripción *</label>
            <textarea name="descripcion" class="form-control" rows="4" required>${producto.descripcion}</textarea>
          </div>
          <div class="form-group">
            <label>Precio (COP) *</label>
            <input type="number" name="precio" class="form-control"
                   value="${producto.precio}" required min="1" step="100">
          </div>
          <div class="form-group">
            <label>Stock *</label>
            <input type="number" name="stock" class="form-control"
                   value="${producto.stock}" required min="0">
          </div>
          <div class="form-group" style="grid-column:1/-1">
            <label>Categoría *</label>
            <select name="idCategoria" class="form-control" required>
              <option value="">— Selecciona —</option>
              <c:forEach var="cat" items="${categorias}">
                <option value="${cat.idCategoria}"
                  ${producto.idCategoria == cat.idCategoria ? 'selected' : ''}>
                  ${cat.nombre}
                </option>
              </c:forEach>
            </select>
          </div>
          <div class="form-group" style="grid-column:1/-1">
            <label>Estado</label>
            <select name="estadoProducto" class="form-control">
              <option value="APROBADO"   ${producto.estado == 'APROBADO'   ? 'selected' : ''}>✅ Aprobado</option>
              <option value="PENDIENTE"  ${producto.estado == 'PENDIENTE'  ? 'selected' : ''}>⏳ Pendiente</option>
              <option value="RECHAZADO"  ${producto.estado == 'RECHAZADO'  ? 'selected' : ''}>❌ Rechazado</option>
              <option value="SUSPENDIDO" ${producto.estado == 'SUSPENDIDO' ? 'selected' : ''}>⏸ Suspendido</option>
            </select>
          </div>
          <div class="form-group" style="grid-column:1/-1">
            <label>Imagen del producto</label>
            <c:if test="${not empty producto.imagenPrincipal}">
              <div style="margin-bottom:.5rem">
                <img src="${ctx}/${producto.imagenPrincipal}"
                     style="width:100px;height:100px;object-fit:cover;border-radius:8px;border:2px solid var(--gris)">
              </div>
            </c:if>
            <input type="file" name="imagen" class="form-control"
                   accept="image/jpeg,image/png,image/webp" data-preview="imgPrev">
            <img id="imgPrev" src="#" class="img-preview" style="display:none">
          </div>
        </div>

        <div style="display:flex;gap:1rem;margin-top:.5rem">
          <button type="submit" class="btn btn-primary">💾 Guardar cambios</button>
          <a href="${ctx}/admin/productos" class="btn btn-outline">Cancelar</a>
        </div>
      </form>
    </div>
  </main>
</div>
<script src="${pageContext.request.contextPath}/js/nirami.js"></script>
</body>
</html>
