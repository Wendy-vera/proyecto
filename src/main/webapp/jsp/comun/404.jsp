<%@ page contentType="text/html;charset=UTF-8" %>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Página no encontrada — Nirami</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/nirami.css">
</head>
<body>
<div style="min-height:100vh;display:grid;place-items:center;background:var(--blanco)">
  <div style="text-align:center;padding:2rem">
    <p style="font-size:6rem;line-height:1">404</p>
    <h1 style="font-family:'Suez One',serif;color:var(--naranja)">Página no encontrada</h1>
    <p style="color:#888;margin:.75rem 0">La página que buscas no existe o fue movida.</p>
    <a href="${pageContext.request.contextPath}/tienda" class="btn btn-primary">Volver a la tienda</a>
  </div>
</div>
</body>
</html>
