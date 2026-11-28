# Stack tecnológico

> **Decidido** = tiene ADR en [`adr/`](adr/). **Pendiente** = tiene issue abierta con la etiqueta `tipo:decision`.

| Pieza | Tecnología | Estado |
|---|---|---|
| API REST | Spring Boot 4.2 + Java 25 (LTS), monolito modular con Spring Modulith | Decidido ([ADR-0001](adr/0001-api-spring-boot-java25.md), [ADR-0005](adr/0005-monolito-modular-modulos-activables.md)) |
| Clientes (web, escritorio, móvil) | Kotlin + Compose Multiplatform: `.apk`, `.exe`/`.msi`/`.dmg`/`.deb`, web Wasm | Decidido ([ADR-0002](adr/0002-clientes-kotlin-compose-multiplatform.md)) |
| Identidad | Keycloak (OAuth2/OIDC), un cliente por app | Decidido ([ADR-0003](adr/0003-keycloak-identidad.md)) |
| Planes y módulos | Básico / Profesional / Empresarial | Decidido ([ADR-0006](adr/0006-planes-comerciales.md)). Mecanismo de licencia pendiente |
| Base de datos | MySQL 8 (legado) o PostgreSQL | Pendiente |
| Contenedores | Docker + docker-compose (entorno local / plan B) | Propuesto |
| Nube | AWS (bootcamp) | Pendiente |
| CI/CD | GitHub Actions (compila los instaladores por sistema operativo) | Propuesto |
| Código y gestión | GitHub: Issues, Milestones, Pull Requests | Decidido |

## Estructura de carpetas prevista

```
inventario-multiplataforma/
├── api/            # API REST Spring Boot (monolito modular)
├── clients/        # Kotlin Compose Multiplatform
│   ├── shared/     #   modelos, cliente de la API, validaciones, componentes
│   ├── androidApp/ #   → .apk (bodega)
│   ├── desktopApp/ #   → .exe/.msi, .dmg, .deb (punto de venta)
│   └── webApp/     #   → sitio web (administración)
├── infra/          # docker-compose, configuración de Keycloak (realm), despliegue
├── database/       # Scripts SQL (esquema + catálogos), sin datos de empresas
│   └── ejemplos/   # CSV ficticios para demostración / importación
├── releases/       # (o GitHub Releases) .exe y .apk compilados
├── docs/           # Documentación técnica y diagramas
└── README.md
```

## Endpoints previstos (borrador)

Se definen formalmente (OpenAPI) en la fase 1.

| Recurso | Endpoints |
|---|---|
| Auth | Login, cambio y recuperación de clave en **Keycloak** (OIDC). La API solo valida tokens |
| Usuarios | `GET/POST /api/usuarios`, `GET/PUT/DELETE /api/usuarios/{id}` (sincroniza con Keycloak, pendiente) |
| Módulos y licencia | `GET /api/modulos`, `PUT /api/modulos/{id}`, `POST /api/licencia` |
| Clientes | `GET/POST /api/clientes`, `GET/PUT/DELETE /api/clientes/{id}` |
| Productos | `GET/POST /api/productos`, `GET/PUT/DELETE /api/productos/{id}` (DELETE inactiva) |
| Facturas | `GET/POST /api/facturas` (valida y descuenta stock), `GET /api/facturas/{id}`, `GET /api/facturas/{id}/pdf` |
| Inventario | `GET/POST /api/inventario/entradas`, `POST /api/inventario/ajustes`, `GET /api/inventario/alertas`, `GET /api/productos/{id}/kardex` |
| Catálogos | `GET /api/catalogos/{tipos-id,ciudades,iva,perfiles}` |
| Importación CSV | `POST /api/importaciones/{productos,clientes,inventario}`, `GET /api/importaciones/{tipo}/plantilla` |
| Reportes | `GET /api/reportes/facturas?desde=&hasta=` |
