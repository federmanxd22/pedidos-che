# Guía del Tablero Kanban y Flujo de Trabajo Grupal

Esta guía facilita la creación del tablero **Kanban** (en **GitHub Projects** o **Trello**) y la coordinación de commits entre todos los integrantes del grupo, tal como solicita la consigna.

---

## 1. Columnas recomendadas del Tablero
1. **Backlog** (Historias y tareas planificadas para próximas iteraciones)
2. **Por hacer (To Do)** (Tareas priorizadas para el sprint actual)
3. **En progreso (In Progress)**
4. **En revisión (Review)**
5. **Hecho (Done)**

---

## 2. Tarjetas iniciales para cargar y asignar

### Fase 1 — Base y Autenticación (Prioridad Alta)
- `[Infra] Importar bdd/init.sql y validar conexión PDO con .env`
- `[Backend] Implementar registro de usuarios (POST /api/auth/register)`
- `[Backend] Implementar login/logout y control de cuenta activa (POST /api/auth/login)`
- `[Frontend] Maquetar pantallas de registro e inicio de sesión`

### Fase 2 — Restaurantes y Menús (Prioridad Alta)
- `[Backend] Endpoints públicos de listado y detalle de restaurantes (GET /api/restaurantes)`
- `[Backend] CRUD de productos y categorías para restaurantes (POST/PUT/DELETE /api/productos)`
- `[Frontend] Buscador/filtros de restaurantes y vista de menú`
- `[Frontend] Panel de restaurante para administrar menú`

### Fase 3 — Carrito y Pedidos (Prioridad Alta / Media)
- `[Backend] Gestión de direcciones del cliente (GET/POST/DELETE /api/direcciones)`
- `[Backend] Persistencia del carrito en carrito_items (/api/carrito)`
- `[Backend] Confirmación transaccional de pedido (POST /api/pedidos)`
- `[Backend] Cambio de estado del pedido por restaurante (PATCH /api/pedidos/{id}/estado)`
- `[Frontend] Carrito interactivo, checkout y seguimiento de estado del pedido`

### Fase 4 — Moderación (Prioridad Media)
- `[Backend/Admin] Suspensión y reactivación de cuentas (PATCH /api/admin/usuarios/{id}/estado)`

---

## 3. Cómo registrar aportes de todo el equipo en GitHub

Para cumplir con el requisito *"El historial de commits debe evidenciar aportes de todos los integrantes"*:

1. Un integrante crea el repositorio en GitHub (público o dentro de la organización de la materia) y agrega a sus compañeros como colaboradores.
2. Ese integrante sube la base inicial del proyecto (`git push -u origin main`).
3. Cada integrante clona el repo, configura su identidad local:
   ```bash
   git config user.name "Nombre Apellido"
   git config user.email "tu_email_de_github@ejemplo.com"
   ```
4. Cada integrante crea su copia local de `.env` desde `.env.example` (sin commitear `.env`) y trabaja una tarjeta asignada en una rama propia (por ejemplo `feature/docs-api`, `feature/sql-der`, `feature/frontend-base`), haciendo commits claros y luego mergeando a `main`.
5. Pegar el enlace del tablero Kanban (GitHub Projects o Trello) en la sección **3.3** del `README.md`.
