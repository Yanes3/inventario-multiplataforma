# Inventario Multiplataforma

**Plantilla modular de inventario y facturación** para comercios de cualquier tamaño. Tiene tres aplicaciones
(web, escritorio y móvil) sobre una misma API REST, identidad con Keycloak y módulos que se activan según el plan
del cliente. Proyecto ACA de Arquitectura de Software (CUN, Ingeniería de Sistemas).

| App | Enfoque | Entregable |
|---|---|---|
| 🖥️ Escritorio | Punto de venta: facturación, clientes, reportes | `.exe` / `.msi` · `.dmg` · `.deb` |
| 📱 Móvil | Bodega: stock, entradas de mercancía, alertas | `.apk` |
| 🌐 Web | Administración: usuarios, productos, ajustes, importación CSV, indicadores | Sitio web |

## Estado del proyecto

<!-- AUTO:estado:inicio -->
| Fase | Avance | Abiertas | Cerradas |
|---|---|---|---|
| [Fase 1 - Definición de API y arquitectura](https://github.com/stockia-co/inventario-multiplataforma/milestone/1) | █████░░░░░ 46% | 13 | 11 |
| [Fase 2 - Base de datos y API REST](https://github.com/stockia-co/inventario-multiplataforma/milestone/2) | sin tareas aún | 0 | 0 |
| [Fase 3 - Clientes web, escritorio y móvil](https://github.com/stockia-co/inventario-multiplataforma/milestone/3) | sin tareas aún | 0 | 0 |
| [Fase 4 - Despliegue AWS y entregables](https://github.com/stockia-co/inventario-multiplataforma/milestone/4) | sin tareas aún | 0 | 0 |
| [Fase 5 - Documento IEEE y sustentación](https://github.com/stockia-co/inventario-multiplataforma/milestone/5) | sin tareas aún | 0 | 0 |

Tablero completo: [issues](https://github.com/stockia-co/inventario-multiplataforma/issues) · [milestones](https://github.com/stockia-co/inventario-multiplataforma/milestones)
<!-- AUTO:estado:fin -->

## Decisiones de arquitectura

<!-- AUTO:decisiones:inicio -->
| ADR | Decisión | Estado |
|---|---|---|
| [0001](docs/adr/0001-api-spring-boot-java25.md) | API central en Spring Boot 4.2 + Java 25 | Aceptada |
| [0002](docs/adr/0002-clientes-kotlin-compose-multiplatform.md) | Clientes en Kotlin + Compose Multiplatform | Aceptada |
| [0003](docs/adr/0003-keycloak-identidad.md) | Keycloak como proveedor de identidad | Aceptada |
| [0004](docs/adr/0004-enfoque-por-app-y-roles.md) | Un enfoque por app y seguridad por rol + app | Aceptada |
| [0005](docs/adr/0005-monolito-modular-modulos-activables.md) | Monolito modular con módulos activables | Aceptada |
| [0006](docs/adr/0006-planes-comerciales.md) | Planes comerciales que habilitan módulos | Aceptada |
| [0007](docs/adr/0007-plantilla-sin-datos-importacion-csv.md) | El sistema es una plantilla sin datos, con importación CSV | Aceptada |
| [0008](docs/adr/0008-licencia-firmada.md) | Licencia firmada sin conexión para verificar el plan | Aceptada |
| [0009](docs/adr/0009-modelo-de-impuestos-configurable.md) | Modelo de impuestos configurable | Aceptada |
| [0010](docs/adr/0010-facturacion-electronica-puerto.md) | Facturación electrónica fuera de alcance, pero con un puerto preparado | Aceptada |
| [0011](docs/adr/0011-monorepo-openapi.md) | Monorepo con dos builds y OpenAPI como contrato | Aceptada |
| [0012](docs/adr/0012-postgresql-18.md) | PostgreSQL 18, con una instancia y dos bases de datos | Aceptada |
| [0013](docs/adr/0013-identificadores-uuidv7.md) | ID interno UUIDv7 y códigos visibles editables | Aceptada |
| [0014](docs/adr/0014-administracion-de-usuarios.md) | Pantalla propia de usuarios sobre la Admin API de Keycloak | Aceptada |
| [0015](docs/adr/0015-reglas-de-multisede.md) | Reglas de multisede y numeración por sede | Aceptada |
| [0016](docs/adr/0016-anulacion-de-facturas.md) | Anulación total de facturas con devolución de stock | Aceptada |
| [0017](docs/adr/0017-movil-con-prioridad-a-la-conexion.md) | Móvil con prioridad a la conexión y cola solo para entradas | Aceptada |
| [0018](docs/adr/0018-reportes-pdf-en-la-api.md) | La API genera los PDF con plantillas HTML | Aceptada |
| [0019](docs/adr/0019-pruebas-seguridad-y-flujo-de-trabajo.md) | Pruebas, seguridad y flujo de trabajo en GitHub | Aceptada |
| [0020](docs/adr/0020-observabilidad-y-soporte.md) | Observabilidad y soporte | Aceptada |
| [0021](docs/adr/0021-despliegue-ec2-por-fases.md) | Despliegue en una EC2 con docker-compose, por fases | Aceptada |
<!-- AUTO:decisiones:fin -->

## Stack tecnológico

<!-- AUTO:stack:inicio -->
| Pieza | Tecnología | Estado |
|---|---|---|
| API REST | Spring Boot 4.2 + Java 25 (LTS), monolito modular con Spring Modulith | Decidido ([ADR-0001](docs/adr/0001-api-spring-boot-java25.md), [ADR-0005](docs/adr/0005-monolito-modular-modulos-activables.md)) |
| Clientes (web, escritorio, móvil) | Kotlin + Compose Multiplatform: `.apk`, `.exe`/`.msi`/`.dmg`/`.deb`, web Wasm (Kotlin/JS como plan B) | Decidido ([ADR-0002](docs/adr/0002-clientes-kotlin-compose-multiplatform.md)) |
| Contrato API ↔ clientes | OpenAPI (los clientes generan su código desde la especificación) | Decidido ([ADR-0011](docs/adr/0011-monorepo-openapi.md)) |
| Identidad | Keycloak (OAuth2/OIDC), un cliente por app y Admin API para gestionar usuarios | Decidido ([ADR-0003](docs/adr/0003-keycloak-identidad.md), [ADR-0014](docs/adr/0014-administracion-de-usuarios.md)) |
| Planes y licencia | Básico / Profesional / Empresarial, licencia JWT firmada con Ed25519 | Decidido ([ADR-0006](docs/adr/0006-planes-comerciales.md), [ADR-0008](docs/adr/0008-licencia-firmada.md)) |
| Base de datos | PostgreSQL 18 (una instancia, bases `inventario` y `keycloak`), migraciones Flyway | Decidido ([ADR-0012](docs/adr/0012-postgresql-18.md)) |
| Reportes PDF | Thymeleaf (starter oficial) + OpenHTMLtoPDF | Decidido ([ADR-0018](docs/adr/0018-reportes-pdf-en-la-api.md)) |
| Observabilidad | Spring Boot Actuator, logs JSON con ID de correlación, Micrometer/Prometheus | Decidido ([ADR-0020](docs/adr/0020-observabilidad-y-soporte.md)) |
| Pruebas | JUnit 5, Testcontainers, Spring Modulith, kotlin.test, Compose UI tests, k6, JaCoCo | Decidido ([ADR-0019](docs/adr/0019-pruebas-seguridad-y-flujo-de-trabajo.md)) |
| Seguridad en CI | CodeQL, Dependabot, secret scanning, Trivy, OWASP ZAP | Decidido ([ADR-0019](docs/adr/0019-pruebas-seguridad-y-flujo-de-trabajo.md)) |
| Contenedores | Docker + docker-compose (local, plan B y servidor) | Decidido ([ADR-0021](docs/adr/0021-despliegue-ec2-por-fases.md)) |
| Nube | AWS: EC2 t4g.medium, S3 + CloudFront, CloudWatch, Budgets; HTTPS con Caddy | Decidido ([ADR-0021](docs/adr/0021-despliegue-ec2-por-fases.md)) |
| CI/CD | GitHub Actions (pruebas en cada PR, instaladores y `.apk` en GitHub Releases) | Decidido ([ADR-0019](docs/adr/0019-pruebas-seguridad-y-flujo-de-trabajo.md)) |
| Código y gestión | GitHub `stockia-co`: Issues, Milestones, Pull Requests, CODEOWNERS | Decidido |
<!-- AUTO:stack:fin -->

## Estructura del repositorio

<!-- AUTO:estructura:inicio -->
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
<!-- AUTO:estructura:fin -->

## Instalación y ejecución

🚧 Se completará a medida que se construya cada módulo: API, base de datos, Keycloak, apps y despliegue en AWS.

## Documentación

<!-- AUTO:docs:inicio -->
- [`docs/ARQUITECTURA.md`](docs/ARQUITECTURA.md): Arquitectura
- [`docs/CONTEXTO-NEGOCIO.md`](docs/CONTEXTO-NEGOCIO.md): Contexto de negocio
- [`docs/HISTORIAL-CAMBIOS.md`](docs/HISTORIAL-CAMBIOS.md): Historial de cambios
- [`docs/LOGICA-NEGOCIO-LEGADO.md`](docs/LOGICA-NEGOCIO-LEGADO.md): Lógica de negocio del sistema legado (InventoryApp)
- [`docs/REGLAS-NEGOCIO.md`](docs/REGLAS-NEGOCIO.md): Reglas de negocio (documento normativo)
- [`docs/STACK-TECNOLOGICO.md`](docs/STACK-TECNOLOGICO.md): Stack tecnológico
- [`docs/TRABAJO-FUTURO.md`](docs/TRABAJO-FUTURO.md): Trabajo futuro y lecciones aprendidas
- [`docs/adr/`](docs/adr/): registros de decisiones de arquitectura (ADR)
- [`CLAUDE.md`](CLAUDE.md): índice para agentes de IA
<!-- AUTO:docs:fin -->

## Equipo y aportes

<!-- AUTO:equipo:inicio -->
| Integrante | Commits | Participación |
|---|---|---|
| [@Yanes3](https://github.com/Yanes3) | 11 | ██████████ 100% |

> El trabajo colaborativo vale el 40% de la nota: los aportes deben estar repartidos entre todos los integrantes.
<!-- AUTO:equipo:fin -->

---

<sub>Las secciones de estado, decisiones, stack, estructura, documentación y equipo se actualizan solas con la
GitHub Action [`actualizar-readme`](.github/workflows/actualizar-readme.yml) en cada push a `main` y en cada cambio de
issues o milestones. Para editarlas, cambia su fuente (`docs/`, `docs/adr/` o las issues), no el README.
Lo que está fuera de los marcadores `AUTO` se edita a mano.</sub>
