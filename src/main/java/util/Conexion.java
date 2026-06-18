package util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/**
 * Nirami — Utilidad de conexión a MySQL.
 * Configura estas constantes según tu entorno NetBeans/Tomcat.
 */
public class Conexion {

    private static final String URL      = "jdbc:mysql://localhost:3306/nirami_db"
                                         + "?useSSL=false&serverTimezone=America/Bogota"
                                         + "&useUnicode=true&characterEncoding=UTF-8";
    private static final String USUARIO  = "root";
    private static final String PASSWORD = "#Aprendiz2024";

    static {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new ExceptionInInitializerError(
                "Driver MySQL no encontrado. Agrega mysql-connector-j al classpath.\n" + e);
        }
    }

    /** Obtiene una conexión nueva desde DriverManager. */
    public static Connection getConexion() throws SQLException {
        return DriverManager.getConnection(URL, USUARIO, PASSWORD);
    }

    /** Cierra la conexión de forma segura (null-safe). */
    public static void cerrar(Connection con) {
        if (con != null) {
            try { con.close(); } catch (SQLException ignored) {}
        }
    }
}
