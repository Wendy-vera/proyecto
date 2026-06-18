# NIRAMI — Guía de instalación paso a paso en NetBeans

## Prerrequisitos
- NetBeans 17+  →  https://netbeans.apache.org/
- JDK 17 o 21   →  https://adoptium.net/
- Apache Tomcat 10.1  →  https://tomcat.apache.org/download-10.cgi
- MySQL 8.0+  →  https://dev.mysql.com/downloads/
- MySQL Connector/J  →  https://dev.mysql.com/downloads/connector/j/

---

## Paso 1 — Importar el proyecto en NetBeans

1. Descomprime el ZIP en cualquier carpeta (ej: `C:\proyectos\Nirami`)
2. En NetBeans: **File → Open Project**
3. Navega a la carpeta `Nirami` y ábrela
4. NetBeans la reconocerá como proyecto Web (gracias al `nbproject/`)

---

## Paso 2 — Agregar las librerías

En el panel **Projects**, clic derecho en **Libraries → Add JAR/Folder**

| JAR a agregar | Dónde conseguirlo |
|---|---|
| `mysql-connector-j-8.x.x.jar` | mvnrepository.com → search "mysql connector j" |
| `jakarta.servlet.jsp.jstl-3.0.0.jar` | mvnrepository.com → search "jakarta jstl" |
| `jakarta.servlet.jsp.jstl-api-3.0.0.jar` | Mismo resultado anterior |

> **Atajo**: coloca los 3 JARs en `web/WEB-INF/lib/` y NetBeans los detecta solo.

---

## Paso 3 — Configurar el servidor Tomcat

1. **Tools → Servers → Add Server → Apache Tomcat or TomEE**
2. Selecciona la carpeta de instalación de Tomcat 10.1
3. Asigna usuario/clave de admin (o usa los defaults)
4. En Properties del proyecto → **Run** → selecciona este servidor

---

## Paso 4 — Crear la base de datos

Abre **MySQL Workbench** (o línea de comandos) y ejecuta:
```sql
SOURCE C:/ruta/a/Nirami/sql/nirami_db.sql;
```

Opcionalmente, carga datos de prueba:
```sql
SOURCE C:/ruta/a/Nirami/sql/datos_prueba.sql;
```

---

## Paso 5 — Configurar la conexión

Edita el archivo `src/util/Conexion.java`:
```java
private static final String URL      = "jdbc:mysql://localhost:3306/nirami_db?useSSL=false&serverTimezone=America/Bogota&useUnicode=true&characterEncoding=utf8mb4";
private static final String USUARIO  = "root";      // ← tu usuario
private static final String PASSWORD = "12345";     // ← tu contraseña
```

---

## Paso 6 — Generar hash del administrador

1. Abre `src/util/GenerarHashAdmin.java`
2. Clic derecho → **Run File**
3. Copia el hash que aparece en la consola
4. Ejecuta en MySQL:
```sql
UPDATE nirami_db.usuarios
SET contrasena_hash = 'EL_HASH_COPIADO'
WHERE correo = 'admin@nirami.co';
```

> Si usaste `datos_prueba.sql`, también actualiza los usuarios de prueba con hashes reales.

---

## Paso 7 — Ejecutar

- Clic derecho en el proyecto → **Clean and Build**
- Luego → **Run** (Shift + F6)
- Abre el navegador en: **http://localhost:8080/Nirami/**

---

## Credenciales iniciales

| Rol | Correo | Contraseña |
|---|---|---|
| Admin | admin@nirami.co | Admin@1234 (después del paso 6) |
| Vendedor | maria@test.co | Test@1234 (con datos de prueba) |
| Cliente | lucia@test.co | Test@1234 (con datos de prueba) |

---

## Estructura de URLs

| URL | Descripción |
|---|---|
| `/` | Redirige a la tienda |
| `/tienda` | Landing + catálogo público |
| `/tienda?cat=1` | Filtrar por categoría |
| `/tienda?q=mochila` | Buscar productos |
| `/producto?id=1` | Detalle de producto |
| `/login` | Iniciar sesión |
| `/registro` | Crear cuenta |
| `/logout` | Cerrar sesión |
| `/cliente/carrito` | Carrito |
| `/cliente/checkout` | Confirmar compra |
| `/cliente/compras` | Historial de compras |
| `/cliente/favoritos` | Productos favoritos |
| `/cliente/recientes` | Vistos recientemente |
| `/cliente/perfil` | Perfil del cliente |
| `/vendedor/dashboard` | Panel vendedor |
| `/vendedor/productos` | Mis productos |
| `/vendedor/ventas` | Historial de ventas |
| `/vendedor/pagos` | Mis pagos |
| `/admin/dashboard` | Panel administrador |
| `/admin/productos` | Todos los productos |
| `/admin/productos/pendientes` | Aprobar/rechazar |
| `/admin/categorias` | Gestión de categorías |
| `/admin/vendedores` | Gestión de vendedores |
| `/admin/clientes` | Gestión de clientes |
| `/admin/ordenes` | Ver todas las órdenes |
| `/recibo?orden=ID` | Recibo imprimible |
| `/notificaciones` | Centro de notificaciones |

---

## Solución de problemas comunes

### Error: "Driver MySQL no encontrado"
→ El JAR `mysql-connector-j` no está en el classpath. Colócalo en `web/WEB-INF/lib/`

### Error 500 al iniciar
→ Verifica usuario/contraseña en `Conexion.java` y que MySQL esté corriendo

### Las imágenes no se muestran
→ Asegúrate de que existen las carpetas `web/uploads/productos/`, `perfiles/`, `categorias/`

### Error de JSTL: "No hay ninguna biblioteca registrada"
→ Agrega `jakarta.servlet.jsp.jstl-3.0.0.jar` y su API en `WEB-INF/lib/`

### Tomcat dice "puerto 8080 en uso"
→ Cambia el puerto en `tomcat/conf/server.xml` o cierra el proceso que usa ese puerto

### Error: "Acceso denegado" al hacer login
→ El hash de la contraseña no fue actualizado. Repite el Paso 6.
