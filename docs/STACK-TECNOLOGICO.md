# Stack tecnológico

> Lo **obligatorio** viene del enunciado y del docente. Lo **propuesto** se confirma en los issues de decisión de la
> fase 1 del repositorio.

| Pieza | Tecnología | Origen |
|---|---|---|
| Escritorio | Java (Swing) empaquetado como `.exe` | Obligatorio (docente) |
| Móvil | Kotlin (Android), entregable `.apk` | Obligatorio (docente) |
| Web | React + Vite | Propuesto |
| API REST | Spring Boot (Java 21) | Propuesto |
| Base de datos | MySQL 8 | Heredado del sistema legado |
| Autenticación | JWT | Propuesto |
| Contenedores | Docker + docker-compose (entorno local) | Propuesto |
| Nube | AWS (bootcamp): API, BD gestionada y hosting web | Propuesto |
| Código y gestión | GitHub: Issues, Milestones, Pull Requests | Definido |

## Estructura de carpetas prevista

```
inventario-multiplataforma/
├── api/            # API REST
├── web/            # Sitio web
├── desktop/        # Cliente de escritorio Java → .exe
├── mobile/         # App Android Kotlin → .apk
├── database/       # Scripts SQL (esquema + datos de ejemplo)
├── releases/       # (o GitHub Releases) .exe y .apk compilados
├── docs/           # Documentación técnica y diagramas
└── README.md
```

## Endpoints previstos (borrador)

Se definen formalmente (OpenAPI) en la fase 1.

| Recurso | Endpoints |
|---|---|
| Auth | `POST /api/auth/login`, `PUT /api/auth/clave` |
| Usuarios | `GET/POST /api/usuarios`, `GET/PUT/DELETE /api/usuarios/{id}` |
| Clientes | `GET/POST /api/clientes`, `GET/PUT/DELETE /api/clientes/{id}` |
| Productos | `GET/POST /api/productos`, `GET/PUT/DELETE /api/productos/{id}`, `PATCH /api/productos/{id}/stock` |
| Facturas | `GET/POST /api/facturas`, `GET /api/facturas/{id}`, `GET /api/facturas/{id}/pdf` |
| Reportes | `GET /api/reportes/facturas?desde=&hasta=` |
