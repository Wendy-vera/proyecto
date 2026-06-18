<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>${rolVista == 'VENDEDOR' ? 'Vendedores' : 'Clientes'} — Admin Nirami</title>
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
    <a class="sidebar__link" href="${ctx}/admin/categorias">🏷️ Categorías</a>
    <div class="sidebar__title">Usuarios</div>
    <a class="sidebar__link ${rolVista == 'VENDEDOR' ? 'active' : ''}" href="${ctx}/admin/vendedores">🎨 Vendedores</a>
    <a class="sidebar__link ${rolVista == 'CLIENTE'  ? 'active' : ''}" href="${ctx}/admin/clientes">🛒 Clientes</a>
    <div class="sidebar__title">Ventas</div>
    <a class="sidebar__link" href="${ctx}/admin/ordenes">💰 Órdenes</a>
    <div class="sidebar__title">Cuenta</div>
    <a class="sidebar__link" href="${ctx}/logout">🚪 Cerrar sesión</a>
  </aside>

  <main class="content">
    <h1 style="margin-bottom:1.5rem">
      ${rolVista == 'VENDEDOR' ? '🎨 Vendedores' : '🛒 Clientes'}
      <span style="font-size:.9rem;font-weight:400;color:#888">(${usuarios.size()})</span>
    </h1>

    <%-- Filtros --%>
    <form method="get" action="${ctx}/admin/${rolVista == 'VENDEDOR' ? 'vendedores' : 'clientes'}"
          style="display:flex;gap:.75rem;flex-wrap:wrap;margin-bottom:1.5rem">
      <input type="text" name="q" value="${param.q}" class="form-control"
             placeholder="Buscar por nombre o correo…"
             style="max-width:280px">
      <select name="estado" class="form-control" style="width:auto">
        <option value="">Todos los estados</option>
        <option value="ACTIVO"     ${param.estado == 'ACTIVO'     ? 'selected' : ''}>Activo</option>
        <option value="SUSPENDIDO" ${param.estado == 'SUSPENDIDO' ? 'selected' : ''}>Suspendido</option>
        <option value="BLOQUEADO"  ${param.estado == 'BLOQUEADO'  ? 'selected' : ''}>Bloqueado</option>
      </select>
      <button type="submit" class="btn btn-secondary">🔍 Filtrar</button>
      <a href="${ctx}/admin/${rolVista == 'VENDEDOR' ? 'vendedores' : 'clientes'}"
         class="btn btn-outline">Limpiar</a>
    </form>

    <div class="table-wrap">
      <table>
        <thead>
          <tr>
            <th>#</th><th>Foto</th><th>Nombre</th><th>Correo</th>
            <th>Teléfono</th><th>Estado</th><th>Registro</th>
            <th>Última sesión</th><th>Acciones</th>
          </tr>
        </thead>
        <tbody>
          <c:forEach var="u" items="${usuarios}">
          <tr>
            <td>${u.idUsuario}</td>
            <td>
              <c:choose>
                <c:when test="${not empty u.fotoPerfil}">
                  <img src="${ctx}/${u.fotoPerfil}" alt="${u.nombre}"
                       style="width:40px;height:40px;border-radius:50%;object-fit:cover">
                </c:when>
                <c:otherwise>
                  <div style="width:40px;height:40px;border-radius:50%;background:var(--gris);
                              display:grid;place-items:center;font-size:1.1rem">👤</div>
                </c:otherwise>
              </c:choose>
            </td>
            <td><strong>${u.nombre}</strong></td>
            <td style="font-size:.85rem">${u.correo}</td>
            <td style="font-size:.85rem">${u.telefono}</td>
            <td>
              <span class="badge badge-${u.estado == 'ACTIVO' ? 'activo' : u.estado == 'SUSPENDIDO' ? 'suspendido' : 'rechazado'}">
                ${u.estado}
              </span>
            </td>
            <td style="font-size:.82rem;white-space:nowrap">
              <fmt:formatDate value="${u.fechaRegistro}" pattern="dd/MM/yyyy"/>
            </td>
            <td style="font-size:.82rem;white-space:nowrap">
              <c:choose>
                <c:when test="${not empty u.ultimaSesion}">
                  <fmt:formatDate value="${u.ultimaSesion}" pattern="dd/MM/yyyy HH:mm"/>
                </c:when>
                <c:otherwise><span style="color:#aaa">—</span></c:otherwise>
              </c:choose>
            </td>
            <td>
              <div style="display:flex;gap:.4rem;flex-wrap:wrap">
                <c:if test="${u.estado == 'ACTIVO'}">
                  <form method="post" action="${ctx}/admin/usuarios/estado"
                        data-confirm="¿Suspender a ${u.nombre}?">
                    <input type="hidden" name="id"     value="${u.idUsuario}">
                    <input type="hidden" name="estado" value="SUSPENDIDO">
                    <input type="hidden" name="redir"  value="${rolVista == 'VENDEDOR' ? 'vendedores' : 'clientes'}">
                    <button class="btn btn-outline btn-sm">⏸ Suspender</button>
                  </form>
                  <form method="post" action="${ctx}/admin/usuarios/estado"
                        data-confirm="¿Bloquear a ${u.nombre}?">
                    <input type="hidden" name="id"     value="${u.idUsuario}">
                    <input type="hidden" name="estado" value="BLOQUEADO">
                    <input type="hidden" name="redir"  value="${rolVista == 'VENDEDOR' ? 'vendedores' : 'clientes'}">
                    <button class="btn btn-danger btn-sm">🚫 Bloquear</button>
                  </form>
                </c:if>
                <c:if test="${u.estado != 'ACTIVO'}">
                  <form method="post" action="${ctx}/admin/usuarios/estado">
                    <input type="hidden" name="id"     value="${u.idUsuario}">
                    <input type="hidden" name="estado" value="ACTIVO">
                    <input type="hidden" name="redir"  value="${rolVista == 'VENDEDOR' ? 'vendedores' : 'clientes'}">
                    <button class="btn btn-secondary btn-sm">✅ Activar</button>
                  </form>
                </c:if>
              </div>
            </td>
          </tr>
          </c:forEach>
          <c:if test="${empty usuarios}">
            <tr><td colspan="9" style="text-align:center;color:#888;padding:2rem">No se encontraron usuarios.</td></tr>
          </c:if>
        </tbody>
      </table>
    </div>
  </main>
</div>
<script src="${pageContext.request.contextPath}/js/nirami.js"></script>
</body>
</html>
