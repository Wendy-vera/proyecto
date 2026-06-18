<%@ page contentType="text/html;charset=UTF-8" %>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Acceso denegado — Nirami</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/nirami.css">
</head>
<body>
<div style="min-height:100vh;display:grid;place-items:center;background:var(--blanco)">
  <div style="text-align:center;padding:2rem">
    <p style="font-size:5rem">🚫</p>
    <h1 style="font-family:'Suez One',serif;color:var(--naranja)">Acceso denegado</h1>
    <p style="color:#888;margin:.75rem 0">No tienes permisos para acceder a esta sección.</p>
    <div style="display:flex;gap:1rem;justify-content:center;flex-wrap:wrap;margin-top:1rem">
      <a href="javascript:history.back()" class="btn btn-outline">← Volver</a>
      <a href="${pageContext.request.contextPath}/tienda" class="btn btn-primary">Ir a la tienda</a>
    </div>
  </div>
</div>
</body>
</html>
