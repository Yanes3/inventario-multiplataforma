# ADR-0022: Contrato OpenAPI v1 y convenciones del modelo de datos

- **Estado:** Aceptada (2026-11-28)
- **Issue:** [#26](https://github.com/stockia-co/inventario-multiplataforma/issues/26). El porqué y las fuentes de cada punto están en sus comentarios.

## Contexto
La Fase 1 tenía cerradas las decisiones de arquitectura (ADR 0001 a 0021), pero no el contrato de la API. Sin contrato, la API y los tres clientes no pueden avanzar en paralelo. Además, Stockia es una **plantilla vendible**: nada local puede quedar fijo en el código.

## Decisión
1. **Contract-first con OpenAPI 3.1.** Primero se escribe el contrato en `api/openapi/`. Con openapi-generator se generan las interfaces Spring y el cliente Kotlin. springdoc 3.x sirve solo para Swagger UI y la prueba de contrato. No se usa la 3.2.1 porque las herramientas todavía no la soportan.
2. **Convenciones**
   - Contrato, código y base de datos en **inglés**. Interfaz traducible (i18n). La traducción oficial de los términos está en `GLOSSARY.md`.
   - **Formatos estándar:** RFC 3339, dinero `{amount, currency}` (ISO 4217, monto como texto decimal), ISO 3166-1, BCP 47, E.164 y UUID.
   - **Lo local es configurable:** tipos de documento con validación por país, impuestos, numeración, emisor electrónico y moneda. Se incluye un **paquete de país** inicial para Colombia.
   - URL en plural y kebab-case, JSON en camelCase, acciones como sub-recursos y versión en la URL (`/api/v1`).
3. **Comportamiento común**
   - Paginación por **cursor** en las listas que crecen y por **página** en los catálogos (máximo 200).
   - Errores **RFC 9457** con `code`, `rule`, `traceId` y `errors[]`.
   - **`ETag` / `If-Match`** en los recursos editables (412 si la versión cambió, 428 si falta la cabecera).
   - **`Idempotency-Key`** en las operaciones de negocio (422 si la clave se reutiliza con otro contenido).
4. **Modelo de datos**
   - **Una empresa por instalación**, sin `company_id`.
   - Stock como **saldo (`branch_stock`) + historial inmutable (`stock_movement`)**, actualizados en la misma transacción.
   - Dinero en `numeric(19,4)` y fechas en `timestamptz`.
   - Columnas comunes en todas las tablas: `id` UUIDv7, `created/updated_at/by` y `version`.
   - Borrado lógico y `audit_log` con `JSONB`.
5. **Seguridad en el contrato**
   - Cada operación declara `x-roles`, `x-apps`, `x-module` y `x-rules`. Es la **fuente única** de la matriz de autorización de las pruebas.
   - La sede activa viaja en `X-Branch-Id`.
   - Los 403 tienen un código distinto para cada causa: `ROLE_NOT_ALLOWED`, `APP_NOT_ALLOWED`, `BRANCH_NOT_ASSIGNED`, `MODULE_NOT_IN_PLAN` (con `requiredPlan`) y `MODULE_DISABLED`.
   - La licencia en período de gracia se avisa con `X-License-Warning`.
6. **Herramientas**
   - Un archivo YAML por módulo, unidos con **Redocly**.
   - **Linter** en cada PR con reglas propias (permisos, Problem Details, camelCase, kebab-case).
   - **Mock con Prism**.
   - CI `contrato-y-esquema`: lint, bundle y migraciones en PostgreSQL 18, más la verificación de restricciones.
7. **Endpoints v1:** 59 operaciones. Incluyen `/me`, traslados (prioridad 3, ya diseñado) y el cierre de caja del EMPLEADO.

## Consecuencias
- Los clientes pueden programar desde el primer día contra el mock. Si la API se aparta del contrato, no compila.
- La base de datos protege por sí misma las reglas que le corresponden, y `database/tests/verify_constraints.sql` lo verifica en la CI: RN-27 (stock negativo), RN-31 (kardex inmutable), RN-51, RN-52, RN-53, RN-57, RN-59, RN-65, sede principal y signo de los movimientos.
- Ajusta el ADR-0009 (redondeo según la moneda) y el ADR-0013 (validación del documento por país).
- **Pendiente de verificar:** las tarifas del IBUA cargadas en el paquete de país provienen de una fuente secundaria. Hay que confirmarlas contra la Resolución DIAN 000247 de 2025.
