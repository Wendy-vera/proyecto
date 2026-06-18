<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Mi Perfil — Nirami</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/nirami.css">
</head>
<body>
<%@ include file="/jsp/comun/header.jsp" %>
<div class="layout">
  <aside class="sidebar">
    <div class="sidebar__title">Mi tienda</div>
    <a class="sidebar__link" href="${ctx}/vendedor/dashboard">📊 Dashboard</a>
    <a class="sidebar__link" href="${ctx}/vendedor/productos">🧶 Mis productos</a>
    <a class="sidebar__link" href="${ctx}/vendedor/productos/nuevo">➕ Nuevo producto</a>
    <div class="sidebar__title">Ventas</div>
    <a class="sidebar__link" href="${ctx}/vendedor/ventas">📋 Historial de ventas</a>
    <a class="sidebar__link" href="${ctx}/vendedor/pagos">💳 Mis pagos</a>
    <div class="sidebar__title">Cuenta</div>
    <a class="sidebar__link active" href="${ctx}/vendedor/perfil">👤 Mi perfil</a>
    <a class="sidebar__link" href="${ctx}/logout">🚪 Cerrar sesión</a>
  </aside>
  <main class="content">
    <h1 style="margin-bottom:1.5rem">👤 Mi perfil</h1>
    <c:if test="${param.msg == 'ok'}"><div class="alert alert-success">✅ Perfil actualizado.</div></c:if>
    <c:if test="${not empty error}"><div class="alert alert-danger">${error}</div></c:if>

    <div class="card" style="max-width:560px;display:flex;gap:2rem;align-items:flex-start;flex-wrap:wrap">
      <%-- Foto --%>
      <div style="text-align:center">
        <c:choose>
          <c:when test="${not empty perfil.fotoPerfil}">
            <img src="${ctx}/${perfil.fotoPerfil}" alt="Foto"
                 style="width:100px;height:100px;border-radius:50%;object-fit:cover;border:3px solid var(--naranja)">
          </c:when>
          <c:otherwise>
            <div style="width:100px;height:100px;border-radius:50%;background:var(--gris);display:grid;place-items:center;font-size:2.5rem;border:3px solid var(--naranja)">👤</div>
          </c:otherwise>
        </c:choose>
        <span class="badge badge-${perfil.estado == 'ACTIVO' ? 'activo' : 'suspendido'}"
              style="margin-top:.5rem;display:block">${perfil.estado}</span>
      </div>
      <%-- Form --%>
      <form method="post" action="${ctx}/vendedor/perfil/actualizar"
            enctype="multipart/form-data" style="flex:1;min-width:260px">
        <div class="form-group">
          <label>Nombre</label>
          <input type="text" name="nombre" class="form-control"
                 value="${perfil.nombre}" required>
        </div>
        <div class="form-group">
          <label>Correo</label>
          <input type="email" class="form-control" value="${perfil.correo}" disabled
                 style="opacity:.6;cursor:not-allowed">
          <small style="color:#888;font-size:.78rem">El correo no se puede cambiar.</small>
        </div>
        <div class="form-group">
          <label>Teléfono</label>
          <input type="tel" name="telefono" class="form-control" value="${perfil.telefono}">
        </div>
        <div class="form-group">
          <label>Foto de perfil</label>
          <input type="file" name="foto" class="form-control"
                 accept="image/jpeg,image/png,image/webp" data-preview="fotoPreview">
          <img id="fotoPreview" src="#" alt="" class="img-preview" style="display:none">
        </div>
        <p style="font-size:.8rem;color:#888;margin-bottom:1rem">
          Miembro desde: <fmt:formatDate value="${perfil.fechaRegistro}" pattern="dd/MM/yyyy"/>
        </p>
        <button type="submit" class="btn btn-primary">💾 Guardar cambios</button>
      </form>
    </div>
  </main>
</div>
<script src="${pageContext.request.contextPath}/js/nirami.js"></script>
</body>
</html>
