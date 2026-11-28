# Stack tecnológico

> **Decidido** = tiene ADR en [`adr/`](adr/). Las versiones se verificaron el 2026-11-28 (ver cada ADR).

| Pieza | Tecnología | Estado |
|---|---|---|
| API REST | Spring Boot 4.2 + Java 25 (LTS), monolito modular con Spring Modulith | Decidido ([ADR-0001](adr/0001-api-spring-boot-java25.md), [ADR-0005](adr/0005-monolito-modular-modulos-activables.md)) |
| Clientes (web, escritorio, móvil) | Kotlin + Compose Multiplatform: `.apk`, `.exe`/`.msi`/`.dmg`/`.deb`, web Wasm (Kotlin/JS como plan B) | Decidido ([ADR-0002](adr/0002-clientes-kotlin-compose-multiplatform.md)) |
| Contrato API ↔ clientes | OpenAPI (los clientes generan su código desde la especificación) | Decidido ([ADR-0011](adr/0011-monorepo-openapi.md)) |
| Identidad | Keycloak (OAuth2/OIDC), un cliente por app y Admin API para gestionar usuarios | Decidido ([ADR-0003](adr/0003-keycloak-identidad.md), [ADR-0014](adr/0014-administracion-de-usuarios.md)) |
| Planes y licencia | Básico / Profesional / Empresarial, licencia JWT firmada con Ed25519 | Decidido ([ADR-0006](adr/0006-planes-comerciales.md), [ADR-0008](adr/0008-licencia-firmada.md)) |
| Base de datos | PostgreSQL 18 (una instancia, bases `inventario` y `keycloak`), migraciones Flyway | Decidido ([ADR-0012](adr/0012-postgresql-18.md)) |
| Reportes PDF | Thymeleaf (starter oficial) + OpenHTMLtoPDF | Decidido ([ADR-0018](adr/0018-reportes-pdf-en-la-api.md)) |
| Observabilidad | Spring Boot Actuator, logs JSON con ID de correlación, Micrometer/Prometheus | Decidido ([ADR-0020](adr/0020-observabilidad-y-soporte.md)) |
| Pruebas | JUnit 5, Testcontainers, Spring Modulith, kotlin.test, Compose UI tests, k6, JaCoCo | Decidido ([ADR-0019](adr/0019-pruebas-seguridad-y-flujo-de-trabajo.md)) |
| Seguridad en CI | CodeQL, Dependabot, secret scanning, Trivy, OWASP ZAP | Decidido ([ADR-0019](adr/0019-pruebas-seguridad-y-flujo-de-trabajo.md)) |
| Contenedores | Docker + docker-compose (local, plan B y servidor) | Decidido ([ADR-0021](adr/0021-despliegue-ec2-por-fases.md)) |
| Nube | AWS: EC2 t4g.medium, S3 + CloudFront, CloudWatch, Budgets; HTTPS con Caddy | Decidido ([ADR-0021](adr/0021-despliegue-ec2-por-fases.md)) |
| CI/CD | GitHub Actions (pruebas en cada PR, instaladores y `.apk` en GitHub Releases) | Decidido ([ADR-0019](adr/0019-pruebas-seguridad-y-flujo-de-trabajo.md)) |
| Código y gestión | GitHub `stockia-co`: Issues, Milestones, Pull Requests, CODEOWNERS | Decidido |

## Estructura de carpetas prevista

```
inventario-multiplataforma/
├── api/            # API REST Spring Boot (monolito modular), build Gradle propio
├── clients/        # Kotlin Compose Multiplatform, build Gradle propio
│   ├── shared/     #   modelos, cliente generado desde OpenAPI, validaciones, componentes
│   ├── androidApp/ #   → .apk (bodega)
│   ├── desktopApp/ #   → .exe/.msi, .dmg, .deb (punto de venta)
│   └── webApp/     #   → sitio web (administración)
├── infra/          # docker-compose, Caddyfile, realm de Keycloak, scripts de despliegue
├── database/       # Migraciones Flyway (esquema + catálogos), sin datos de empresas
│   └── ejemplos/   # CSV ficticios para demostración / importación
├── docs/           # Documentación técnica, ADR y diagramas
├── CONTRIBUTING.md # Convenciones para contribuir
└── README.md
```

Los ejecutables compilados se publican en **GitHub Releases** (etiquetas `v*`).

## Endpoints previstos (borrador)

Se definen formalmente en OpenAPI durante la Fase 1.

| Recurso | Endpoints |
|---|---|
| Auth | Login, cambio y recuperación de clave en **Keycloak** (OIDC). La API solo valida tokens |
| Usuarios | `GET/POST /api/usuarios`, `GET/PUT /api/usuarios/{id}` (sincroniza con Keycloak, asigna rol y sedes) |
| Módulos y licencia | `GET /api/modulos`, `PUT /api/modulos/{id}`, `POST /api/licencia`, `GET /api/diagnostico` |
| Sedes | `GET/POST /api/sedes`, `PUT /api/sedes/{id}`, `POST /api/sedes/{id}/rangos` |
| Impuestos | `GET/POST /api/impuestos`, `PUT /api/impuestos/{id}` |
| Clientes | `GET/POST /api/clientes`, `GET/PUT /api/clientes/{id}` (inactivar en lugar de borrar) |
| Productos | `GET/POST /api/productos`, `GET/PUT /api/productos/{id}`, `GET /api/productos?codigoBarras=` |
| Facturas | `GET/POST /api/facturas`, `GET /api/facturas/{id}`, `GET /api/facturas/{id}/pdf?formato=carta\|tirilla` |
| Anulaciones | `POST /api/facturas/{id}/solicitudes-anulacion`, `POST /api/facturas/{id}/anulacion` (solo ADMIN) |
| Inventario | `GET/POST /api/inventario/entradas`, `POST /api/inventario/ajustes`, `GET /api/inventario/alertas`, `GET /api/productos/{id}/kardex`, `GET /api/inventario/stock?sede=` |
| Importación CSV | `POST /api/importaciones/{productos,clientes,inventario}`, `GET /api/importaciones/{tipo}/plantilla` |
| Reportes | `GET /api/reportes/{ventas,inventario,kardex,anulaciones}?desde=&hasta=&sede=` (JSON y `.pdf`) |
| Salud | `GET /actuator/health` |
