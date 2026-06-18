package modelo;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

/**
 * Nirami — Modelo de Orden de compra.
 */
public class Orden {

    private int              idOrden;
    private int              idCliente;
    private String           clienteNombre;
    private BigDecimal       subtotal;
    private BigDecimal       iva;
    private BigDecimal       total;
    private String           estado;   // PENDIENTE, CONFIRMADA, CANCELADA, ENTREGADA
    private LocalDateTime    fechaOrden;
    private List<OrdenDetalle> detalles;

    public Orden() {}

    public int           getIdOrden()         { return idOrden; }
    public void          setIdOrden(int v)    { idOrden = v; }

    public int           getIdCliente()       { return idCliente; }
    public void          setIdCliente(int v)  { idCliente = v; }

    public String        getClienteNombre()   { return clienteNombre; }
    public void          setClienteNombre(String v){ clienteNombre = v; }

    public BigDecimal    getSubtotal()        { return subtotal; }
    public void          setSubtotal(BigDecimal v){ subtotal = v; }

    public BigDecimal    getIva()             { return iva; }
    public void          setIva(BigDecimal v) { iva = v; }

    public BigDecimal    getTotal()           { return total; }
    public void          setTotal(BigDecimal v){ total = v; }

    public String        getEstado()          { return estado; }
    public void          setEstado(String v)  { estado = v; }

    public LocalDateTime getFechaOrden()      { return fechaOrden; }
    public void          setFechaOrden(LocalDateTime v){ fechaOrden = v; }

    public List<OrdenDetalle> getDetalles()   { return detalles; }
    public void          setDetalles(List<OrdenDetalle> v){ detalles = v; }
}
