package dao;

import modelo.Orden;
import modelo.OrdenDetalle;
import util.Conexion;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * Nirami — DAO de Órdenes.
 */
public class OrdenDAO {

    /**
     * Registra una orden completa (orden + detalles) en una sola transacción.
     * @return id de la orden creada, o -1 si falló.
     */
    public int registrarOrden(Orden orden) throws SQLException {
        Connection con = null;
        try {
            con = Conexion.getConexion();
            con.setAutoCommit(false);

            // 1. Insertar cabecera de la orden
            String sqlOrden = "INSERT INTO ordenes (id_cliente, subtotal, iva, total, estado) "
                            + "VALUES (?,?,?,?,'CONFIRMADA')";
            PreparedStatement psOrden = con.prepareStatement(sqlOrden, Statement.RETURN_GENERATED_KEYS);
            psOrden.setInt(1, orden.getIdCliente());
            psOrden.setBigDecimal(2, orden.getSubtotal());
            psOrden.setBigDecimal(3, orden.getIva());
            psOrden.setBigDecimal(4, orden.getTotal());
            psOrden.executeUpdate();
            ResultSet rsKey = psOrden.getGeneratedKeys();
            if (!rsKey.next()) { con.rollback(); return -1; }
            int idOrden = rsKey.getInt(1);

            // 2. Insertar cada detalle
            String sqlDet = "INSERT INTO orden_detalle "
                          + "(id_orden, id_producto, id_vendedor, cantidad, precio_unitario, subtotal_linea) "
                          + "VALUES (?,?,?,?,?,?)";
            PreparedStatement psDet = con.prepareStatement(sqlDet);
            for (OrdenDetalle d : orden.getDetalles()) {
                psDet.setInt(1, idOrden);
                psDet.setInt(2, d.getIdProducto());
                psDet.setInt(3, d.getIdVendedor());
                psDet.setInt(4, d.getCantidad());
                psDet.setBigDecimal(5, d.getPrecioUnitario());
                psDet.setBigDecimal(6, d.getSubtotalLinea());
                psDet.addBatch();
            }
            psDet.executeBatch();

            con.commit();
            return idOrden;
        } catch (SQLException e) {
            if (con != null) con.rollback();
            throw e;
        } finally {
            if (con != null) { con.setAutoCommit(true); Conexion.cerrar(con); }
        }
    }

    public Orden buscarPorId(int idOrden) throws SQLException {
        String sql = "SELECT o.*, u.nombre AS cliente_nombre "
                   + "FROM ordenes o JOIN usuarios u ON o.id_cliente = u.id_usuario "
                   + "WHERE o.id_orden = ?";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idOrden);
            ResultSet rs = ps.executeQuery();
            if (!rs.next()) return null;
            Orden o = mapearOrden(rs);
            o.setDetalles(listarDetalles(idOrden));
            return o;
        }
    }

    public List<Orden> listarPorCliente(int idCliente) throws SQLException {
        String sql = "SELECT o.*, u.nombre AS cliente_nombre "
                   + "FROM ordenes o JOIN usuarios u ON o.id_cliente = u.id_usuario "
                   + "WHERE o.id_cliente = ? ORDER BY o.fecha_orden DESC";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idCliente);
            return ejecutarListadoOrdenes(ps);
        }
    }

    /** Admin: todas las órdenes con filtros opcionales. */
    public List<Orden> listarAdmin(String estado, String fechaDesde, String fechaHasta)
            throws SQLException {
        StringBuilder sb = new StringBuilder(
            "SELECT o.*, u.nombre AS cliente_nombre "
          + "FROM ordenes o JOIN usuarios u ON o.id_cliente = u.id_usuario WHERE 1=1");
        if (estado     != null && !estado.isBlank())     sb.append(" AND o.estado = ?");
        if (fechaDesde != null && !fechaDesde.isBlank()) sb.append(" AND DATE(o.fecha_orden) >= ?");
        if (fechaHasta != null && !fechaHasta.isBlank()) sb.append(" AND DATE(o.fecha_orden) <= ?");
        sb.append(" ORDER BY o.fecha_orden DESC");

        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sb.toString())) {
            int idx = 1;
            if (estado     != null && !estado.isBlank())     ps.setString(idx++, estado);
            if (fechaDesde != null && !fechaDesde.isBlank()) ps.setString(idx++, fechaDesde);
            if (fechaHasta != null && !fechaHasta.isBlank()) ps.setString(idx++, fechaHasta);
            return ejecutarListadoOrdenes(ps);
        }
    }

    /** Historial de ventas de un vendedor específico. */
    public List<OrdenDetalle> historialVendedor(int idVendedor) throws SQLException {
        String sql = "SELECT od.*, p.nombre AS producto_nombre, "
                   + "pi.ruta AS imagen_producto, o.fecha_orden, o.estado AS orden_estado, "
                   + "u.nombre AS vend_nombre "
                   + "FROM orden_detalle od "
                   + "JOIN productos p ON od.id_producto = p.id_producto "
                   + "JOIN ordenes   o ON od.id_orden    = o.id_orden "
                   + "JOIN usuarios  u ON od.id_vendedor = u.id_usuario "
                   + "LEFT JOIN producto_imagenes pi "
                   +      "ON pi.id_producto = od.id_producto AND pi.es_principal = 1 "
                   + "WHERE od.id_vendedor = ? ORDER BY o.fecha_orden DESC";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idVendedor);
            ResultSet rs = ps.executeQuery();
            List<OrdenDetalle> lista = new ArrayList<>();
            while (rs.next()) lista.add(mapearDetalle(rs));
            return lista;
        }
    }

    private List<OrdenDetalle> listarDetalles(int idOrden) throws SQLException {
        String sql = "SELECT od.*, p.nombre AS producto_nombre, u.nombre AS vend_nombre, "
                   + "pi.ruta AS imagen_producto "
                   + "FROM orden_detalle od "
                   + "JOIN productos p ON od.id_producto = od.id_producto "
                   + "JOIN usuarios  u ON od.id_vendedor = u.id_usuario "
                   + "LEFT JOIN producto_imagenes pi "
                   +      "ON pi.id_producto = od.id_producto AND pi.es_principal = 1 "
                   + "WHERE od.id_orden = ?";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idOrden);
            ResultSet rs = ps.executeQuery();
            List<OrdenDetalle> lista = new ArrayList<>();
            while (rs.next()) lista.add(mapearDetalle(rs));
            return lista;
        }
    }

    private List<Orden> ejecutarListadoOrdenes(PreparedStatement ps) throws SQLException {
        ResultSet rs = ps.executeQuery();
        List<Orden> lista = new ArrayList<>();
        while (rs.next()) lista.add(mapearOrden(rs));
        return lista;
    }

    private Orden mapearOrden(ResultSet rs) throws SQLException {
        Orden o = new Orden();
        o.setIdOrden(rs.getInt("id_orden"));
        o.setIdCliente(rs.getInt("id_cliente"));
        o.setClienteNombre(rs.getString("cliente_nombre"));
        o.setSubtotal(rs.getBigDecimal("subtotal"));
        o.setIva(rs.getBigDecimal("iva"));
        o.setTotal(rs.getBigDecimal("total"));
        o.setEstado(rs.getString("estado"));
        Timestamp fo = rs.getTimestamp("fecha_orden");
        if (fo != null) o.setFechaOrden(fo.toLocalDateTime());
        return o;
    }

    private OrdenDetalle mapearDetalle(ResultSet rs) throws SQLException {
        OrdenDetalle d = new OrdenDetalle();
        d.setIdDetalle(rs.getInt("id_detalle"));
        d.setIdOrden(rs.getInt("id_orden"));
        d.setIdProducto(rs.getInt("id_producto"));
        d.setIdVendedor(rs.getInt("id_vendedor"));
        d.setCantidad(rs.getInt("cantidad"));
        d.setPrecioUnitario(rs.getBigDecimal("precio_unitario"));
        d.setSubtotalLinea(rs.getBigDecimal("subtotal_linea"));
        try { d.setProductoNombre(rs.getString("producto_nombre")); } catch (SQLException ignored) {}
        try { d.setImagenProducto(rs.getString("imagen_producto")); } catch (SQLException ignored) {}
        try { d.setVendedorNombre(rs.getString("vend_nombre")); } catch (SQLException ignored) {}
        return d;
    }
}
