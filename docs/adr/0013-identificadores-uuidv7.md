# ADR-0013: ID interno UUIDv7 y códigos visibles editables

- **Estado:** Aceptada (2026-11-28)
- **Issue:** [#13](https://github.com/stockia-co/inventario-multiplataforma/issues/13)

## Contexto
El legado usa el código de texto como llave primaria, así que cambiarlo rompe las facturas y los movimientos que lo referencian.

## Decisión
- **ID interno de todas las entidades:** **UUIDv7**, generado con `uuidv7()` de PostgreSQL 18. No se muestra ni se edita.
- **Producto:** **SKU** único por empresa y editable (es la llave de la importación CSV) y **código de barras** EAN/UPC opcional y único.
- **Cliente:** **tipo y número de documento**, únicos en conjunto. Los tipos de documento son un catálogo configurable y su validación es una **estrategia por país**. En Colombia, para el NIT se valida el **dígito de verificación**. *Ajustado el 2026-11-28 por la #26.*
- Un cliente **"Consumidor final"** predefinido.

## Alternativas consideradas
- **Código de texto como llave primaria:** no se puede editar.
- **Consecutivo `bigint`:** se puede enumerar en las URL y no se puede generar sin conexión.
- **UUIDv4:** fragmenta los índices.

## Consecuencias
- Evita la enumeración de recursos (OWASP API1: BOLA).
- Permite generar IDs en el móvil sin conexión (ADR-0017).
- Reglas de negocio: RN-51 a RN-53.

## Referencias
- RFC 9562 (UUIDs): https://www.rfc-editor.org/rfc/rfc9562
- PostgreSQL 18, *UUID Functions*: https://www.postgresql.org/docs/18/functions-uuid.html
