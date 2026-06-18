package dao;

import modelo.ItemCarrito;
import modelo.Producto;
import util.Conexion;
import java.sql.*;
import java.util.*;

/**
 * Nirami — DAO de Carrito de compras.
 */
public class CarritoDAO {

    /** Agrega o actualiza cantidad en el carrito (upsert). */
    public boolean agregar(int idUsuario, int idProducto, int cantidad) throws SQLException {
        String sql = "INSERT INTO carrito (id_usuario, id_producto, cantidad) VALUES (?,?,?) "
                   + "ON DUPLICATE KEY UPDATE cantidad = ?";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idUsuario);
            ps.setInt(2, idProducto);
            ps.setInt(3, cantidad);
            ps.setInt(4, cantidad);
            return ps.executeUpdate() > 0;
        }
    }

    public boolean actualizar(int idUsuario, int idProducto, int nuevaCantidad)
            throws SQLException {
        String sql = "UPDATE carrito SET cantidad=? WHERE id_usuario=? AND id_producto=?";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, nuevaCantidad);
            ps.setInt(2, idUsuario);
            ps.setInt(3, idProducto);
            return ps.executeUpdate() > 0;
        }
    }

    public boolean eliminar(int idUsuario, int idProducto) throws SQLException {
        String sql = "DELETE FROM carrito WHERE id_usuario=? AND id_producto=?";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idUsuario);
            ps.setInt(2, idProducto);
            return ps.executeUpdate() > 0;
        }
    }

    public boolean vaciar(int idUsuario) throws SQLException {
        String sql = "DELETE FROM carrito WHERE id_usuario=?";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idUsuario);
            return ps.executeUpdate() >= 0;
        }
    }

    /** Cantidad total de ítems distintos en el carrito (para el badge del header). */
    public int contarItems(int idUsuario) throws SQLException {
        String sql = "SELECT COUNT(*) FROM carrito WHERE id_usuario=?";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idUsuario);
            ResultSet rs = ps.executeQuery();
            return rs.next() ? rs.getInt(1) : 0;
        }
    }

    /** Lista los ítems del carrito enriquecidos con datos del producto. */
    public List<ItemCarrito> listar(int idUsuario) throws SQLException {
        String sql = "SELECT c.cantidad, p.id_producto, p.nombre, p.precio, p.stock, "
                   + "pi.ruta AS img_principal "
                   + "FROM carrito c "
                   + "JOIN productos p ON c.id_producto = p.id_producto "
                   + "LEFT JOIN producto_imagenes pi "
                   +      "ON pi.id_producto = p.id_producto AND pi.es_principal = 1 "
                   + "WHERE c.id_usuario = ? AND p.estado = 'APROBADO' "
                   + "ORDER BY c.fecha_add";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idUsuario);
            ResultSet rs = ps.executeQuery();
            List<ItemCarrito> lista = new ArrayList<>();
            while (rs.next()) {
                ItemCarrito item = new ItemCarrito();
                item.setCantidad(rs.getInt("cantidad"));
                Producto p = new Producto();
                p.setIdProducto(rs.getInt("id_producto"));
                p.setNombre(rs.getString("nombre"));
                p.setPrecio(rs.getBigDecimal("precio"));
                p.setStock(rs.getInt("stock"));

                p.setImagenPrincipal(rs.getString("img_principal"));
                item.setProducto(p);
                lista.add(item);
            }
            return lista;
        }
    }
}
