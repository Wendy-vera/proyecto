package dao;

import modelo.Usuario;
import util.Conexion;

import java.sql.*;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

/**
 * Nirami — DAO de Usuario.
 * Cubre: registro, login, perfil, bloqueo/suspensión, filtros de admin.
 */
public class UsuarioDAO {

    // ── Registro ──────────────────────────────────────────────

    /** Registra un nuevo usuario. Devuelve el id generado o -1 si el correo ya existe. */
    public int registrar(Usuario u) throws SQLException {
        String sql = "INSERT INTO usuarios (nombre, correo, telefono, contrasena_hash, id_rol) "
                   + "VALUES (?, ?, ?, ?, ?)";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, u.getNombre());
            ps.setString(2, u.getCorreo());
            ps.setString(3, u.getTelefono());
            ps.setString(4, u.getContrasenaHash());
            ps.setInt(5,    u.getIdRol());
            ps.executeUpdate();
            ResultSet rs = ps.getGeneratedKeys();
            return rs.next() ? rs.getInt(1) : -1;
        } catch (SQLIntegrityConstraintViolationException e) {
            return -1; // correo duplicado
        }
    }

    // ── Login ─────────────────────────────────────────────────

    /** Busca usuario por correo (para login). Incluye el nombre del rol. */
    public Usuario buscarPorCorreo(String correo) throws SQLException {
        String sql = "SELECT u.*, r.nombre AS rol FROM usuarios u "
                   + "JOIN roles r ON u.id_rol = r.id_rol "
                   + "WHERE u.correo = ?";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, correo);
            ResultSet rs = ps.executeQuery();
            return rs.next() ? mapear(rs) : null;
        }
    }

    /** Incrementa contador de intentos fallidos. Si llega a 5, bloquea la cuenta. */
    public void registrarIntentoFallido(int idUsuario) throws SQLException {
        String sql = "UPDATE usuarios "
                   + "SET intentos_fallidos = intentos_fallidos + 1, "
                   + "    estado = IF(intentos_fallidos + 1 >= 5, 'BLOQUEADO', estado) "
                   + "WHERE id_usuario = ?";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idUsuario);
            ps.executeUpdate();
        }
    }

    /** Resetea intentos fallidos y actualiza última sesión tras login exitoso. */
    public void registrarLoginExitoso(int idUsuario) throws SQLException {
        String sql = "UPDATE usuarios SET intentos_fallidos = 0, ultima_sesion = NOW() "
                   + "WHERE id_usuario = ?";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idUsuario);
            ps.executeUpdate();
        }
    }

    // ── Perfil ────────────────────────────────────────────────

    public Usuario buscarPorId(int idUsuario) throws SQLException {
        String sql = "SELECT u.*, r.nombre AS rol FROM usuarios u "
                   + "JOIN roles r ON u.id_rol = r.id_rol WHERE u.id_usuario = ?";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idUsuario);
            ResultSet rs = ps.executeQuery();
            return rs.next() ? mapear(rs) : null;
        }
    }

    public boolean actualizarPerfil(int idUsuario, String nombre, String telefono,
                                    String fotoPerfil) throws SQLException {
        String sql = fotoPerfil != null
            ? "UPDATE usuarios SET nombre=?, telefono=?, foto_perfil=? WHERE id_usuario=?"
            : "UPDATE usuarios SET nombre=?, telefono=? WHERE id_usuario=?";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, nombre);
            ps.setString(2, telefono);
            if (fotoPerfil != null) {
                ps.setString(3, fotoPerfil);
                ps.setInt(4, idUsuario);
            } else {
                ps.setInt(3, idUsuario);
            }
            return ps.executeUpdate() > 0;
        }
    }

    public boolean actualizarContrasena(int idUsuario, String nuevoHash) throws SQLException {
        String sql = "UPDATE usuarios SET contrasena_hash=? WHERE id_usuario=?";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, nuevoHash);
            ps.setInt(2, idUsuario);
            return ps.executeUpdate() > 0;
        }
    }

    // ── Admin: listados y filtros ─────────────────────────────

    /**
     * Lista usuarios por rol con filtros opcionales de estado y búsqueda de nombre/correo.
     * @param rol       "VENDEDOR" o "CLIENTE"
     * @param estado    "ACTIVO", "SUSPENDIDO", "BLOQUEADO" — null para todos
     * @param busqueda  texto libre en nombre o correo — null para todos
     */
    public List<Usuario> listarPorRol(String rol, String estado, String busqueda)
            throws SQLException {
        StringBuilder sb = new StringBuilder(
            "SELECT u.*, r.nombre AS rol FROM usuarios u "
          + "JOIN roles r ON u.id_rol = r.id_rol WHERE r.nombre = ?");
        if (estado  != null && !estado.isBlank())   sb.append(" AND u.estado = ?");
        if (busqueda != null && !busqueda.isBlank()) sb.append(" AND (u.nombre LIKE ? OR u.correo LIKE ?)");
        sb.append(" ORDER BY u.fecha_registro DESC");

        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sb.toString())) {
            int idx = 1;
            ps.setString(idx++, rol);
            if (estado  != null && !estado.isBlank())   ps.setString(idx++, estado);
            if (busqueda != null && !busqueda.isBlank()) {
                String like = "%" + busqueda + "%";
                ps.setString(idx++, like);
                ps.setString(idx++, like);
            }
            ResultSet rs = ps.executeQuery();
            List<Usuario> lista = new ArrayList<>();
            while (rs.next()) lista.add(mapear(rs));
            return lista;
        }
    }

    /** Cambia el estado de un usuario (ACTIVO / SUSPENDIDO / BLOQUEADO). */
    public boolean cambiarEstado(int idUsuario, String nuevoEstado) throws SQLException {
        String sql = "UPDATE usuarios SET estado=? WHERE id_usuario=?";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, nuevoEstado);
            ps.setInt(2, idUsuario);
            return ps.executeUpdate() > 0;
        }
    }

    // ── Mapeo ResultSet → Usuario ─────────────────────────────

    private Usuario mapear(ResultSet rs) throws SQLException {
        Usuario u = new Usuario();
        u.setIdUsuario(rs.getInt("id_usuario"));
        u.setNombre(rs.getString("nombre"));
        u.setCorreo(rs.getString("correo"));
        u.setTelefono(rs.getString("telefono"));
        u.setContrasenaHash(rs.getString("contrasena_hash"));
        u.setIdRol(rs.getInt("id_rol"));
        u.setRol(rs.getString("rol"));
        u.setFotoPerfil(rs.getString("foto_perfil"));
        u.setEstado(rs.getString("estado"));
        u.setIntentosFallidos(rs.getInt("intentos_fallidos"));
        Timestamp fr = rs.getTimestamp("fecha_registro");
        if (fr != null) u.setFechaRegistro(fr.toLocalDateTime());
        Timestamp us = rs.getTimestamp("ultima_sesion");
        if (us != null) u.setUltimaSesion(us.toLocalDateTime());
        return u;
    }
}
