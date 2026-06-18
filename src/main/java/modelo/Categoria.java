package modelo;

import java.time.LocalDateTime;

/**
 * Nirami — Modelo de Categoría de artesanía.
 */
public class Categoria {

    private int           idCategoria;
    private String        nombre;
    private String        descripcion;
    private String        imagen;
    private String        estado;         // ACTIVA, SUSPENDIDA
    private LocalDateTime fechaCreacion;
    private int           totalProductos; // calculado en consultas

    public Categoria() {}

    public int           getIdCategoria()       { return idCategoria; }
    public void          setIdCategoria(int v)  { idCategoria = v; }

    public String        getNombre()             { return nombre; }
    public void          setNombre(String v)     { nombre = v; }

    public String        getDescripcion()        { return descripcion; }
    public void          setDescripcion(String v){ descripcion = v; }

    public String        getImagen()             { return imagen; }
    public void          setImagen(String v)     { imagen = v; }

    public String        getEstado()             { return estado; }
    public void          setEstado(String v)     { estado = v; }

    public LocalDateTime getFechaCreacion()      { return fechaCreacion; }
    public void          setFechaCreacion(LocalDateTime v){ fechaCreacion = v; }

    public int           getTotalProductos()     { return totalProductos; }
    public void          setTotalProductos(int v){ totalProductos = v; }

    public boolean isActiva() { return "ACTIVA".equals(estado); }
}
