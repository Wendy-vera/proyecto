<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Iniciar sesión — Nirami</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/nirami.css">
</head>
<body>

<main class="auth-wrapper">
  <div class="auth-box">

    <div class="auth-logo">nira<span>mi</span></div>
    <p style="text-align:center;color:#888;font-size:.85rem;margin-bottom:1.5rem">
      Artesanías colombianas hechas a mano
    </p>

    <c:if test="${not empty error}">
      <div class="alert alert-danger">${error}</div>
    </c:if>
    <c:if test="${param.msg == 'registro_ok'}">
      <div class="alert alert-success">✅ Cuenta creada. Ya puedes iniciar sesión.</div>
    </c:if>
    <c:if test="${param.msg == 'logout'}">
      <div class="alert alert-info">👋 Sesión cerrada exitosamente.</div>
    </c:if>

    <form method="post" action="${pageContext.request.contextPath}/login">
      <div class="form-group">
        <label for="correo">Correo electrónico</label>
        <input type="email" id="correo" name="correo" class="form-control"
               placeholder="artesano@correo.com"
               value="${param.correo}" required>
      </div>
      <div class="form-group">
        <label for="contrasena">Contraseña</label>
        <input type="password" id="contrasena" name="contrasena" class="form-control"
               placeholder="••••••••" required>
      </div>
      <button type="submit" class="btn btn-primary btn-full" style="margin-top:.5rem">
        Ingresar
      </button>
    </form>

    <p style="text-align:center;margin-top:1.2rem;font-size:.88rem;color:#888">
      ¿No tienes cuenta?
      <a href="${pageContext.request.contextPath}/registro"
         style="color:var(--azul);font-weight:600">Regístrate aquí</a>
    </p>

  </div>
</main>

<script src="${pageContext.request.contextPath}/js/nirami.js"></script>
</body>
</html>
