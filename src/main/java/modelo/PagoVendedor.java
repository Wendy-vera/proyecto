package modelo;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * Nirami — Modelo de Pago generado a un vendedor por una venta.
 */
public class PagoVendedor {

    private int           idPago;
    private int           idVendedor;
    private int           idOrden;
    private BigDecimal    monto;
    private String        estado;          // PENDIENTE, PAGADO
    private LocalDateTime fechaGenerado;
    private LocalDateTime fechaPago;
    private String        clienteNombre;   // enriquecido en consultas

    public PagoVendedor() {}

    public int           getIdPago()           { return idPago; }
    public void          setIdPago(int v)      { idPago = v; }

    public int           getIdVendedor()       { return idVendedor; }
    public void          setIdVendedor(int v)  { idVendedor = v; }

    public int           getIdOrden()          { return idOrden; }
    public void          setIdOrden(int v)     { idOrden = v; }

    public BigDecimal    getMonto()            { return monto; }
    public void          setMonto(BigDecimal v){ monto = v; }

    public String        getEstado()           { return estado; }
    public void          setEstado(String v)   { estado = v; }

    public LocalDateTime getFechaGenerado()    { return fechaGenerado; }
    public void          setFechaGenerado(LocalDateTime v){ fechaGenerado = v; }

    public LocalDateTime getFechaPago()        { return fechaPago; }
    public void          setFechaPago(LocalDateTime v){ fechaPago = v; }

    public String        getClienteNombre()    { return clienteNombre; }
    public void          setClienteNombre(String v){ clienteNombre = v; }
}
