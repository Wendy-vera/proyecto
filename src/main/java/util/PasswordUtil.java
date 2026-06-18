package util;

import org.mindrot.jbcrypt.BCrypt;

/**
 * Nirami — Utilidad de contraseñas con BCrypt.
 * Regla: mínimo 8 chars, al menos 1 número y 1 carácter especial.
 */
public class PasswordUtil {

    private static final String CARACTERES_ESPECIALES = "!@#$%^&*()_+-=[]{}|;':\",./<>?";

    /** Genera un hash BCrypt. */
    public static String hashear(String contrasena) {
        return BCrypt.hashpw(contrasena, BCrypt.gensalt(12));
    }

    /** Verifica contraseña contra hash BCrypt almacenado. */
    public static boolean verificar(String contrasena, String hashAlmacenado) {
        try {
            return BCrypt.checkpw(contrasena, hashAlmacenado);
        } catch (Exception e) {
            return false;
        }
    }

    /** Valida política: mínimo 8 chars, 1 número, 1 carácter especial. */
    public static String validarPolitica(String contrasena) {
        if (contrasena == null || contrasena.length() < 8)
            return "La contraseña debe tener al menos 8 caracteres.";
        boolean tieneNumero   = contrasena.chars().anyMatch(Character::isDigit);
        boolean tieneEspecial = contrasena.chars()
            .anyMatch(c -> CARACTERES_ESPECIALES.indexOf(c) >= 0);
        if (!tieneNumero)   return "La contraseña debe contener al menos un número.";
        if (!tieneEspecial) return "La contraseña debe contener al menos un carácter especial (!@#$...).";
        return null;
    }
}
