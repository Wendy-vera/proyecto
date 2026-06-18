package modelo;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

/**
 * Nirami — Modelo de Producto artesanal.
 * Nota: id_vendedor fue removido de esta tabla.
 * El vendedor se asocia al producto vía orden_detalle.
 */
public class Producto {

    private int           idProducto;
    private String        nombre;
    private String        descripcion;
    private BigDecimal    precio;
    private int           stock;
    private int           idCategoria;
    private String        categoriaNombre;
    private String        vendedorNombre;   // solo para display, no columna en productos
    private int           idVendedor;       // transitorio: usado al crear, se guarda en vendedor_productos
    private String        estado;           // PENDIENTE, APROBADO, RECHAZADO, SUSPENDIDO, EN_CORRECCION
    private int           vistas;
    private LocalDateTime fechaCreacion;
    private LocalDateTime fechaActualizacion;

    private List<String>  imagenes;
    private String        imagenPrincipal;
    private String        observacionModerador;

    public Producto() {}

    // ── getters / setters ──────────────────────────────────────

    public int           getIdProducto()        { return idProducto; }
    public void          setIdProducto(int v)   { idProducto = v; }

    public String        getNombre()             { return nombre; }
    public void          setNombre(String v)     { nombre = v; }

    public String        getDescripcion()        { return descripcion; }
    public void          setDescripcion(String v){ descripcion = v; }

    public BigDecimal    getPrecio()             { return precio; }
    public void          setPrecio(BigDecimal v) { precio = v; }

    public int           getStock()              { return stock; }
    public void          setStock(int v)         { stock = v; }

    public int           getIdCategoria()        { return idCategoria; }
    public void          setIdCategoria(int v)   { idCategoria = v; }

    public String        getCategoriaNombre()    { return categoriaNombre; }
    public void          setCategoriaNombre(String v){ categoriaNombre = v; }

    public String        getVendedorNombre()     { return vendedorNombre; }
    public void          setVendedorNombre(String v){ vendedorNombre = v; }

    public int           getIdVendedor()          { return idVendedor; }
    public void          setIdVendedor(int v)     { idVendedor = v; }

    public String        getEstado()             { return estado; }
    public void          setEstado(String v)     { estado = v; }

    public int           getVistas()             { return vistas; }
    public void          setVistas(int v)        { vistas = v; }

    public LocalDateTime getFechaCreacion()      { return fechaCreacion; }
    public void          setFechaCreacion(LocalDateTime v){ fechaCreacion = v; }

    public LocalDateTime getFechaActualizacion() { return fechaActualizacion; }
    public void          setFechaActualizacion(LocalDateTime v){ fechaActualizacion = v; }

    public List<String>  getImagenes()           { return imagenes; }
    public void          setImagenes(List<String> v){ imagenes = v; }

    public String        getImagenPrincipal()    { return imagenPrincipal; }
    public void          setImagenPrincipal(String v){ imagenPrincipal = v; }

    public String        getObservacionModerador(){ return observacionModerador; }
    public void          setObservacionModerador(String v){ observacionModerador = v; }

    public boolean isAprobado()   { return "APROBADO".equals(estado); }
    public boolean isPendiente()  { return "PENDIENTE".equals(estado); }
    public boolean isRechazado()  { return "RECHAZADO".equals(estado); }
}
