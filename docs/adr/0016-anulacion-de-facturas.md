# ADR-0016: Anulación total de facturas con devolución de stock

- **Estado:** Aceptada (2026-11-28)
- **Issue:** [#16](https://github.com/stockia-co/inventario-multiplataforma/issues/16)

## Contexto
El legado no permite anular facturas. Es un proceso de negocio nuevo.

## Decisión
- La factura **nunca se borra**: pasa a estado **ANULADA** y conserva su número, que no se reutiliza.
- **El stock vuelve** mediante un **movimiento inverso** en el kardex, en la misma sede y **al costo original**.
- **Motivo obligatorio**, tomado de una lista configurable, más una observación. Se audita quién, cuándo, desde qué app y por qué.
- **Solo el ADMIN anula.** El EMPLEADO puede **solicitar** la anulación desde el punto de venta, y el ADMIN la aprueba o la rechaza.
- Los reportes muestran las **ventas netas** y hay un **reporte de anulaciones** por sede, usuario y motivo.
- La **devolución parcial** (nota crédito) queda como trabajo futuro.

## Alternativas consideradas
- **Borrar la factura:** rompe la numeración y la trazabilidad.
- **Que el EMPLEADO anule:** no hay segregación de funciones.
- **Devolver al costo actual:** distorsiona el costo promedio ponderado (NIIF para pymes, sección 13).

## Consecuencias
- El kardex solo admite inserciones (*append-only*).
- Control interno: quien vende no puede anular su propia venta (COSO).
- Reglas de negocio: RN-59 a RN-62.
