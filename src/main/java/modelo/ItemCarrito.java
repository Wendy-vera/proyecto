package modelo;

import java.math.BigDecimal;

/**
 * Nirami — Representa un ítem del carrito de compras.
 * Une Producto + cantidad seleccionada.
 */
public class ItemCarrito {

    private Producto   producto;
    private int        cantidad;

    public ItemCarrito() {}

    public Producto    getProducto()           { return producto; }
    public void        setProducto(Producto p) { producto = p; }

    public int         getCantidad()           { return cantidad; }
    public void        setCantidad(int v)      { cantidad = v; }

    /** Calcula el subtotal = precio × cantidad. */
    public BigDecimal  getSubtotal() {
        if (producto == null || producto.getPrecio() == null) return BigDecimal.ZERO;
        return producto.getPrecio().multiply(BigDecimal.valueOf(cantidad));
    }
}
