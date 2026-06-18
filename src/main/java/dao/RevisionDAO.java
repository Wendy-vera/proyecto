package dao;

import util.Conexion;
import modelo.Producto;
import java.sql.*;
import java.util.*;

/**
 * Nirami — DAO de Revisiones de producto (moderación).
 */
public class RevisionDAO {

    public boolean registrar(int idProducto, int idModerador,
                             String accion, String observacion) throws SQLException {
        String sql = "INSERT INTO revisiones_producto (id_producto, id_moderador, accion, observacion) "
                   + "VALUES (?,?,?,?)";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idProducto);
            ps.setInt(2, idModerador);
            ps.setString(3, accion);
            ps.setString(4, observacion);
            return ps.executeUpdate() > 0;
        }
    }

    /** Devuelve la última observación para un producto (motivo del rechazo, etc). */
    public String ultimaObservacion(int idProducto) throws SQLException {
        String sql = "SELECT observacion FROM revisiones_producto "
                   + "WHERE id_producto=? ORDER BY fecha_revision DESC LIMIT 1";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idProducto);
            ResultSet rs = ps.executeQuery();
            return rs.next() ? rs.getString("observacion") : null;
        }
    }
}
