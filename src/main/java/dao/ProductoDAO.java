package dao;

import modelo.Producto;
import util.Conexion;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * Nirami — DAO de Producto.
 * id_vendedor fue removido de la tabla productos.
 * El vendedor se obtiene vía orden_detalle o por sesión activa.
 */
public class ProductoDAO {

    // ── Crear ─────────────────────────────────────────────────

    public int crear(Producto p) throws SQLException {
        String sql = "INSERT INTO productos (nombre, descripcion, precio, stock, "
                   + "id_categoria, estado) VALUES (?,?,?,?,?,'PENDIENTE')";
        try (Connection con = Conexion.getConexion()) {
            con.setAutoCommit(false);
            try (PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
                ps.setString(1, p.getNombre());
                ps.setString(2, p.getDescripcion());
                ps.setBigDecimal(3, p.getPrecio());
                ps.setInt(4, p.getStock());
                ps.setInt(5, p.getIdCategoria());
                ps.executeUpdate();
                ResultSet rs = ps.getGeneratedKeys();
                int idProducto = rs.next() ? rs.getInt(1) : -1;
                if (idProducto > 0 && p.getIdVendedor() > 0) {
                    try (PreparedStatement ps2 = con.prepareStatement(
                            "INSERT INTO vendedor_productos (id_vendedor, id_producto) VALUES (?,?)")) {
                        ps2.setInt(1, p.getIdVendedor());
                        ps2.setInt(2, idProducto);
                        ps2.executeUpdate();
                    }
                }
                con.commit();
                return idProducto;
            } catch (SQLException e) {
                con.rollback();
                throw e;
            }
        }
    }

    // ── Editar ────────────────────────────────────────────────

    public boolean editar(Producto p) throws SQLException {
        String sql = "UPDATE productos SET nombre=?, descripcion=?, precio=?, stock=?, "
                   + "id_categoria=?, estado='PENDIENTE', fecha_actualizacion=NOW() "
                   + "WHERE id_producto=?";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, p.getNombre());
            ps.setString(2, p.getDescripcion());
            ps.setBigDecimal(3, p.getPrecio());
            ps.setInt(4, p.getStock());
            ps.setInt(5, p.getIdCategoria());
            ps.setInt(6, p.getIdProducto());
            return ps.executeUpdate() > 0;
        }
    }

    public boolean editarAdmin(Producto p) throws SQLException {
        String sql = "UPDATE productos SET nombre=?, descripcion=?, precio=?, stock=?, "
                   + "id_categoria=?, fecha_actualizacion=NOW() WHERE id_producto=?";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, p.getNombre());
            ps.setString(2, p.getDescripcion());
            ps.setBigDecimal(3, p.getPrecio());
            ps.setInt(4, p.getStock());
            ps.setInt(5, p.getIdCategoria());
            ps.setInt(6, p.getIdProducto());
            return ps.executeUpdate() > 0;
        }
    }

    // ── Eliminar ──────────────────────────────────────────────

    public boolean eliminar(int idProducto) throws SQLException {
        String sql = "DELETE FROM productos WHERE id_producto=?";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idProducto);
            return ps.executeUpdate() > 0;
        }
    }

    // ── Cambiar estado ────────────────────────────────────────

    public boolean cambiarEstado(int idProducto, String nuevoEstado) throws SQLException {
        String sql = "UPDATE productos SET estado=?, fecha_actualizacion=NOW() WHERE id_producto=?";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, nuevoEstado);
            ps.setInt(2, idProducto);
            return ps.executeUpdate() > 0;
        }
    }

    public boolean actualizarStock(int idProducto, int nuevoStock) throws SQLException {
        String sql = "UPDATE productos SET stock=? WHERE id_producto=? AND estado='APROBADO'";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, nuevoStock);
            ps.setInt(2, idProducto);
            return ps.executeUpdate() > 0;
        }
    }

    // ── Consultas individuales ────────────────────────────────

    public Producto buscarPorId(int idProducto) throws SQLException {
        String sql = "SELECT p.*, c.nombre AS cat_nombre, "
                   + "(SELECT u.nombre FROM vendedor_productos vp "
                   +   "JOIN usuarios u ON vp.id_vendedor = u.id_usuario "
                   +   "WHERE vp.id_producto = p.id_producto LIMIT 1) AS vend_nombre "
                   + "FROM productos p "
                   + "JOIN categorias c ON p.id_categoria = c.id_categoria "
                   + "WHERE p.id_producto = ?";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idProducto);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                Producto prod = mapear(rs);
                prod.setImagenPrincipal(obtenerImagenPrincipal(idProducto, con));
                return prod;
            }
            return null;
        }
    }

    // ── Catálogo público ──────────────────────────────────────

    public List<Producto> listarCatalogo(int idCategoria, String busqueda, String orden)
            throws SQLException {
        StringBuilder sb = new StringBuilder(
            "SELECT p.*, c.nombre AS cat_nombre, "
          + "pi.ruta AS img_principal, "
          + "(SELECT u.nombre FROM orden_detalle od "
          +   "JOIN usuarios u ON od.id_vendedor = u.id_usuario "
          +   "WHERE od.id_producto = p.id_producto LIMIT 1) AS vend_nombre "
          + "FROM productos p "
          + "JOIN categorias c ON p.id_categoria = c.id_categoria "
          + "LEFT JOIN producto_imagenes pi "
          +      "ON pi.id_producto = p.id_producto AND pi.es_principal = 1 "
          + "WHERE p.estado = 'APROBADO' AND p.stock > 0 AND c.estado = 'ACTIVA'");

        if (idCategoria > 0) sb.append(" AND p.id_categoria = ?");
        if (busqueda != null && !busqueda.isBlank())
            sb.append(" AND (p.nombre LIKE ? OR p.descripcion LIKE ?)");

        sb.append(" ORDER BY ");
        switch (orden == null ? "" : orden) {
            case "precio_asc"  -> sb.append("p.precio ASC");
            case "precio_desc" -> sb.append("p.precio DESC");
            case "popular"     -> sb.append("p.vistas DESC");
            default            -> sb.append("p.fecha_creacion DESC");
        }

        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sb.toString())) {
            int idx = 1;
            if (idCategoria > 0) ps.setInt(idx++, idCategoria);
            if (busqueda != null && !busqueda.isBlank()) {
                String like = "%" + busqueda + "%";
                ps.setString(idx++, like);
                ps.setString(idx++, like);
            }
            return ejecutarListado(ps);
        }
    }

    public List<Producto> listarMasVistos(int limite) throws SQLException {
        String sql = "SELECT p.*, c.nombre AS cat_nombre, "
                   + "pi.ruta AS img_principal, "
                   + "(SELECT u.nombre FROM vendedor_productos vp "
                   +   "JOIN usuarios u ON vp.id_vendedor = u.id_usuario "
                   +   "WHERE vp.id_producto = p.id_producto LIMIT 1) AS vend_nombre "
                   + "FROM productos p "
                   + "JOIN categorias c ON p.id_categoria = c.id_categoria "
                   + "LEFT JOIN producto_imagenes pi "
                   +      "ON pi.id_producto = p.id_producto AND pi.es_principal = 1 "
                   + "WHERE p.estado = 'APROBADO' AND p.stock > 0 "
                   + "ORDER BY p.vistas DESC LIMIT ?";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, limite);
            return ejecutarListado(ps);
        }
    }

    // ── Productos del vendedor (por orden_detalle) ────────────

    public List<Producto> listarPorVendedor(int idVendedor, String estado) throws SQLException {
        StringBuilder sb = new StringBuilder(
            "SELECT p.*, c.nombre AS cat_nombre, "
          + "pi.ruta AS img_principal, "
          + "(SELECT observacion FROM revisiones_producto rp "
          +   "WHERE rp.id_producto = p.id_producto ORDER BY rp.fecha_revision DESC LIMIT 1) "
          +   "AS obs_moderador "
          + "FROM productos p "
          + "JOIN categorias c ON p.id_categoria = c.id_categoria "
          + "JOIN vendedor_productos vp ON vp.id_producto = p.id_producto AND vp.id_vendedor = ? "
          + "LEFT JOIN producto_imagenes pi "
          +      "ON pi.id_producto = p.id_producto AND pi.es_principal = 1 "
          + "WHERE 1=1");
        if (estado != null && !estado.isBlank()) sb.append(" AND p.estado = ?");
        sb.append(" ORDER BY p.fecha_creacion DESC");

        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sb.toString())) {
            ps.setInt(1, idVendedor);
            if (estado != null && !estado.isBlank()) ps.setString(2, estado);
            ResultSet rs = ps.executeQuery();
            List<Producto> lista = new ArrayList<>();
            while (rs.next()) {
                Producto prod = mapear(rs);
                prod.setImagenPrincipal(rs.getString("img_principal"));
                prod.setObservacionModerador(rs.getString("obs_moderador"));
                lista.add(prod);
            }
            return lista;
        }
    }

    // ── Admin: listado general ────────────────────────────────

    public List<Producto> listarAdmin(int idCategoria, String estado, String busqueda)
            throws SQLException {
        StringBuilder sb = new StringBuilder(
            "SELECT p.*, c.nombre AS cat_nombre, "
          + "pi.ruta AS img_principal, "
          + "(SELECT u.nombre FROM orden_detalle od "
          +   "JOIN usuarios u ON od.id_vendedor = u.id_usuario "
          +   "WHERE od.id_producto = p.id_producto LIMIT 1) AS vend_nombre "
          + "FROM productos p "
          + "JOIN categorias c ON p.id_categoria = c.id_categoria "
          + "LEFT JOIN producto_imagenes pi "
          +      "ON pi.id_producto = p.id_producto AND pi.es_principal = 1 "
          + "WHERE 1=1");
        if (idCategoria > 0) sb.append(" AND p.id_categoria = ?");
        if (estado   != null && !estado.isBlank())   sb.append(" AND p.estado = ?");
        if (busqueda != null && !busqueda.isBlank())  sb.append(" AND p.nombre LIKE ?");
        sb.append(" ORDER BY p.fecha_creacion DESC");

        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sb.toString())) {
            int idx = 1;
            if (idCategoria > 0) ps.setInt(idx++, idCategoria);
            if (estado   != null && !estado.isBlank())   ps.setString(idx++, estado);
            if (busqueda != null && !busqueda.isBlank())  ps.setString(idx++, "%" + busqueda + "%");
            return ejecutarListado(ps);
        }
    }

    // ── Imágenes ──────────────────────────────────────────────

    public void agregarImagen(int idProducto, String ruta, boolean esPrincipal)
            throws SQLException {
        String sql = "INSERT INTO producto_imagenes (id_producto, ruta, es_principal) VALUES (?,?,?)";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idProducto);
            ps.setString(2, ruta);
            ps.setInt(3, esPrincipal ? 1 : 0);
            ps.executeUpdate();
        }
    }

    public List<String> listarImagenes(int idProducto) throws SQLException {
        String sql = "SELECT ruta FROM producto_imagenes WHERE id_producto=? ORDER BY es_principal DESC, orden";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idProducto);
            ResultSet rs = ps.executeQuery();
            List<String> imgs = new ArrayList<>();
            while (rs.next()) imgs.add(rs.getString("ruta"));
            return imgs;
        }
    }

    // ── Obtener vendedor de un producto ──────────────────────

    public int obtenerIdVendedor(int idProducto) throws SQLException {
        String sql = "SELECT id_vendedor FROM vendedor_productos WHERE id_producto = ? LIMIT 1";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idProducto);
            ResultSet rs = ps.executeQuery();
            return rs.next() ? rs.getInt("id_vendedor") : 0;
        }
    }

    // ── Privados ──────────────────────────────────────────────

    private String obtenerImagenPrincipal(int idProducto, Connection con) throws SQLException {
        String sql = "SELECT ruta FROM producto_imagenes WHERE id_producto=? AND es_principal=1 LIMIT 1";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idProducto);
            ResultSet rs = ps.executeQuery();
            return rs.next() ? rs.getString("ruta") : null;
        }
    }

    private List<Producto> ejecutarListado(PreparedStatement ps) throws SQLException {
        ResultSet rs = ps.executeQuery();
        List<Producto> lista = new ArrayList<>();
        while (rs.next()) {
            Producto p = mapear(rs);
            try { p.setImagenPrincipal(rs.getString("img_principal")); } catch (SQLException ignored) {}
            lista.add(p);
        }
        return lista;
    }

    private Producto mapear(ResultSet rs) throws SQLException {
        Producto p = new Producto();
        p.setIdProducto(rs.getInt("id_producto"));
        p.setNombre(rs.getString("nombre"));
        p.setDescripcion(rs.getString("descripcion"));
        p.setPrecio(rs.getBigDecimal("precio"));
        p.setStock(rs.getInt("stock"));
        p.setIdCategoria(rs.getInt("id_categoria"));
        p.setEstado(rs.getString("estado"));
        p.setVistas(rs.getInt("vistas"));
        try { p.setCategoriaNombre(rs.getString("cat_nombre")); } catch (SQLException ignored) {}
        try { p.setVendedorNombre(rs.getString("vend_nombre")); } catch (SQLException ignored) {}
        Timestamp fc = rs.getTimestamp("fecha_creacion");
        if (fc != null) p.setFechaCreacion(fc.toLocalDateTime());
        return p;
    }
}
