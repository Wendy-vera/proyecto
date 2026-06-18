package dao;

import modelo.Producto;
import util.Conexion;
import java.sql.*;
import java.util.*;

/**
 * Nirami — DAO de Historial Reciente (productos vistos por el cliente).
 */
public class HistorialDAO {

    /** Registra o actualiza la fecha de vista. Máximo 10 entradas por usuario. */
    public void registrarVista(int idUsuario, int idProducto) throws SQLException {
        try (Connection con = Conexion.getConexion()) {
            // Upsert
            String upsert = "INSERT INTO historial_reciente (id_usuario, id_producto) "
                          + "VALUES (?,?) ON DUPLICATE KEY UPDATE fecha_vista = NOW()";
            PreparedStatement ps = con.prepareStatement(upsert);
            ps.setInt(1, idUsuario);
            ps.setInt(2, idProducto);
            ps.executeUpdate();

            // Mantener solo los 10 más recientes
            String prune = "DELETE FROM historial_reciente "
                         + "WHERE id_usuario = ? AND id_producto NOT IN ("
                         + "  SELECT id_producto FROM ("
                         + "    SELECT id_producto FROM historial_reciente "
                         + "    WHERE id_usuario = ? ORDER BY fecha_vista DESC LIMIT 10"
                         + "  ) AS sub)";
            PreparedStatement ps2 = con.prepareStatement(prune);
            ps2.setInt(1, idUsuario);
            ps2.setInt(2, idUsuario);
            ps2.executeUpdate();
        }
    }

    public List<Producto> listar(int idUsuario) throws SQLException {
        String sql = "SELECT p.*, c.nombre AS cat_nombre, "
                   + "pi.ruta AS img_principal, "
                   + "(SELECT u.nombre FROM vendedor_productos vp "
                   +   "JOIN usuarios u ON vp.id_vendedor = u.id_usuario "
                   +   "WHERE vp.id_producto = p.id_producto LIMIT 1) AS vend_nombre "
                   + "FROM historial_reciente hr "
                   + "JOIN productos p ON hr.id_producto = p.id_producto "
                   + "JOIN categorias c ON p.id_categoria = c.id_categoria "
                   + "LEFT JOIN producto_imagenes pi "
                   +      "ON pi.id_producto = p.id_producto AND pi.es_principal = 1 "
                   + "WHERE hr.id_usuario = ? AND p.estado = 'APROBADO' "
                   + "ORDER BY hr.fecha_vista DESC LIMIT 10";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idUsuario);
            ResultSet rs = ps.executeQuery();
            List<Producto> lista = new ArrayList<>();
            while (rs.next()) {
                Producto p = new Producto();
                p.setIdProducto(rs.getInt("id_producto"));
                p.setNombre(rs.getString("nombre"));
                p.setPrecio(rs.getBigDecimal("precio"));
                p.setStock(rs.getInt("stock"));
                p.setEstado(rs.getString("estado"));
                p.setCategoriaNombre(rs.getString("cat_nombre"));
                p.setVendedorNombre(rs.getString("vend_nombre"));
                p.setImagenPrincipal(rs.getString("img_principal"));
                lista.add(p);
            }
            return lista;
        }
    }
}
