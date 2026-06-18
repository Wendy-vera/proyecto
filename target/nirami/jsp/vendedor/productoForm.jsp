<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>${empty producto ? 'Nuevo producto' : 'Editar producto'} — Nirami</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/nirami.css">
</head>
<body>
<%@ include file="/jsp/comun/header.jsp" %>
<div class="layout">

  <aside class="sidebar">
    <div class="sidebar__title">Mi tienda</div>
    <a class="sidebar__link" href="${ctx}/vendedor/dashboard">📊 Dashboard</a>
    <a class="sidebar__link active" href="${ctx}/vendedor/productos">🧶 Mis productos</a>
    <a class="sidebar__link" href="${ctx}/vendedor/productos/nuevo">➕ Nuevo producto</a>
    <div class="sidebar__title">Ventas</div>
    <a class="sidebar__link" href="${ctx}/vendedor/ventas">📋 Historial de ventas</a>
    <a class="sidebar__link" href="${ctx}/vendedor/pagos">💳 Mis pagos</a>
    <div class="sidebar__title">Cuenta</div>
    <a class="sidebar__link" href="${ctx}/vendedor/perfil">👤 Mi perfil</a>
    <a class="sidebar__link" href="${ctx}/logout">🚪 Cerrar sesión</a>
  </aside>

  <main class="content">
    <div style="display:flex;align-items:center;gap:1rem;margin-bottom:1.5rem">
      <a href="${ctx}/vendedor/productos" class="btn btn-outline btn-sm">← Volver</a>
      <h1>${empty producto ? '➕ Nuevo producto' : '✏️ Editar producto'}</h1>
    </div>

    <c:if test="${not empty error}">
      <div class="alert alert-danger">${error}</div>
    </c:if>

    <c:if test="${not empty producto}">
      <div class="alert alert-warning">
        ⚠️ Al editar el producto, quedará en estado <strong>PENDIENTE</strong> hasta ser revisado nuevamente por el administrador.
      </div>
    </c:if>

    <div class="card" style="max-width:680px">
      <form method="post" action="${ctx}/vendedor/productos/guardar"
            enctype="multipart/form-data">
        <input type="hidden" name="idProducto"
               value="${empty producto ? 0 : producto.idProducto}">

        <div class="form-group">
          <label for="nombre">Nombre del producto *</label>
          <input type="text" id="nombre" name="nombre" class="form-control"
                 value="${producto.nombre}" required maxlength="150"
                 placeholder="Ej: Mochila wayuu artesanal">
        </div>

        <div class="form-group">
          <label for="descripcion">Descripción *</label>
          <textarea id="descripcion" name="descripcion" class="form-control"
                    rows="4" required
                    placeholder="Describe los materiales, técnica y detalles de tu artesanía...">${producto.descripcion}</textarea>
        </div>

        <div style="display:grid;grid-template-columns:1fr 1fr;gap:1rem">
          <div class="form-group">
            <label for="precio">Precio (COP) *</label>
            <input type="number" id="precio" name="precio" class="form-control"
                   value="${producto.precio}" required min="1" step="100"
                   placeholder="35000">
          </div>
          <div class="form-group">
            <label for="stock">Stock disponible *</label>
            <input type="number" id="stock" name="stock" class="form-control"
                   value="${producto.stock}" required min="0"
                   placeholder="10">
          </div>
        </div>

        <div class="form-group">
          <label for="idCategoria">Categoría *</label>
          <select id="idCategoria" name="idCategoria" class="form-control" required>
            <option value="">— Selecciona una categoría —</option>
            <c:forEach var="cat" items="${categorias}">
              <option value="${cat.idCategoria}"
                ${producto.idCategoria == cat.idCategoria ? 'selected' : ''}>
                ${cat.nombre}
              </option>
            </c:forEach>
          </select>
        </div>

        <div class="form-group">
          <label for="imagen">Imagen del producto</label>
          <%-- Vista previa si ya tiene imagen --%>
          <c:if test="${not empty producto.imagenPrincipal}">
            <div style="margin-bottom:.75rem">
              <p style="font-size:.8rem;color:#888;margin-bottom:.3rem">Imagen actual:</p>
              <img src="${ctx}/${producto.imagenPrincipal}" alt="Imagen actual"
                   style="width:120px;height:120px;object-fit:cover;border-radius:10px;border:2px solid var(--gris)">
            </div>
          </c:if>
          <c:if test="${not empty producto.imagenes}">
            <div style="display:flex;gap:.5rem;flex-wrap:wrap;margin-bottom:.75rem">
              <c:forEach var="img" items="${producto.imagenes}">
                <img src="${ctx}/${img}" alt=""
                     style="width:60px;height:60px;object-fit:cover;border-radius:6px;border:1px solid var(--gris)">
              </c:forEach>
            </div>
          </c:if>
          <input type="file" id="imagen" name="imagen" class="form-control"
                 accept="image/jpeg,image/png,image/webp"
                 data-preview="imgPreview">
          <img id="imgPreview" src="#" alt="Vista previa"
               class="img-preview" style="display:none">
          <small style="color:#888;font-size:.78rem">JPG, PNG o WEBP — máx. 5 MB. Vista previa antes de guardar.</small>
        </div>

        <div style="display:flex;gap:1rem;margin-top:1rem">
          <button type="submit" class="btn btn-primary">
            ${empty producto ? '🚀 Crear y enviar a revisión' : '💾 Guardar cambios'}
          </button>
          <a href="${ctx}/vendedor/productos" class="btn btn-outline">Cancelar</a>
        </div>
      </form>
    </div>
  </main>
</div>
<script src="${pageContext.request.contextPath}/js/nirami.js"></script>
</body>
</html>
