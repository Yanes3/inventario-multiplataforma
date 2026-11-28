# Inventario Multiplataforma

Sistema de inventario y facturación **Stockia** (web + escritorio + móvil, en Kotlin Compose Multiplatform) sobre una API REST común (Spring Boot 4.2 + Java 25, PostgreSQL 18, Keycloak).
Es el proyecto ACA de Arquitectura de Software de la CUN, trabajo en grupo. Parte del sistema legado `InventoryApp` (Java Swing + MySQL).

**Repo:** `~/Projects/inventario-multiplataforma` · GitHub `stockia-co/inventario-multiplataforma` · **Estado:** fase 1 completa (ADR 0001-0022, contrato OpenAPI v1 y esquema V1); siguiente: fase 2 · **Entrega:** 11/01/2027 (todo subido el 09/01)

## Documentación

- [`api/openapi/`](api/openapi/): **contrato OpenAPI v1** (fuente de verdad de la API). Lint: `npx @redocly/cli lint`
- [`database/migrations/`](database/migrations/): migraciones Flyway; verificación en `database/tests/`
- [`GLOSSARY.md`](GLOSSARY.md): traducción oficial español → inglés de los términos del negocio
- [`CONTRIBUTING.md`](CONTRIBUTING.md): estructura, flujo de trabajo y comandos
- [`docs/ARQUITECTURA.md`](docs/ARQUITECTURA.md): C4, capas, flujos, modelo de datos, problemas del legado, ADR
- [`docs/STACK-TECNOLOGICO.md`](docs/STACK-TECNOLOGICO.md): tecnologías, carpetas, endpoints
- [`docs/CONTEXTO-NEGOCIO.md`](docs/CONTEXTO-NEGOCIO.md): problema, actores, requisitos de la entrega y rúbrica
- [`docs/HISTORIAL-CAMBIOS.md`](docs/HISTORIAL-CAMBIOS.md): changelog
- [`docs/REGLAS-NEGOCIO.md`](docs/REGLAS-NEGOCIO.md): **documento normativo** de reglas de negocio (estado de RN-01..42 y reglas nuevas RN-43..70). Las pruebas citan estos IDs. Protegido por CODEOWNERS
- [`docs/TRABAJO-FUTURO.md`](docs/TRABAJO-FUTURO.md): trabajo futuro y lecciones aprendidas (capítulo 3 del documento IEEE)
- [`docs/LOGICA-NEGOCIO-LEGADO.md`](docs/LOGICA-NEGOCIO-LEGADO.md): análisis histórico del legado (congelado): reglas originales, defectos D-01..15
- [`docs/legacy/inventory_bd_original.sql`](docs/legacy/inventory_bd_original.sql): esquema original (solo estructura, sin datos)

## Reglas del proyecto

- Las tareas viven en **GitHub Issues** (milestones = fases). Cada cambio va por rama + PR que referencia el issue.
- El trabajo colaborativo vale 40% de la nota: los commits deben repartirse entre los integrantes. No hay que concentrarlos en una sola cuenta.
- El documento final sigue la norma IEEE (guía CUN). Las citas de la justificación deben venir de las bases de datos de la biblioteca de la universidad.
- Cada decisión se documenta en su issue con su **porqué** y sus **fuentes**, y después en un ADR. Las issues decididas se titulan "Decisión: ...".
- Integración de PR: *merge commit* o *rebase*, **nunca squash** (borra la autoría de cada integrante).

## Skills relevantes

- `nuevo-proyecto` (global): usada para el arranque.
- `aws-core:*` (global): para el despliegue en AWS.
- `anthropic-skills:docx` (global): para generar el documento IEEE en Word.
- `mattpocock-skills` (plugin de usuario): `/setup-matt-pocock-skills` (configura GitHub Issues como tracker), `/grill-me` (afinar decisiones), `/to-spec` (spec → issue), `/to-tickets` (spec → issues con dependencias), `/triage`. Se invocan solo escribiéndolas a mano.
- Por crear: ninguna por ahora.

## Agent skills

### Issue tracker

Las tareas viven en GitHub Issues de `stockia-co/inventario-multiplataforma` (CLI `gh`), agrupadas por milestones (Fase 1 a 5). See `docs/agents/issue-tracker.md`.

### Triage labels

Etiquetas por defecto: `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`. See `docs/agents/triage-labels.md`.

### Domain docs

Single-context: `GLOSSARY.md` + `docs/adr/` en la raíz. See `docs/agents/domain.md`.

## README automático

`README.md` tiene secciones entre marcadores `<!-- AUTO:<nombre>:inicio/fin -->` que regenera `scripts/readme/actualizar_readme.py` desde `docs/`, `docs/adr/` y las issues y milestones de GitHub. Lo ejecuta la Action `.github/workflows/actualizar-readme.yml` en cada push a `main` y en cada cambio de issues o milestones. **No edites a mano dentro de los marcadores**: cambia la fuente. Fuera de ellos, el README es manual.
