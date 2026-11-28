# Inventario Multiplataforma

Sistema de inventario y facturación (web + escritorio Java `.exe` + móvil Kotlin `.apk`) sobre una API REST común.
Es el proyecto ACA de Arquitectura de Software de la CUN, trabajo en grupo. Parte del sistema legado `InventoryApp` (Java Swing + MySQL).

**Repo:** `~/Projects/inventario-multiplataforma` · GitHub `stockia-co/inventario-multiplataforma` · **Estado:** planeación (fase 1: definición de la API)

## Documentación

- [`docs/ARQUITECTURA.md`](docs/ARQUITECTURA.md): C4, capas, flujos, modelo de datos, problemas del legado, ADR
- [`docs/STACK-TECNOLOGICO.md`](docs/STACK-TECNOLOGICO.md): tecnologías, carpetas, endpoints
- [`docs/CONTEXTO-NEGOCIO.md`](docs/CONTEXTO-NEGOCIO.md): problema, actores, requisitos de la entrega y rúbrica
- [`docs/HISTORIAL-CAMBIOS.md`](docs/HISTORIAL-CAMBIOS.md): changelog
- [`docs/LOGICA-NEGOCIO-LEGADO.md`](docs/LOGICA-NEGOCIO-LEGADO.md): reglas de negocio (legado RN-01..23, inventario RN-24..35, plantilla e importación CSV RN-36..42), defectos y mapeo a la API
- [`docs/legacy/inventory_bd_original.sql`](docs/legacy/inventory_bd_original.sql): esquema original (solo estructura, sin datos)

## Reglas del proyecto

- Las tareas viven en **GitHub Issues** (milestones = fases). Cada cambio va por rama + PR que referencia el issue.
- El trabajo colaborativo vale 40% de la nota: los commits deben repartirse entre los integrantes. No hay que concentrarlos en una sola cuenta.
- El documento final sigue la norma IEEE (guía CUN). Las citas de la justificación deben venir de las bases de datos de la biblioteca de la universidad.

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
