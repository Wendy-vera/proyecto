package dao;

import modelo.PagoVendedor;
import util.Conexion;
import java.sql.*;
import java.util.*;
import java.math.BigDecimal;

/**
 * Nirami — DAO de Pagos a Vendedor.
 */
public class PagoVendedorDAO {

    /** Lista pagos de un vendedor, opcionalmente filtrado por estado. */
    public List<PagoVendedor> listarPorVendedor(int idVendedor, String estado)
            throws SQLException {
        StringBuilder sb = new StringBuilder(
            "SELECT pv.*, uc.nombre AS cliente_nombre "
          + "FROM pagos_vendedor pv "
          + "JOIN ordenes o  ON pv.id_orden   = o.id_orden "
          + "JOIN usuarios uc ON o.id_cliente = uc.id_usuario "
          + "WHERE pv.id_vendedor = ?");
        if (estado != null && !estado.isBlank()) sb.append(" AND pv.estado = ?");
        sb.append(" ORDER BY pv.fecha_generado DESC");

        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sb.toString())) {
            ps.setInt(1, idVendedor);
            if (estado != null && !estado.isBlank()) ps.setString(2, estado);
            return ejecutar(ps);
        }
    }

    /** Suma total de pagos PENDIENTES de cobro para un vendedor. */
    public BigDecimal totalPendiente(int idVendedor) throws SQLException {
        String sql = "SELECT COALESCE(SUM(monto), 0) FROM pagos_vendedor "
                   + "WHERE id_vendedor=? AND estado='PENDIENTE'";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idVendedor);
            ResultSet rs = ps.executeQuery();
            return rs.next() ? rs.getBigDecimal(1) : BigDecimal.ZERO;
        }
    }

    private List<PagoVendedor> ejecutar(PreparedStatement ps) throws SQLException {
        ResultSet rs = ps.executeQuery();
        List<PagoVendedor> lista = new ArrayList<>();
        while (rs.next()) {
            PagoVendedor p = new PagoVendedor();
            p.setIdPago(rs.getInt("id_pago"));
            p.setIdVendedor(rs.getInt("id_vendedor"));
            p.setIdOrden(rs.getInt("id_orden"));
            p.setMonto(rs.getBigDecimal("monto"));
            p.setEstado(rs.getString("estado"));
            p.setClienteNombre(rs.getString("cliente_nombre"));
            Timestamp fg = rs.getTimestamp("fecha_generado");
            if (fg != null) p.setFechaGenerado(fg.toLocalDateTime());
            Timestamp fp = rs.getTimestamp("fecha_pago");
            if (fp != null) p.setFechaPago(fp.toLocalDateTime());
            lista.add(p);
        }
        return lista;
    }
}
