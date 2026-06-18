package dao;

import modelo.Notificacion;
import util.Conexion;
import java.sql.*;
import java.util.*;

/**
 * Nirami — DAO de Notificaciones.
 */
public class NotificacionDAO {

    public void crear(int idUsuario, String mensaje, String tipo) throws SQLException {
        String sql = "INSERT INTO notificaciones (id_usuario, mensaje, tipo) VALUES (?,?,?)";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idUsuario);
            ps.setString(2, mensaje);
            ps.setString(3, tipo);
            ps.executeUpdate();
        }
    }

    public void exito(int idUsuario, String mensaje) throws SQLException {
        crear(idUsuario, mensaje, "EXITO");
    }

    public void info(int idUsuario, String mensaje) throws SQLException {
        crear(idUsuario, mensaje, "INFO");
    }

    public void advertencia(int idUsuario, String mensaje) throws SQLException {
        crear(idUsuario, mensaje, "ADVERTENCIA");
    }

    public void error(int idUsuario, String mensaje) throws SQLException {
        crear(idUsuario, mensaje, "ERROR");
    }

    public List<Notificacion> listarNoLeidas(int idUsuario) throws SQLException {
        String sql = "SELECT * FROM notificaciones WHERE id_usuario=? AND leida=0 "
                   + "ORDER BY fecha DESC LIMIT 20";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idUsuario);
            return ejecutar(ps);
        }
    }

    public List<Notificacion> listarTodas(int idUsuario) throws SQLException {
        String sql = "SELECT * FROM notificaciones WHERE id_usuario=? "
                   + "ORDER BY fecha DESC LIMIT 50";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idUsuario);
            return ejecutar(ps);
        }
    }

    public int contarNoLeidas(int idUsuario) throws SQLException {
        String sql = "SELECT COUNT(*) FROM notificaciones WHERE id_usuario=? AND leida=0";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idUsuario);
            ResultSet rs = ps.executeQuery();
            return rs.next() ? rs.getInt(1) : 0;
        }
    }

    public boolean marcarLeida(int idNotif) throws SQLException {
        String sql = "UPDATE notificaciones SET leida=1 WHERE id_notif=?";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idNotif);
            return ps.executeUpdate() > 0;
        }
    }

    public boolean marcarTodasLeidas(int idUsuario) throws SQLException {
        String sql = "UPDATE notificaciones SET leida=1 WHERE id_usuario=?";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idUsuario);
            return ps.executeUpdate() >= 0;
        }
    }

    private List<Notificacion> ejecutar(PreparedStatement ps) throws SQLException {
        ResultSet rs = ps.executeQuery();
        List<Notificacion> lista = new ArrayList<>();
        while (rs.next()) {
            Notificacion n = new Notificacion();
            n.setIdNotif(rs.getInt("id_notif"));
            n.setIdUsuario(rs.getInt("id_usuario"));
            n.setMensaje(rs.getString("mensaje"));
            n.setTipo(rs.getString("tipo"));
            n.setLeida(rs.getInt("leida") == 1);
            Timestamp f = rs.getTimestamp("fecha");
            if (f != null) n.setFecha(f.toLocalDateTime());
            lista.add(n);
        }
        return lista;
    }
}
