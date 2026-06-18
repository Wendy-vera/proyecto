package modelo;

import java.math.BigDecimal;

/**
 * Nirami — Línea de detalle de una orden.
 */
public class OrdenDetalle {

    private int        idDetalle;
    private int        idOrden;
    private int        idProducto;
    private String     productoNombre;
    private String     imagenProducto;
    private int        idVendedor;
    private String     vendedorNombre;
    private int        cantidad;
    private BigDecimal precioUnitario;
    private BigDecimal subtotalLinea;

    public OrdenDetalle() {}

    public int        getIdDetalle()          { return idDetalle; }
    public void       setIdDetalle(int v)     { idDetalle = v; }

    public int        getIdOrden()            { return idOrden; }
    public void       setIdOrden(int v)       { idOrden = v; }

    public int        getIdProducto()         { return idProducto; }
    public void       setIdProducto(int v)    { idProducto = v; }

    public String     getProductoNombre()     { return productoNombre; }
    public void       setProductoNombre(String v){ productoNombre = v; }

    public String     getImagenProducto()     { return imagenProducto; }
    public void       setImagenProducto(String v){ imagenProducto = v; }

    public int        getIdVendedor()         { return idVendedor; }
    public void       setIdVendedor(int v)    { idVendedor = v; }

    public String     getVendedorNombre()     { return vendedorNombre; }
    public void       setVendedorNombre(String v){ vendedorNombre = v; }

    public int        getCantidad()           { return cantidad; }
    public void       setCantidad(int v)      { cantidad = v; }

    public BigDecimal getPrecioUnitario()     { return precioUnitario; }
    public void       setPrecioUnitario(BigDecimal v){ precioUnitario = v; }

    public BigDecimal getSubtotalLinea()      { return subtotalLinea; }
    public void       setSubtotalLinea(BigDecimal v){ subtotalLinea = v; }
}
