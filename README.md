# NIRAMI — Ecommerce de Artesanías Colombianas
> Java · JSP · Tomcat · MySQL | Proyecto académico

---

## 🗂️ Estructura del proyecto

```
nirami/
├── sql/
│   └── nirami_db.sql           ← Script completo de base de datos
├── src/
│   ├── modelo/                 ← Clases POJO (Usuario, Producto, Orden…)
│   ├── dao/                    ← Acceso a datos (JDBC puro)
│   ├── controlador/            ← Servlets (Admin, Vendedor, Cliente, Tienda…)
│   │   └── filtros/            ← Filtros Servlet (Auth, Encoding)
│   └── util/                   ← Utilidades (Conexion, PasswordUtil, ArchivoUtil, SesionUtil)
└── web/
    ├── index.jsp               ← Redirige a /tienda
    ├── css/nirami.css          ← Hoja de estilos principal
    ├── js/nirami.js            ← JavaScript principal
    ├── WEB-INF/web.xml         ← Descriptor de despliegue
    └── jsp/
        ├── comun/              ← header, login, registro, errores, notificaciones
        ├── admin/              ← Panel administrador
        ├── vendedor/           ← Panel vendedor
        └── cliente/            ← Tienda, carrito, favoritos, compras, perfil
```

---

## ⚙️ Configuración en NetBeans

### 1. Requisitos previos
| Herramienta    | Versión recomendada |
|----------------|---------------------|
| NetBeans       | 17+                 |
| JDK            | 17 o 21             |
| Apache Tomcat  | 10.1.x              |
| MySQL Server   | 8.0+                |
| MySQL Connector/J | 8.0+ (JAR)      |

### 2. Crear el proyecto en NetBeans
1. **File → New Project → Java with Ant → Java Web → Web Application**
2. Nombre del proyecto: `Nirami`
3. Seleccionar **Apache Tomcat 10.1** como servidor
4. Java EE version: **Jakarta EE 9** o superior

### 3. Copiar archivos al proyecto
```
src/main/java/     ← carpetas modelo/, dao/, controlador/, util/
web/               ← index.jsp, css/, js/, WEB-INF/, jsp/
```

### 4. Agregar dependencias (Libraries)
En **Properties → Libraries → Add JAR/Folder**:

| JAR | Uso |
|-----|-----|
| `mysql-connector-j-8.x.x.jar` | Driver JDBC MySQL |
| `jakarta.servlet-api-5.0.0.jar` | API Servlet (ya incluida en Tomcat 10) |
| `jakarta.servlet.jsp.jstl-3.0.0.jar` | JSTL taglibs |
| `jakarta.servlet.jsp.jstl-api-3.0.0.jar` | JSTL API |

> **Tip NetBeans**: clic derecho en el proyecto → Properties → Libraries → Add Library → busca "JSTL". Si no aparece, descarga de https://mvnrepository.com/artifact/org.glassfish.web/jakarta.servlet.jsp.jstl

### 5. Configurar la base de datos
```sql
-- En MySQL Workbench o línea de comandos:
SOURCE /ruta/al/proyecto/sql/nirami_db.sql;
```

Luego editar `src/util/Conexion.java`:
```java
private static final String URL      = "jdbc:mysql://localhost:3306/nirami_db...";
private static final String USUARIO  = "TU_USUARIO_MYSQL";
private static final String PASSWORD = "TU_PASSWORD_MYSQL";
```

### 6. Carpeta de uploads
Crear la carpeta en el contexto web para que las imágenes persistan:
```
web/uploads/
    productos/
    perfiles/
    categorias/
```
En NetBeans, clic derecho en `web` → New → Folder → `uploads`.

> 📌 **Importante**: Para producción, mueve la carpeta de uploads **fuera** del contexto web y sirve las imágenes con un servlet o configuración estática. Dentro del contexto funcionan en desarrollo pero se pierden al redesplegar el WAR.

### 7. Ejecutar
- Clic derecho en el proyecto → **Run** (o Shift+F6)
- Accede a: `http://localhost:8080/Nirami/`

---

## 👥 Cuentas por defecto

| Rol | Correo | Contraseña |
|-----|--------|------------|
| Administrador | admin@nirami.co | *(ver instrucción abajo)* |

El admin se insertó en la BD con hash placeholder. Para generar el hash real, ejecuta este snippet una vez:
```java
// En cualquier main temporal:
System.out.println(util.PasswordUtil.hashear("Admin@1234"));
// Copia el resultado y actualiza la BD:
// UPDATE usuarios SET contrasena_hash = '<resultado>' WHERE correo = 'admin@nirami.co';
```

---

## 🌐 URLs principales

| Ruta | Descripción |
|------|-------------|
| `/tienda` | Landing pública con catálogo |
| `/login` | Inicio de sesión |
| `/registro` | Crear cuenta (Cliente o Vendedor) |
| `/admin/dashboard` | Panel administrador |
| `/vendedor/dashboard` | Panel vendedor |
| `/cliente/carrito` | Carrito de compras |
| `/cliente/favoritos` | Productos favoritos |
| `/cliente/compras` | Historial de compras |
| `/recibo?orden=ID` | Recibo imprimible / descargable como PDF |
| `/notificaciones` | Centro de notificaciones |

---

## 🎨 Paleta de colores

| Variable | Hex | Uso |
|----------|-----|-----|
| `--naranja` | `#F78F1E` | Primario, logo, CTAs principales |
| `--oscuro`  | `#303242` | Fondo header, sidebar, textos |
| `--azul`    | `#4586FF` | Secundario, precios, botones |
| `--turquesa`| `#01ECD5` | Éxito, badges positivos |
| `--gris`    | `#D5DAEB` | Bordes, fondos neutros |
| `--blanco`  | `#F5F5F5` | Fondo general |

**Tipografía**: `Poppins` (cuerpo) · `Suez One` (títulos y logo)

---

## 📋 Funcionalidades implementadas

### Administrador
- [x] Login / logout
- [x] Dashboard con estadísticas
- [x] Crear, editar, suspender y eliminar categorías
- [x] Ver todos los productos con filtros
- [x] Aprobar / rechazar productos pendientes (con mensaje al vendedor)
- [x] Listar, filtrar, bloquear y suspender vendedores y clientes
- [x] Ver órdenes con filtros de estado y fecha
- [x] Ver recibo de cualquier orden

### Vendedor
- [x] Registro y login
- [x] Dashboard con estadísticas de ventas y pagos
- [x] Crear, editar y eliminar productos
- [x] Ver estado de cada producto (Pendiente / Aprobado / Rechazado + motivo)
- [x] Historial de ventas
- [x] Ver pagos generados
- [x] Editar perfil y foto

### Cliente
- [x] Registro y login
- [x] Explorar tienda con filtros por categoría, búsqueda y orden
- [x] Detalle de producto con galería de imágenes
- [x] Añadir / quitar favoritos (AJAX)
- [x] Carrito: agregar, modificar cantidad, quitar
- [x] Checkout con resumen y confirmación
- [x] Historial de compras con descarga de recibo (HTML imprimible / PDF)
- [x] Historial de productos vistos recientemente
- [x] Editar perfil y foto
- [x] Centro de notificaciones

---

## 🔐 Seguridad implementada
- Hash de contraseñas con SHA-256 + salt aleatorio
- Filtro de autenticación por rol en todas las rutas protegidas
- Bloqueo automático de cuenta tras 5 intentos fallidos
- Validación de extensión y tamaño de archivos subidos
- Escape HTML en JSPs con JSTL `<c:out>`
- Nombres de archivo UUID para evitar colisiones y traversal attacks
