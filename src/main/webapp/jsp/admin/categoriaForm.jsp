<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>${empty categoria ? 'Nueva' : 'Editar'} Categoría — Admin Nirami</title>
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
    <div style="display:flex;align-items:center;gap:1rem;margin-bottom:1.5rem">
      <a href="${ctx}/admin/categorias" class="btn btn-outline btn-sm">← Volver</a>
      <h1>${empty categoria ? 'Nueva categoría' : 'Editar categoría'}</h1>
    </div>

    <c:if test="${not empty error}">
      <div class="alert alert-danger">${error}</div>
    </c:if>

    <div class="card" style="max-width:600px">
      <form method="post" action="${ctx}/admin/categorias/guardar"
            enctype="multipart/form-data">
        <input type="hidden" name="idCategoria"
               value="${empty categoria ? 0 : categoria.idCategoria}">

        <div class="form-group">
          <label for="nombre">Nombre *</label>
          <input type="text" id="nombre" name="nombre" class="form-control"
                 value="${categoria.nombre}" required maxlength="80"
                 placeholder="Ej: Tejidos">
        </div>

        <div class="form-group">
          <label for="descripcion">Descripción</label>
          <textarea id="descripcion" name="descripcion" class="form-control"
                    rows="3" placeholder="Describe brevemente esta categoría...">${categoria.descripcion}</textarea>
        </div>

        <div class="form-group">
          <label for="imagen">Imagen de categoría</label>
          <input type="file" id="imagen" name="imagen" class="form-control"
                 accept="image/jpeg,image/png,image/webp"
                 data-preview="imgPreview">
          <c:if test="${not empty categoria.imagen}">
            <img id="imgPreview" src="${ctx}/${categoria.imagen}"
                 alt="Vista previa" class="img-preview">
          </c:if>
          <c:if test="${empty categoria.imagen}">
            <img id="imgPreview" src="#" alt="Vista previa"
                 class="img-preview" style="display:none">
          </c:if>
          <small style="color:#888;font-size:.78rem">JPG, PNG o WEBP — máx. 5MB</small>
        </div>

        <div style="display:flex;gap:1rem;margin-top:1rem">
          <button type="submit" class="btn btn-primary">
            ${empty categoria ? '➕ Crear categoría' : '💾 Guardar cambios'}
          </button>
          <a href="${ctx}/admin/categorias" class="btn btn-outline">Cancelar</a>
        </div>
      </form>
    </div>
  </main>
</div>
<script src="${pageContext.request.contextPath}/js/nirami.js"></script>
</body>
</html>
