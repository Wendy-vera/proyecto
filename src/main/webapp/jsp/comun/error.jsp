<%@ page contentType="text/html;charset=UTF-8" isErrorPage="true" %>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Error — Nirami</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/nirami.css">
</head>
<body>
<div style="min-height:100vh;display:grid;place-items:center;background:var(--blanco)">
  <div style="text-align:center;padding:2rem">
    <p style="font-size:5rem">⚠️</p>
    <h1 style="font-family:'Suez One',serif;color:var(--naranja);margin:.5rem 0">Algo salió mal</h1>
    <p style="color:#888;max-width:400px;margin:auto">
      ${not empty requestScope.error ? requestScope.error : 'Ocurrió un error inesperado. Por favor intenta de nuevo.'}
    </p>
    <div style="margin-top:1.5rem;display:flex;gap:1rem;justify-content:center;flex-wrap:wrap">
      <a href="javascript:history.back()" class="btn btn-outline">← Volver</a>
      <a href="${pageContext.request.contextPath}/tienda" class="btn btn-primary">Ir a la tienda</a>
    </div>
  </div>
</div>
</body>
</html>
