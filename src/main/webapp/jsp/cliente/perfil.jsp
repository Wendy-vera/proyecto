<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Mi perfil — Nirami</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/nirami.css">
</head>
<body>
<%@ include file="/jsp/comun/header.jsp" %>
<div class="container" style="padding-top:2rem;padding-bottom:3rem;max-width:700px">
  <h1 style="margin-bottom:1.5rem">👤 Mi perfil</h1>

  <c:if test="${param.msg == 'ok'}"><div class="alert alert-success">✅ Perfil actualizado correctamente.</div></c:if>
  <c:if test="${not empty error}"><div class="alert alert-danger">${error}</div></c:if>

  <div class="card" style="display:flex;gap:2rem;align-items:flex-start;flex-wrap:wrap">
    <div style="text-align:center;flex-shrink:0">
      <c:choose>
        <c:when test="${not empty perfil.fotoPerfil}">
          <img src="${ctx}/${perfil.fotoPerfil}" alt="Foto"
               style="width:110px;height:110px;border-radius:50%;object-fit:cover;border:3px solid var(--naranja)">
        </c:when>
        <c:otherwise>
          <div style="width:110px;height:110px;border-radius:50%;background:var(--gris);display:grid;place-items:center;font-size:2.8rem;border:3px solid var(--naranja)">👤</div>
        </c:otherwise>
      </c:choose>
      <span class="badge badge-${perfil.estado == 'ACTIVO' ? 'activo' : 'suspendido'}"
            style="margin-top:.5rem;display:block">${perfil.estado}</span>
      <p style="font-size:.78rem;color:#888;margin-top:.3rem">
        Desde <fmt:formatDate value="${perfil.fechaRegistro}" pattern="MM/yyyy"/>
      </p>
    </div>

    <form method="post" action="${ctx}/cliente/perfil/actualizar"
          enctype="multipart/form-data" style="flex:1;min-width:260px">
      <div class="form-group">
        <label>Nombre</label>
        <input type="text" name="nombre" class="form-control" value="${perfil.nombre}" required>
      </div>
      <div class="form-group">
        <label>Correo</label>
        <input type="email" class="form-control" value="${perfil.correo}" disabled
               style="opacity:.6;cursor:not-allowed">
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
      <button type="submit" class="btn btn-primary">💾 Guardar cambios</button>
    </form>
  </div>

  <%-- Accesos rápidos --%>
  <div style="display:flex;gap:1rem;flex-wrap:wrap;margin-top:1.5rem">
    <a href="${ctx}/cliente/favoritos" class="btn btn-outline">❤️ Mis favoritos</a>
    <a href="${ctx}/cliente/compras"   class="btn btn-outline">📦 Mis compras</a>
    <a href="${ctx}/cliente/recientes" class="btn btn-outline">🕓 Vistos recientemente</a>
  </div>
</div>
<script src="${pageContext.request.contextPath}/js/nirami.js"></script>
</body>
</html>
