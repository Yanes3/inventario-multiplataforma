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
| [Fase 1 - Definición de API y arquitectura](https://github.com/stockia-co/inventario-multiplataforma/milestone/1) | ████░░░░░░ 36% | 14 | 8 |
| [Fase 2 - Base de datos y API REST](https://github.com/stockia-co/inventario-multiplataforma/milestone/2) | sin tareas aún | 0 | 0 |
| [Fase 3 - Clientes web, escritorio y móvil](https://github.com/stockia-co/inventario-multiplataforma/milestone/3) | sin tareas aún | 0 | 0 |
| [Fase 4 - Despliegue AWS y entregables](https://github.com/stockia-co/inventario-multiplataforma/milestone/4) | ░░░░░░░░░░ 0% | 1 | 0 |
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

**Pendientes (13):**

- [#9](https://github.com/stockia-co/inventario-multiplataforma/issues/9) mecanismo de licencia del plan
- [#10](https://github.com/stockia-co/inventario-multiplataforma/issues/10) IVA (tasas colombianas, precio sin IVA)
- [#11](https://github.com/stockia-co/inventario-multiplataforma/issues/11) organización en un solo repositorio
- [#12](https://github.com/stockia-co/inventario-multiplataforma/issues/12) base de datos MySQL o PostgreSQL
- [#13](https://github.com/stockia-co/inventario-multiplataforma/issues/13) identificadores de producto y cliente
- [#14](https://github.com/stockia-co/inventario-multiplataforma/issues/14) administración de usuarios (pantalla propia o consola de Keycloak)
- [#15](https://github.com/stockia-co/inventario-multiplataforma/issues/15) reglas de multisede (sede del usuario, numeración)
- [#16](https://github.com/stockia-co/inventario-multiplataforma/issues/16) anulación de facturas y devolución de stock
- [#17](https://github.com/stockia-co/inventario-multiplataforma/issues/17) funcionamiento del móvil sin conexión
- [#18](https://github.com/stockia-co/inventario-multiplataforma/issues/18) generación de reportes PDF
- [#19](https://github.com/stockia-co/inventario-multiplataforma/issues/19) estrategia de pruebas, ramas y CI
- [#20](https://github.com/stockia-co/inventario-multiplataforma/issues/20) despliegue en AWS y plan B local
- [#23](https://github.com/stockia-co/inventario-multiplataforma/issues/23) observabilidad y soporte (salud, logs, métricas, diagnóstico)
<!-- AUTO:decisiones:fin -->

## Stack tecnológico

<!-- AUTO:stack:inicio -->
| Pieza | Tecnología | Estado |
|---|---|---|
| API REST | Spring Boot 4.2 + Java 25 (LTS), monolito modular con Spring Modulith | Decidido ([ADR-0001](docs/adr/0001-api-spring-boot-java25.md), [ADR-0005](docs/adr/0005-monolito-modular-modulos-activables.md)) |
| Clientes (web, escritorio, móvil) | Kotlin + Compose Multiplatform: `.apk`, `.exe`/`.msi`/`.dmg`/`.deb`, web Wasm | Decidido ([ADR-0002](docs/adr/0002-clientes-kotlin-compose-multiplatform.md)) |
| Identidad | Keycloak (OAuth2/OIDC), un cliente por app | Decidido ([ADR-0003](docs/adr/0003-keycloak-identidad.md)) |
| Planes y módulos | Básico / Profesional / Empresarial | Decidido ([ADR-0006](docs/adr/0006-planes-comerciales.md)). Mecanismo de licencia pendiente |
| Base de datos | MySQL 8 (legado) o PostgreSQL | Pendiente |
| Contenedores | Docker + docker-compose (entorno local / plan B) | Propuesto |
| Nube | AWS (bootcamp) | Pendiente |
| CI/CD | GitHub Actions (compila los instaladores por sistema operativo) | Propuesto |
| Código y gestión | GitHub: Issues, Milestones, Pull Requests | Decidido |
<!-- AUTO:stack:fin -->

## Estructura del repositorio

<!-- AUTO:estructura:inicio -->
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
<!-- AUTO:estructura:fin -->

## Instalación y ejecución

🚧 Se completará a medida que se construya cada módulo: API, base de datos, Keycloak, apps y despliegue en AWS.

## Documentación

<!-- AUTO:docs:inicio -->
- [`docs/ARQUITECTURA.md`](docs/ARQUITECTURA.md): Arquitectura
- [`docs/CONTEXTO-NEGOCIO.md`](docs/CONTEXTO-NEGOCIO.md): Contexto de negocio
- [`docs/HISTORIAL-CAMBIOS.md`](docs/HISTORIAL-CAMBIOS.md): Historial de cambios
- [`docs/LOGICA-NEGOCIO-LEGADO.md`](docs/LOGICA-NEGOCIO-LEGADO.md): Lógica de negocio del sistema legado (InventoryApp)
- [`docs/STACK-TECNOLOGICO.md`](docs/STACK-TECNOLOGICO.md): Stack tecnológico
- [`docs/adr/`](docs/adr/): registros de decisiones de arquitectura (ADR)
- [`CLAUDE.md`](CLAUDE.md): índice para agentes de IA
<!-- AUTO:docs:fin -->

## Equipo y aportes

<!-- AUTO:equipo:inicio -->
| Integrante | Commits | Participación |
|---|---|---|
| [@Yanes3](https://github.com/Yanes3) | 8 | ██████████ 100% |

> El trabajo colaborativo vale el 40% de la nota: los aportes deben estar repartidos entre todos los integrantes.
<!-- AUTO:equipo:fin -->

---

<sub>Las secciones de estado, decisiones, stack, estructura, documentación y equipo se actualizan solas con la
GitHub Action [`actualizar-readme`](.github/workflows/actualizar-readme.yml) en cada push a `main` y en cada cambio de
issues o milestones. Para editarlas, cambia su fuente (`docs/`, `docs/adr/` o las issues), no el README.
Lo que está fuera de los marcadores `AUTO` se edita a mano.</sub>
