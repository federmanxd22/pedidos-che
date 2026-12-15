# Pedidos Che — Plataforma Web de Delivery

**Materia:** Proyecto e Implementación y Diseño de Web Dinámica (7.° Año — Especialidad: Programación)  
**Instancia:** Trabajo Práctico — Arquitectura y Planificación (Grupal)

---

## 1. Documentación del Alcance (El "Qué" y el "Cómo")

### 1.1 Descripción del Proyecto
**Pedidos Che** es una plataforma web de delivery de comida diseñada para conectar clientes con restaurantes locales de forma ágil y directa.

- **Problemática que resuelve:** Muchos comercios gastronómicos barriales o independientes dependen de mensajería informal (WhatsApp o llamadas) para tomar pedidos, lo que genera errores de carga, falta de actualización del menú y poca visibilidad sobre el estado del pedido. Del lado del cliente, dificulta explorar opciones disponibles y consultar precios actualizados en un solo lugar.
- **Solución propuesta:** Una aplicación web centralizada donde los clientes pueden registrarse, buscar restaurantes, consultar sus menús, armar un carrito de compras y confirmar pedidos online; y donde cada restaurante administra su catálogo de productos y actualiza el estado de los pedidos recibidos (`pendiente`, `en_preparacion`, `enviado`, `entregado`, `cancelado`).
- **Alcance definido:** Plataforma web sencilla, funcional y accesible. **No incluye** seguimiento GPS en tiempo real ni gestión/asignación de repartidores propios.
- **Público objetivo:**
  - **Clientes:** Personas que desean pedir comida online de manera rápida desde el navegador (PC o móvil).
  - **Restaurantes:** Comercios gastronómicos locales que necesitan digitalizar su menú y ordenar la recepción de pedidos.
  - **Administradores:** Responsables de la plataforma encargados de moderar cuentas y mantener la seguridad del sistema.

---

### 1.2 Historias de Usuario (Backlog Inicial)

| ID | Historia de Usuario | Criterios de Aceptación | Prioridad |
| :--- | :--- | :--- | :--- |
| **HU-01** | **Como visitante**, quiero registrarme como cliente o restaurante para poder operar dentro de la plataforma. | El sistema debe validar formato de email único y contraseña segura (hasheada con `password_hash`), asignar el `rol_id` correspondiente en la tabla `usuarios` y devolver un mensaje de confirmación sin iniciar sesión con datos inválidos. | Alta |
| **HU-02** | **Como usuario registrado**, quiero iniciar y cerrar sesión de forma segura para acceder a mis funciones según mi rol. | El sistema debe verificar credenciales contra `password_hash`, comprobar que `activo = 1` y rechazar el acceso si la cuenta está suspendida o las credenciales son incorrectas con un mensaje descriptivo. | Alta |
| **HU-03** | **Como cliente**, quiero gestionar mis direcciones de entrega para elegir fácilmente dónde recibir mis pedidos. | El cliente debe poder crear, listar y marcar una dirección como principal en la tabla `direcciones`. No puede confirmar un pedido sin seleccionar una dirección válida propia. | Media |
| **HU-04** | **Como cliente**, quiero buscar y filtrar restaurantes por nombre o categoría para encontrar opciones disponibles rápidamente. | El sistema debe listar solo restaurantes con `activo = 1`, permitiendo filtrar por `categoria_id` o coincidencia de texto en el nombre y mostrar su horario de atención. | Alta |
| **HU-05** | **Como cliente**, quiero consultar el menú de un restaurante organizado por categorías para ver precios y disponibilidad antes de comprar. | Al ingresar a un restaurante, el sistema debe mostrar sus `categorias_producto` ordenadas y únicamente los productos con `disponible = 1`, incluyendo descripción y precio unitario. | Alta |
| **HU-06** | **Como cliente**, quiero agregar, modificar cantidades o quitar productos de mi carrito para revisar mi compra antes de confirmar. | El carrito debe persistirse en `carrito_items` por cliente, impedir mezclar productos de distintos restaurantes en un mismo pedido (o advertir al usuario) y recalcular el subtotal dinámicamente. | Alta |
| **HU-07** | **Como cliente**, quiero confirmar mi carrito como un pedido online y ver su historial/estado para saber si está pendiente, en preparación o enviado. | Al confirmar, el sistema debe ejecutar una transacción SQL que inserte en `pedidos` (estado inicial `pendiente`), copie los ítems y su `precio_unitario` actual en `detalle_pedido` y vacíe `carrito_items`. | Alta |
| **HU-08** | **Como restaurante**, quiero crear, editar, pausar o eliminar productos de mi menú para mantener mi oferta actualizada. | Solo el usuario dueño del restaurante (`restaurantes.usuario_id`) puede modificar sus propios productos y categorías; si un producto pasa a `disponible = 0`, deja de ofrecerse en el menú público sin alterar pedidos históricos. | Alta |
| **HU-09** | **Como restaurante**, quiero ver los pedidos entrantes y actualizar su estado para informar al cliente el avance de su compra. | El sistema debe listar los pedidos del restaurante ordenados por fecha y permitir transiciones válidas en `estado_id` (`pendiente` → `en_preparacion` → `enviado` → `entregado`, o `cancelado`), actualizando `actualizado_en`. | Alta |
| **HU-10** | **Como usuario administrador**, quiero poder suspender cuentas de usuarios o restaurantes para mantener la seguridad del sitio. | El sistema debe cambiar el campo `activo` a `0` en la base de datos (`usuarios` o `restaurantes`) y rechazar el login del usuario suspendido con un mensaje descriptivo. | Media |

---

### 1.3 Stack Tecnológico Justificado

| Capa | Tecnología | Justificación Técnica |
| :--- | :--- | :--- |
| **Frontend** | **HTML5, CSS3 y JavaScript (ES6+)** | Permiten construir interfaces semánticas, responsivas y dinámicas sin sobrecarga de dependencias externas ni compiladores complejos, facilitando la integración directa con el entorno XAMPP y el consumo de endpoints JSON mediante `fetch()`. |
| **Backend** | **PHP 8+ (Arquitectura Hexagonal básica)** | PHP es el lenguaje estándar del stack XAMPP, cuenta con tipado estricto (`declare(strict_types=1)`), soporte nativo para sesiones y encriptación (`password_hash`/`password_verify`). Organizarlo en capas (`Domain`, `Application`, `Infrastructure`, `Presentation`) desacopla la lógica de negocio de los controladores HTTP y la base de datos. |
| **Base de Datos** | **MySQL / MariaDB (via PDO)** | Motor relacional incluido en XAMPP, ideal para modelar relaciones transaccionales estrictas (usuarios, menús, pedidos y detalles) con soporte `InnoDB` para claves foráneas y transacciones ACID. El acceso mediante **PDO** con sentencias preparadas previene inyecciones SQL. |
| **Entorno y DevOps** | **XAMPP, phpMyAdmin, Git, GitHub y Kanban** | XAMPP unifica servidor Apache, PHP y MariaDB en local para todo el equipo; `.env` protege credenciales fuera del historial de Git; GitHub y un tablero Kanban garantizan trazabilidad de aportes y planificación colaborativa. |

---

## 2. Diseño de Arquitectura y Datos (Backend & API)

### 2.1 Modelo Entidad-Relación (DER)

```mermaid
erDiagram
    roles {
        tinyint id PK
        varchar nombre UK
    }

    usuarios {
        int id PK
        tinyint rol_id FK
        varchar nombre
        varchar email UK
        varchar password_hash
        varchar telefono
        tinyint activo
        datetime creado_en
    }

    direcciones {
        int id PK
        int usuario_id FK
        varchar alias
        varchar calle
        varchar numero
        varchar piso_depto
        varchar localidad
        varchar referencias
        tinyint es_principal
    }

    categorias_restaurante {
        smallint id PK
        varchar nombre UK
    }

    restaurantes {
        int id PK
        int usuario_id FK
        smallint categoria_id FK
        varchar nombre
        text descripcion
        varchar direccion
        varchar telefono
        time horario_apertura
        time horario_cierre
        tinyint activo
        datetime creado_en
    }

    categorias_producto {
        int id PK
        int restaurante_id FK
        varchar nombre
        smallint orden
    }

    productos {
        int id PK
        int restaurante_id FK
        int categoria_producto_id FK
        varchar nombre
        text descripcion
        decimal precio
        varchar imagen_url
        tinyint disponible
        datetime creado_en
    }

    carrito_items {
        int id PK
        int cliente_id FK
        int producto_id FK
        smallint cantidad
        datetime agregado_en
    }

    estados_pedido {
        tinyint id PK
        varchar nombre UK
        varchar descripcion
    }

    pedidos {
        int id PK
        int cliente_id FK
        int restaurante_id FK
        int direccion_id FK
        tinyint estado_id FK
        varchar notas
        datetime creado_en
        datetime actualizado_en
    }

    detalle_pedido {
        int id PK
        int pedido_id FK
        int producto_id FK
        smallint cantidad
        decimal precio_unitario
    }

    roles ||--o{ usuarios : "asigna"
    usuarios ||--o{ direcciones : "posee"
    usuarios ||--o| restaurantes : "administra"
    categorias_restaurante ||--o{ restaurantes : "clasifica"
    restaurantes ||--o{ categorias_producto : "organiza"
    restaurantes ||--o{ productos : "ofrece"
    categorias_producto ||--o{ productos : "agrupa"
    usuarios ||--o{ carrito_items : "guarda"
    productos ||--o{ carrito_items : "integra"
    usuarios ||--o{ pedidos : "realiza"
    restaurantes ||--o{ pedidos : "recibe"
    direcciones ||--o{ pedidos : "recibe_en"
    estados_pedido ||--o{ pedidos : "define_estado"
    pedidos ||--|{ detalle_pedido : "contiene"
    productos ||--o{ detalle_pedido : "figura_en"
```

#### Justificación de Normalización (hasta 3FN)
- **1FN (Primera Forma Normal):** Todos los atributos son atómicos, no existen listas ni columnas repetidas (ej. las direcciones de un cliente y los ítems de un pedido están en tablas separadas) y cada tabla tiene una clave primaria simple (`id`).
- **2FN (Segunda Forma Normal):** Ninguna tabla posee dependencias parciales sobre claves primarias compuestas; además, las relaciones N:M (`pedidos` ↔ `productos` en `detalle_pedido`, y `usuarios` ↔ `productos` en `carrito_items`) tienen restricciones únicas compuestas donde `cantidad` y `precio_unitario` dependen de toda la relación.
- **3FN (Tercera Forma Normal):** No existen dependencias transitivas entre atributos no clave:
  - Los catálogos (`roles`, `categorias_restaurante`, `categorias_producto`, `estados_pedido`) se extraen a tablas dedicadas referenciadas por clave foránea.
  - No se almacena un campo derivado `total` en `pedidos`, sino que se calcula a partir de `SUM(cantidad * precio_unitario)` en `detalle_pedido`.
  - Se guarda `precio_unitario` en `detalle_pedido` porque representa el valor histórico congelado al momento de la compra (evitando que cambios futuros en `productos.precio` alteren pedidos pasados).

> El script SQL completo listo para importar en **phpMyAdmin** (con creación de base de datos, usuario automático, tablas, claves foráneas y catálogos iniciales) se encuentra en [`bdd/init.sql`](bdd/init.sql).

---

### 2.2 Contrato de API (Mockup de Endpoints)

Todos los endpoints serán expuestos desde la capa `php/Presentation` bajo el prefijo `/api` respondiendo en formato `application/json`.

| Módulo | Método | URL | Rol / Auth | Acción |
| :--- | :--- | :--- | :--- | :--- |
| **Salud** | `GET` | `/api/health` | Público | Verifica estado de la API y conexión PDO a MySQL. |
| **Auth** | `POST` | `/api/auth/register` | Público | Registra un nuevo usuario (`cliente` o `restaurante`) validando email único. |
| **Auth** | `POST` | `/api/auth/login` | Público | Autentica credenciales, verifica `activo = 1` e inicia sesión. |
| **Auth** | `POST` | `/api/auth/logout` | Autenticado | Cierra la sesión activa del usuario. |
| **Auth** | `GET` | `/api/auth/me` | Autenticado | Devuelve los datos básicos del usuario autenticado. |
| **Direcciones** | `GET` | `/api/direcciones` | Cliente | Lista las direcciones de entrega guardadas del cliente. |
| **Direcciones** | `POST` | `/api/direcciones` | Cliente | Crea una nueva dirección de entrega para el cliente. |
| **Direcciones** | `DELETE` | `/api/direcciones/{id}` | Cliente | Elimina una dirección perteneciente al cliente. |
| **Restaurantes** | `GET` | `/api/restaurantes` | Público | Lista restaurantes activos (soporta filtros `?categoria_id=` y `?q=`). |
| **Restaurantes** | `GET` | `/api/restaurantes/{id}` | Público | Obtiene el detalle de un restaurante y su menú agrupado por categorías. |
| **Restaurantes** | `POST` | `/api/restaurantes` | Restaurante | Crea el perfil del restaurante asociado al usuario dueño. |
| **Restaurantes** | `PUT` | `/api/restaurantes/{id}` | Restaurante | Actualiza datos operativos (horarios, dirección, descripción) del propio restaurante. |
| **Menú / Productos** | `POST` | `/api/productos` | Restaurante | Crea un nuevo producto dentro de una categoría del propio restaurante. |
| **Menú / Productos** | `PUT` | `/api/productos/{id}` | Restaurante | Actualiza nombre, descripción, precio o disponibilidad de un producto propio. |
| **Menú / Productos** | `DELETE` | `/api/productos/{id}` | Restaurante | Elimina o da de baja un producto del menú propio. |
| **Carrito** | `GET` | `/api/carrito` | Cliente | Obtiene los ítems actuales del carrito del cliente y su total calculado. |
| **Carrito** | `POST` | `/api/carrito/items` | Cliente | Agrega un producto al carrito o incrementa su cantidad. |
| **Carrito** | `PUT` | `/api/carrito/items/{id}` | Cliente | Actualiza la cantidad de un ítem en el carrito. |
| **Carrito** | `DELETE` | `/api/carrito/items/{id}` | Cliente | Quita un ítem del carrito (o vacía el carrito con `DELETE /api/carrito`). |
| **Pedidos** | `POST` | `/api/pedidos` | Cliente | Confirma el carrito en un pedido nuevo (estado `pendiente`) y limpia el carrito. |
| **Pedidos** | `GET` | `/api/pedidos` | Cliente / Restaurante | Lista el historial de pedidos del cliente o los pedidos recibidos por el restaurante. |
| **Pedidos** | `GET` | `/api/pedidos/{id}` | Cliente / Restaurante | Muestra el detalle completo de un pedido (ítems, dirección, estado actual). |
| **Pedidos** | `PATCH` | `/api/pedidos/{id}/estado` | Restaurante | Cambia el estado del pedido (`en_preparacion`, `enviado`, `entregado`, `cancelado`). |
| **Admin** | `PATCH` | `/api/admin/usuarios/{id}/estado` | Admin | Activa o suspende una cuenta (`activo = 0 / 1`). |

---

## 3. Entorno de Desarrollo y DevOps Básico

### 3.1 Estructura del Repositorio

Se implementa una separación limpia entre interfaz (`html/`, `css/`, `js/`), configuración (`config/`), base de datos (`bdd/`), documentación (`docs/`) y backend PHP organizado con **Arquitectura Hexagonal básica**:

```text
TP 1/
├── .env.example              # Plantilla de variables de entorno (sin credenciales reales)
├── .gitignore                # Excluye .env, logs, vendor/, node_modules/ y archivos del SO
├── README.md                 # Documentación principal del proyecto
├── bdd/
│   └── init.sql              # Script SQL completo (BD, usuario, tablas 3FN y catálogos)
├── config/
│   └── config.php            # Lector de .env y conexión PDO compartida ($pdo)
├── css/
│   └── styles.css            # Estilos base de la interfaz
├── docs/
│   └── kanban-guia.md        # Backlog listo para cargar en GitHub Projects / Trello y guía Git grupal
├── html/
│   └── index.html            # Vista principal inicial
├── js/
│   └── app.js                # Lógica inicial de frontend
└── php/
    ├── Domain/               # Entidades y reglas puras del negocio
    ├── Application/          # Casos de uso y servicios de aplicación
    ├── Infrastructure/       # Repositorios PDO e integraciones externas
    └── Presentation/         # Controladores HTTP / endpoints API
        └── health.php        # Endpoint inicial de verificación de API y conexión BD
```

---

### 3.2 Buenas Prácticas de Git y Seguridad
- El archivo [`.gitignore`](.gitignore) bloquea la subida de `.env`, `.env.*` (excepto `.env.example`), `vendor/`, `node_modules/`, archivos `*.log` y archivos temporales de editores/sistema.
- **Cero credenciales en el repositorio:** [`config/config.php`](config/config.php) lee dinámicamente las variables desde `.env` en la raíz del proyecto.

#### Puesta en marcha local (XAMPP)
1. Copiar `.env.example` como `.env` y ajustar las credenciales si corresponde.
2. Abrir **phpMyAdmin** (`http://localhost/phpmyadmin`) con una cuenta administradora e importar [`bdd/init.sql`](bdd/init.sql).
3. Ubicar el proyecto en `C:\xampp\htdocs\TP 1` e iniciar **Apache** y **MySQL** desde el Panel de Control de XAMPP.
4. Verificar la página inicial en `http://localhost/TP%201/html/index.html` y la conexión PDO en `http://localhost/TP%201/php/Presentation/health.php`.

---

### 3.3 Tablero de Gestión (Kanban) y Flujo Grupal
- **Enlace al tablero Kanban:** `PENDIENTE — Pegar aquí la URL de GitHub Projects o Trello del equipo`
- En [`docs/kanban-guia.md`](docs/kanban-guia.md) se encuentra el listado de tareas priorizadas y listas para asignar a los integrantes del grupo en las columnas **Backlog / Por hacer / En progreso / En revisión / Hecho**, junto con los pasos para subir commits de todos los miembros del equipo.
