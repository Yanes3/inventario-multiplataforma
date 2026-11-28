# ADR-0012: PostgreSQL 18, con una instancia y dos bases de datos

- **Estado:** Aceptada (2026-11-28)
- **Issue:** [#12](https://github.com/stockia-co/inventario-multiplataforma/issues/12)

## Contexto
El legado usa MySQL. Keycloak necesita su propia base de datos. El esquema se rediseña de todas formas (IDs, multisede, impuestos, kardex).

## Decisión
- **PostgreSQL 18**, en **una instancia** con dos bases de datos: `inventario` y `keycloak`, cada una con su propio usuario.
- Migraciones con **Flyway**. Respaldos automáticos: `pg_dump` diario a S3 (ADR-0021) y `pg_dump` en local.

## Por qué la versión 18
Es la más nueva que cumple tres condiciones al mismo tiempo:

| Versión | Soportada por Keycloak | Estable en RDS | Fin de soporte |
|---|---|---|---|
| 17 | ✅ | ✅ | nov 2029 |
| **18** | ✅ (Red Hat prueba la 18.4) | ✅ desde 14/11/2025 | **nov 2030** |
| 19 | ❌ | ❌ (solo vista previa) | — |

## Alternativas consideradas
- **MySQL 8:** el equipo lo conoce, pero Keycloak se prueba principalmente sobre PostgreSQL, y MySQL tiene licencia dual GPL/comercial.
- **Dos instancias:** duplica el costo sin necesidad, porque cada empresa tiene su propia instalación.

## Consecuencias
- Se aprovechan `CHECK` (stock no negativo), `JSONB` (auditoría y licencia) y `uuidv7()` (ADR-0013).
- **Trabajo futuro:** Multi-AZ, réplica de lectura e instancia separada para Keycloak.
