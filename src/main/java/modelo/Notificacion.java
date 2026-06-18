package modelo;

import java.time.LocalDateTime;

/**
 * Nirami — Modelo de Notificación de usuario.
 */
public class Notificacion {

    private int           idNotif;
    private int           idUsuario;
    private String        mensaje;
    private String        tipo;      // INFO, EXITO, ADVERTENCIA, ERROR
    private boolean       leida;
    private LocalDateTime fecha;

    public Notificacion() {}

    public int           getIdNotif()          { return idNotif; }
    public void          setIdNotif(int v)     { idNotif = v; }

    public int           getIdUsuario()        { return idUsuario; }
    public void          setIdUsuario(int v)   { idUsuario = v; }

    public String        getMensaje()          { return mensaje; }
    public void          setMensaje(String v)  { mensaje = v; }

    public String        getTipo()             { return tipo; }
    public void          setTipo(String v)     { tipo = v; }

    public boolean       isLeida()             { return leida; }
    public void          setLeida(boolean v)   { leida = v; }

    public LocalDateTime getFecha()            { return fecha; }
    public void          setFecha(LocalDateTime v){ fecha = v; }
}
