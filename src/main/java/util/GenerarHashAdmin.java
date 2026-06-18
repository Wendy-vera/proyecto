package util;

/**
 * Nirami — Genera hashes BCrypt para usuarios iniciales.
 * Ejecuta este main, copia el UPDATE y ejecútalo en MySQL Workbench.
 */
public class GenerarHashAdmin {

    public static void main(String[] args) {
        String[][] usuarios = {
            {"Admin@1234",    "admin@nirami.co"},
            {"Vendedor@1234", "maria@test.co"},
            {"Vendedor@1234", "carlos@test.co"},
            {"Cliente@1234",  "lorena@test.co"},
            {"Cliente@1234",  "pedro@test.co"},
        };

        System.out.println("-- Ejecuta estos UPDATE en MySQL Workbench:");
        System.out.println("USE nirami_db;");
        for (String[] u : usuarios) {
            String hash = PasswordUtil.hashear(u[0]);
            System.out.println("UPDATE usuarios SET contrasena_hash = '" + hash
                    + "' WHERE correo = '" + u[1] + "';");
        }
    }
}
