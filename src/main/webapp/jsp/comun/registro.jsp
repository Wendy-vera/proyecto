<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Crear cuenta — Nirami</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/nirami.css">
</head>
<body>

<main class="auth-wrapper">
  <div class="auth-box" style="max-width:500px">

    <div class="auth-logo">nira<span>mi</span></div>
    <p style="text-align:center;color:#888;font-size:.85rem;margin-bottom:1.5rem">
      Únete a la comunidad de artesanas colombianas
    </p>

    <c:if test="${not empty error}">
      <div class="alert alert-danger">${error}</div>
    </c:if>

    <form method="post" action="${pageContext.request.contextPath}/registro" novalidate>

      <div class="form-group">
        <label for="nombre">Nombre completo *</label>
        <input type="text" id="nombre" name="nombre" class="form-control"
               placeholder="Tu nombre" value="${param.nombre}" required>
      </div>

      <div class="form-group">
        <label for="correo">Correo electrónico *</label>
        <input type="email" id="correo" name="correo" class="form-control"
               placeholder="correo@ejemplo.com" value="${param.correo}" required>
      </div>

      <div class="form-group">
        <label for="telefono">Teléfono</label>
        <input type="tel" id="telefono" name="telefono" class="form-control"
               placeholder="3001234567" value="${param.telefono}">
      </div>

      <div class="form-group">
        <label for="contrasena">Contraseña *</label>
        <input type="password" id="contrasena" name="contrasena" class="form-control"
               placeholder="Mín. 8 chars, 1 número y 1 especial" required>
        <small style="color:#888;font-size:.78rem">
          Mínimo 8 caracteres, al menos un número y un carácter especial.
        </small>
      </div>

      <div class="form-group">
        <label for="confirmar">Confirmar contraseña *</label>
        <input type="password" id="confirmar" name="confirmar" class="form-control"
               placeholder="Repite tu contraseña" required>
      </div>

      <div class="form-group">
        <label>Quiero registrarme como *</label>
        <div style="display:flex;gap:1rem;margin-top:.5rem">
          <label style="display:flex;align-items:center;gap:.4rem;cursor:pointer;font-weight:400">
            <input type="radio" name="rol" value="3"
                   ${'3' == param.rol || empty param.rol ? 'checked' : ''}>
            🛒 Cliente (comprador)
          </label>
          <label style="display:flex;align-items:center;gap:.4rem;cursor:pointer;font-weight:400">
            <input type="radio" name="rol" value="2"
                   ${'2' == param.rol ? 'checked' : ''}>
            🎨 Vendedor (artesano)
          </label>
        </div>
      </div>

      <button type="submit" class="btn btn-primary btn-full">Crear cuenta</button>
    </form>

    <p style="text-align:center;margin-top:1.2rem;font-size:.88rem;color:#888">
      ¿Ya tienes cuenta?
      <a href="${pageContext.request.contextPath}/login"
         style="color:var(--azul);font-weight:600">Inicia sesión</a>
    </p>

  </div>
</main>

<script src="${pageContext.request.contextPath}/js/nirami.js"></script>
<script>
// Validación cliente: contraseñas coincidan
document.querySelector('form').addEventListener('submit', function(e) {
    const p1 = document.getElementById('contrasena').value;
    const p2 = document.getElementById('confirmar').value;
    if (p1 !== p2) {
        e.preventDefault();
        window.nirami.mostrarToast('Las contraseñas no coinciden.', 'error');
    }
});
</script>
</body>
</html>
