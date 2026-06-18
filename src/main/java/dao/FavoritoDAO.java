package dao;

import modelo.Producto;
import util.Conexion;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * Nirami — DAO de Favoritos.
 */
public class FavoritoDAO {

    public boolean agregar(int idUsuario, int idProducto) throws SQLException {
        String sql = "INSERT IGNORE INTO favoritos (id_usuario, id_producto) VALUES (?,?)";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idUsuario);
            ps.setInt(2, idProducto);
            return ps.executeUpdate() > 0;
        }
    }

    public boolean quitar(int idUsuario, int idProducto) throws SQLException {
        String sql = "DELETE FROM favoritos WHERE id_usuario=? AND id_producto=?";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idUsuario);
            ps.setInt(2, idProducto);
            return ps.executeUpdate() > 0;
        }
    }

    public boolean esFavorito(int idUsuario, int idProducto) throws SQLException {
        String sql = "SELECT 1 FROM favoritos WHERE id_usuario=? AND id_producto=?";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idUsuario);
            ps.setInt(2, idProducto);
            return ps.executeQuery().next();
        }
    }

    public List<Producto> listarFavoritos(int idUsuario) throws SQLException {
        String sql = "SELECT p.*, c.nombre AS cat_nombre, "
                   + "pi.ruta AS img_principal, "
                   + "(SELECT u.nombre FROM vendedor_productos vp "
                   +   "JOIN usuarios u ON vp.id_vendedor = u.id_usuario "
                   +   "WHERE vp.id_producto = p.id_producto LIMIT 1) AS vend_nombre "
                   + "FROM favoritos f "
                   + "JOIN productos p ON f.id_producto = p.id_producto "
                   + "JOIN categorias c ON p.id_categoria = c.id_categoria "
                   + "LEFT JOIN producto_imagenes pi "
                   +      "ON pi.id_producto = p.id_producto AND pi.es_principal = 1 "
                   + "WHERE f.id_usuario = ? AND p.estado = 'APROBADO' "
                   + "ORDER BY f.fecha_add DESC";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idUsuario);
            ResultSet rs = ps.executeQuery();
            List<Producto> lista = new ArrayList<>();
            while (rs.next()) {
                Producto p = mapearProducto(rs);
                lista.add(p);
            }
            return lista;
        }
    }

    private Producto mapearProducto(ResultSet rs) throws SQLException {
        Producto p = new Producto();
        p.setIdProducto(rs.getInt("id_producto"));
        p.setNombre(rs.getString("nombre"));
        p.setPrecio(rs.getBigDecimal("precio"));
        p.setStock(rs.getInt("stock"));
        p.setEstado(rs.getString("estado"));
        try { p.setCategoriaNombre(rs.getString("cat_nombre")); } catch (SQLException ignored) {}
        try { p.setVendedorNombre(rs.getString("vend_nombre")); } catch (SQLException ignored) {}
        try { p.setImagenPrincipal(rs.getString("img_principal")); } catch (SQLException ignored) {}
        return p;
    }
}
