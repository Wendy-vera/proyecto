package modelo;

import java.time.LocalDateTime;

/**
 * Nirami — Modelo de Usuario (Cliente, Vendedor y Admin).
 */
public class Usuario {

    private int           idUsuario;
    private String        nombre;
    private String        correo;
    private String        telefono;
    private String        contrasenaHash;
    private int           idRol;
    private String        rol;           // nombre del rol: ADMIN, VENDEDOR, CLIENTE
    private String        fotoPerfil;
    private String        estado;        // ACTIVO, SUSPENDIDO, BLOQUEADO
    private int           intentosFallidos;
    private LocalDateTime fechaRegistro;
    private LocalDateTime ultimaSesion;

    public Usuario() {}

    // ── getters / setters ─────────────────────────────────────

    public int           getIdUsuario()       { return idUsuario; }
    public void          setIdUsuario(int v)  { idUsuario = v; }

    public String        getNombre()          { return nombre; }
    public void          setNombre(String v)  { nombre = v; }

    public String        getCorreo()          { return correo; }
    public void          setCorreo(String v)  { correo = v; }

    public String        getTelefono()        { return telefono; }
    public void          setTelefono(String v){ telefono = v; }

    public String        getContrasenaHash()       { return contrasenaHash; }
    public void          setContrasenaHash(String v){ contrasenaHash = v; }

    public int           getIdRol()           { return idRol; }
    public void          setIdRol(int v)      { idRol = v; }

    public String        getRol()             { return rol; }
    public void          setRol(String v)     { rol = v; }

    public String        getFotoPerfil()      { return fotoPerfil; }
    public void          setFotoPerfil(String v){ fotoPerfil = v; }

    public String        getEstado()          { return estado; }
    public void          setEstado(String v)  { estado = v; }

    public int           getIntentosFallidos()     { return intentosFallidos; }
    public void          setIntentosFallidos(int v){ intentosFallidos = v; }

    public LocalDateTime getFechaRegistro()        { return fechaRegistro; }
    public void          setFechaRegistro(LocalDateTime v){ fechaRegistro = v; }

    public LocalDateTime getUltimaSesion()         { return ultimaSesion; }
    public void          setUltimaSesion(LocalDateTime v){ ultimaSesion = v; }

    /** Comodidad: true si el usuario está activo. */
    public boolean isActivo() { return "ACTIVO".equals(estado); }
}
