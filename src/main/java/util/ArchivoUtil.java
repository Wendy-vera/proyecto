package util;

import jakarta.servlet.http.Part;
import java.io.File;
import java.io.IOException;
import java.util.UUID;

/**
 * Nirami — Utilidad para guardar imágenes de productos y fotos de perfil.
 * Las imágenes se persisten en disco bajo la carpeta "uploads/" dentro del contexto web.
 */
public class ArchivoUtil {

    /** Extensiones permitidas para imágenes. */
    private static final String[] EXTS_PERMITIDAS = {".jpg", ".jpeg", ".png", ".webp"};

    /**
     * Guarda la parte multipart en disco y devuelve la ruta relativa para guardar en BD.
     *
     * @param part         Parte del multipart recibida en el servlet
     * @param carpetaBase  Ruta absoluta al directorio uploads/ en el servidor
     * @param subcarpeta   Subcarpeta dentro de uploads/ (p.ej. "productos", "perfiles")
     * @return ruta relativa "uploads/subcarpeta/nombreArchivo.ext" o null si no hay archivo
     */
    public static String guardar(Part part, String carpetaBase, String subcarpeta)
            throws IOException {

        if (part == null || part.getSize() == 0) return null;

        String nombreOriginal = obtenerNombreArchivo(part);
        if (nombreOriginal == null || nombreOriginal.isBlank()) return null;

        String ext = obtenerExtension(nombreOriginal);
        if (!esExtensionPermitida(ext)) {
            throw new IllegalArgumentException(
                "Tipo de archivo no permitido. Use: jpg, jpeg, png o webp");
        }

        // Nombre único para evitar colisiones
        String nombreFinal = UUID.randomUUID() + ext;
        String rutaCarpeta = carpetaBase + File.separator + subcarpeta;

        File dir = new File(rutaCarpeta);
        if (!dir.exists()) dir.mkdirs();

        File destino = new File(rutaCarpeta + File.separator + nombreFinal);
        part.write(destino.getAbsolutePath());

        return "uploads/" + subcarpeta + "/" + nombreFinal;
    }

    /** Elimina un archivo en disco dado su path absoluto. */
    public static boolean eliminar(String rutaAbsoluta) {
        if (rutaAbsoluta == null) return false;
        File f = new File(rutaAbsoluta);
        return f.exists() && f.delete();
    }

    // ── privados ──────────────────────────────────────────────

    private static String obtenerNombreArchivo(Part part) {
        String cd = part.getHeader("content-disposition");
        if (cd == null) return null;
        for (String token : cd.split(";")) {
            token = token.trim();
            if (token.startsWith("filename")) {
                return token.substring(token.indexOf('=') + 1).trim()
                            .replace("\"", "");
            }
        }
        return null;
    }

    private static String obtenerExtension(String nombre) {
        int idx = nombre.lastIndexOf('.');
        return idx >= 0 ? nombre.substring(idx).toLowerCase() : "";
    }

    private static boolean esExtensionPermitida(String ext) {
        for (String permitida : EXTS_PERMITIDAS) {
            if (permitida.equals(ext)) return true;
        }
        return false;
    }
}
