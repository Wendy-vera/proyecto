package dao;

import modelo.Categoria;
import util.Conexion;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * Nirami — DAO de Categoría.
 */
public class CategoriaDAO {

    public int crear(Categoria c) throws SQLException {
        String sql = "INSERT INTO categorias (nombre, descripcion, imagen) VALUES (?,?,?)";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, c.getNombre());
            ps.setString(2, c.getDescripcion());
            ps.setString(3, c.getImagen());
            ps.executeUpdate();
            ResultSet rs = ps.getGeneratedKeys();
            return rs.next() ? rs.getInt(1) : -1;
        } catch (SQLIntegrityConstraintViolationException e) {
            return -1; // nombre duplicado
        }
    }

    public boolean editar(Categoria c) throws SQLException {
        String sql = "UPDATE categorias SET nombre=?, descripcion=?, imagen=? WHERE id_categoria=?";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, c.getNombre());
            ps.setString(2, c.getDescripcion());
            ps.setString(3, c.getImagen());
            ps.setInt(4, c.getIdCategoria());
            return ps.executeUpdate() > 0;
        }
    }

    /**
     * Elimina solo si no hay productos asociados.
     * @return 0=ok, -1=tiene productos, -2=error BD
     */
    public int eliminar(int idCategoria) throws SQLException {
        try (Connection con = Conexion.getConexion()) {
            // verificar productos
            PreparedStatement chk = con.prepareStatement(
                "SELECT COUNT(*) FROM productos WHERE id_categoria=?");
            chk.setInt(1, idCategoria);
            ResultSet rs = chk.executeQuery();
            rs.next();
            if (rs.getInt(1) > 0) return -1;

            PreparedStatement del = con.prepareStatement(
                "DELETE FROM categorias WHERE id_categoria=?");
            del.setInt(1, idCategoria);
            return del.executeUpdate() > 0 ? 0 : -2;
        }
    }

    public boolean cambiarEstado(int idCategoria, String estado) throws SQLException {
        String sql = "UPDATE categorias SET estado=? WHERE id_categoria=?";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, estado);
            ps.setInt(2, idCategoria);
            return ps.executeUpdate() > 0;
        }
    }

    public Categoria buscarPorId(int id) throws SQLException {
        String sql = "SELECT c.*, COUNT(p.id_producto) AS total_productos "
                   + "FROM categorias c LEFT JOIN productos p ON c.id_categoria = p.id_categoria "
                   + "WHERE c.id_categoria = ? GROUP BY c.id_categoria";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            ResultSet rs = ps.executeQuery();
            return rs.next() ? mapear(rs) : null;
        }
    }

    public List<Categoria> listarTodas() throws SQLException {
        String sql = "SELECT c.*, COUNT(p.id_producto) AS total_productos "
                   + "FROM categorias c LEFT JOIN productos p ON c.id_categoria = p.id_categoria "
                   + "GROUP BY c.id_categoria ORDER BY c.nombre";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            return ejecutarListado(ps);
        }
    }

    public List<Categoria> listarActivas() throws SQLException {
        String sql = "SELECT c.*, COUNT(p.id_producto) AS total_productos "
                   + "FROM categorias c LEFT JOIN productos p "
                   +      "ON c.id_categoria = p.id_categoria AND p.estado='APROBADO' "
                   + "WHERE c.estado = 'ACTIVA' "
                   + "GROUP BY c.id_categoria ORDER BY c.nombre";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            return ejecutarListado(ps);
        }
    }

    private List<Categoria> ejecutarListado(PreparedStatement ps) throws SQLException {
        ResultSet rs = ps.executeQuery();
        List<Categoria> lista = new ArrayList<>();
        while (rs.next()) lista.add(mapear(rs));
        return lista;
    }

    private Categoria mapear(ResultSet rs) throws SQLException {
        Categoria c = new Categoria();
        c.setIdCategoria(rs.getInt("id_categoria"));
        c.setNombre(rs.getString("nombre"));
        c.setDescripcion(rs.getString("descripcion"));
        c.setImagen(rs.getString("imagen"));
        c.setEstado(rs.getString("estado"));
        c.setTotalProductos(rs.getInt("total_productos"));
        Timestamp fc = rs.getTimestamp("fecha_creacion");
        if (fc != null) c.setFechaCreacion(fc.toLocalDateTime());
        return c;
    }
}
