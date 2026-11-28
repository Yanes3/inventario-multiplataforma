# Cómo contribuir

## Estructura (ADR-0011)
| Carpeta | Qué va ahí |
|---|---|
| `api/openapi/` | **Contrato** de la API (fuente de verdad). Un archivo por módulo en `paths/` y piezas compartidas en `components/` |
| `api/` | API Spring Boot (implementa las interfaces generadas desde el contrato) |
| `clients/` | Kotlin Compose Multiplatform: `shared/` (cliente generado), `androidApp/`, `desktopApp/`, `webApp/` |
| `database/migrations/` | Migraciones Flyway `V<n>__<descripcion>.sql`. **Nunca se edita una migración ya integrada**: se crea una nueva |
| `database/tests/` | Verificaciones SQL que corre la CI |
| `infra/` | docker-compose, Caddy, Keycloak y scripts de despliegue |
| `docs/` | Documentación, ADR (`docs/adr/`) y reglas de negocio (`docs/REGLAS-NEGOCIO.md`) |

Reglas que no se rompen:
- Ningún cliente accede directamente a la base de datos: todo pasa por la API.
- No se copian clases de la API en los clientes: se generan desde el contrato.
- Los términos del negocio se traducen solo según `GLOSSARY.md`.

## Flujo de trabajo (ADR-0019)
1. Toma una issue y crea una rama: `feat/<n>-descripcion`, `fix/<n>-descripcion` o `docs/<n>-descripcion`.
2. Haz commits con *Conventional Commits* en español: `feat: ...`, `fix: ...`, `docs: ...`, `chore: ...`.
3. Abre un PR que referencie la issue (`Closes #n`). Otro integrante lo revisa y la CI debe quedar en verde.
4. Integra con **merge commit** o **rebase**. **Squash está desactivado**, porque borra la autoría de cada integrante.
5. Los cambios en `docs/REGLAS-NEGOCIO.md` y `docs/adr/` requieren la aprobación del code owner (`.github/CODEOWNERS`).

## Contrato OpenAPI (ADR-0022)
Requisito: Node.js LTS.

```bash
# Revisar el contrato (las mismas reglas que la CI)
npx @redocly/cli lint

# Unir los módulos en un solo archivo (lo usan los generadores y el mock)
npx @redocly/cli bundle inventario@v1 --output api/openapi/build/inventario-v1.bundled.yaml

# Servidor de prueba en http://localhost:4010 (sin el prefijo /api/v1)
npx @stoplight/prism-cli mock -p 4010 api/openapi/build/inventario-v1.bundled.yaml
```

Cada operación nueva debe declarar:
- `operationId` y `summary`.
- `x-roles`, `x-apps`, `x-module` y `x-rules` (las reglas RN-xx que aplica).
- Respuestas de error con `application/problem+json`.

Si falta algo, el linter lo rechaza.

## Base de datos
Requisito: Docker.

```bash
docker run -d --name stockia-pg -e POSTGRES_PASSWORD=dev -e POSTGRES_DB=inventario -p 5432:5432 postgres:18
for f in $(ls database/migrations/V*__*.sql | sort -V); do psql -h localhost -U postgres -d inventario -v ON_ERROR_STOP=1 -f "$f"; done
psql -h localhost -U postgres -d inventario -v ON_ERROR_STOP=1 -f database/tests/verify_constraints.sql
```

Convenciones (#26, decisión 4):
- Tablas en inglés y snake_case.
- `id uuid DEFAULT uuidv7()`.
- Fechas en `timestamptz` y dinero en `numeric(19,4)`.
- Columnas `created_at`, `updated_at`, `created_by`, `updated_by` y `version`.
- Borrado lógico con `active`.
