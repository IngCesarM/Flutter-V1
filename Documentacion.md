# Documentación del Proyecto: Registro de Empresas

Este documento explica detalladamente cómo funciona la arquitectura de tu aplicación, conectando el frontend en **Flutter** con el backend en **Node.js** y la base de datos **SQL Server**.

---

## 1. Arquitectura General
El proyecto está dividido en 3 capas principales:
1. **Frontend (Flutter):** La aplicación visual que el usuario interactúa. Soporta Web, Escritorio (Windows) y Emuladores Android.
2. **Backend (Node.js API):** El servidor intermedio que recibe las peticiones de Flutter, aplica reglas de negocio y se comunica de forma segura con la base de datos.
3. **Base de Datos (SQL Server):** Tu base de datos `DBDistintivo` donde residen las tablas y los procedimientos almacenados (Stored Procedures).

---

## 2. Cómo funciona el Frontend (Flutter)
Ubicado en la carpeta `C:\Users\MERI\mi_nuevo_proyecto`.
Se usó el patrón de diseño **MVC (Modelo - Vista - Controlador)** nativo, sin usar librerías de terceros pesadas.

### Modelos (`lib/modelo/`)
- Contiene los archivos `estado.dart`, `ciudad.dart`, `colonia.dart` y `empresa.dart`.
- Sirven como "moldes" que transforman el texto crudo JSON (que viene de la API) en objetos oficiales de Dart que la app puede entender, y viceversa (usando `toJson()` y `fromJson()`).

### Controladores (`lib/controlador/`)
- **`api_config.dart`:** Archivo clave. Contiene la variable `apiUrl` que detecta automáticamente en qué plataforma estás corriendo. Si detecta un Android, usará la IP `10.0.2.2` (necesaria para que el emulador vea a tu PC local). En cualquier otra plataforma (Web, Windows) usará `localhost`.
- **`estado_controller.dart`, `ciudad_controller.dart`, `colonia_controller.dart`:** Controladores independientes que se conectan a internet vía HTTP para descargar los catálogos y avisan a la pantalla cuando hay nuevos datos o errores.
- **`empresa_controller.dart`:** Administra todos los campos de texto del formulario y contiene la lógica para armar el modelo `Empresa` y mandarlo por método POST.

### Vistas (`lib/vista/vistas.dart`)
- Es la "Directora de Orquesta". Instancia los 4 controladores y usa un `ListenableBuilder` para redibujar la pantalla *solamente* cuando los controladores reportan un cambio.
- **Cascada de Comboboxes:** Aquí es donde ocurre la magia. Cuando seleccionas un Estado, la vista dispara un evento que le dice al controlador de ciudades: *"Descarga las ciudades de este estado"*.
- **Validaciones Visulales (`Form`):** Se agregó un sistema de `inputFormatters` y `validators` que limitan físicamente lo que el usuario puede teclear:
  - Código Postal: Solo números, exactos 5 dígitos.
  - Teléfonos: Solo números, exactos 10 dígitos.
  - Contacto: Solo letras y espacios mediante una Expresión Regular (RegExp).

---

## 3. Cómo funciona el Backend (Node.js API)
Ubicado en la carpeta `C:\Users\MERI\Downloads\mi_api`.

El archivo principal es `index.js`.
- Utiliza **Express** para levantar un servidor web en el puerto `3000`.
- Utiliza la librería **mssql** para conectarse a tu instancia local de SQL Server.

### Rutas (Endpoints)
- **`GET /api/estados`**: Llama al procedimiento `sp_tblTipoEstadoList`.
- **`GET /api/ciudades/:idEstado`**: Llama a `sp_tblTipoCiudadList` inyectando el ID del estado.
- **`GET /api/colonias/:idEstado/:idCiudad`**: Llama a `sp_tblTipoColoniaList` inyectando ambos IDs.

### Ruta de Guardado y Seguridad (`POST /api/empresas`)
1. **Paso de Seguridad (Prevención de Duplicados):**
   Antes de guardar nada, la API captura el "Nombre" de la empresa que enviaste desde Flutter y le hace un `SELECT` a la tabla `tblTipoEmpresa`. Si ese nombre ya existe, la API **aborta** la operación inmediatamente y devuelve un error HTTP 400.
2. **Paso de Inserción:**
   Si el nombre no existe, llama al procedimiento almacenado `sp_tblTipoEmpresa`.
3. **Auditoría:** La API inyecta de forma automática datos predeterminados obligatorios que tu base de datos exige, tales como el `Estatus = 1`, `Usuario = App_Flutter`, y la `IpConfig = 0.0.0.0`.

---

## 4. Notas Importantes para el Futuro
- **Arranque:** Siempre debes encender tu API primero (ejecutando `node index.js` dentro de su carpeta) antes de abrir tu aplicación Flutter, de lo contrario la app mostrará un mensaje rojo de "Error de Conexión".
- **Despliegue a Producción:** Si el día de mañana decides subir esta API a un servidor real en la nube, solo debes ir a `api_config.dart` en Flutter y cambiar el `localhost` por la dirección web oficial de tu nueva API (ej. `https://mi-api-empresas.com/api`).
- **Seguridad de la BD:** Actualmente las credenciales (`user: SA`, `password: 12345678`) están escritas directamente en tu código de `index.js`. Esto está bien para desarrollo local, pero cuando lo subas a un servidor de producción deberás usar Variables de Entorno (`.env`) por seguridad.
