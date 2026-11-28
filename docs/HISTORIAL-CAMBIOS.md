# Historial de cambios

- 2026-11-27: creación del proyecto, documentación inicial, repositorio en GitHub y backlog inicial de issues. Se toma como referencia el sistema legado `InventoryApp` (Java Swing + MySQL).
- 2026-11-27: extracción de la lógica de negocio del legado (`docs/LOGICA-NEGOCIO-LEGADO.md`): 23 reglas, 15 defectos y mapeo a endpoints.
- 2026-11-27: se agrega al alcance el proceso de control de inventario (stock, entradas de mercancía, ajustes, descuento al facturar, kardex y alertas de stock mínimo): RN-24 a RN-35.
- 2026-11-27: configuración de las skills de gestión (mattpocock-skills): GitHub Issues como gestor de tareas, etiquetas de triage y `docs/agents/`.
- 2026-11-27: se eliminan del repo (incluido el historial) los datos de ejemplo del legado (datos personales y claves). El sistema pasa a ser una plantilla: instalación limpia, administrador inicial e importación CSV (RN-36 a RN-42).
- 2026-11-27: sesión de decisiones (grilling) 1: 7 ADR en `docs/adr/` (Spring Boot 4.2 + Java 25, Kotlin Compose Multiplatform, Keycloak, enfoque por app y roles, monolito modular, planes comerciales, plantilla con CSV). Pendientes registrados como issues en GitHub.
- 2026-11-28: README rediseñado con secciones automáticas y GitHub Action `actualizar-readme` que lo mantiene al día (estado de fases, ADR, stack, estructura, documentación y aportes del equipo).
- 2026-11-28: sesión de decisiones (grilling) 2: se cierran las decisiones de la Fase 1 con los ADR 0008 a 0021 (licencia firmada, impuestos configurables, facturación electrónica con puerto, monorepo y OpenAPI, PostgreSQL 18, UUIDv7, usuarios sobre Keycloak, multisede, anulación, móvil con prioridad a la conexión, PDF, pruebas y seguridad, observabilidad y despliegue en EC2 por fases). El porqué y las fuentes de cada decisión quedan en su issue.
- 2026-11-28: nuevo documento normativo `docs/REGLAS-NEGOCIO.md` (estado de RN-01 a RN-42 y reglas nuevas RN-43 a RN-70). `LOGICA-NEGOCIO-LEGADO.md` queda congelado como registro histórico.
- 2026-11-28: nuevo `docs/TRABAJO-FUTURO.md` (trabajo futuro y lecciones aprendidas, para el capítulo 3 del documento IEEE).
- 2026-11-28: el repositorio se transfiere a la organización de GitHub `stockia-co` (marca **Stockia**). Squash desactivado; Dependabot, secret scanning y push protection activados.
- 2026-11-28: contrato **OpenAPI 3.1 v1** (`api/openapi/`, 59 operaciones, un archivo por módulo, linter Redocly con reglas propias y mock con Prism), `GLOSSARY.md`, migraciones Flyway V1 a V3 (esquema, catálogos base y paquete de país Colombia) con verificación de restricciones, CI `contrato-y-esquema`, `CONTRIBUTING.md` y ADR-0022. Con esto se completa la Fase 1.
