# ADR-0017: Móvil con prioridad a la conexión y cola solo para entradas

- **Estado:** Aceptada (2026-11-28)
- **Issue:** [#17](https://github.com/stockia-co/inventario-multiplataforma/issues/17)

## Contexto
La app móvil es para la bodega (ADR-0004), donde la señal suele ser mala.

## Decisión
- **La conexión tiene prioridad.** Con señal, cada entrada se envía en el momento y la API la valida. Solo sin señal se encola, con un aviso visible.
- **Lectura en caché:** el stock y las alertas se muestran con su antigüedad.
- **Solo se encolan las entradas**, porque únicamente suman stock y por eso nunca entran en conflicto. Los ajustes se hacen solo en la web y en línea.
- Las entradas en cola **caducan a las 24 horas**.
- **Controles:**
  - Idempotencia con el UUIDv7 generado en el dispositivo (ADR-0013).
  - Documento del proveedor **obligatorio y único** por proveedor.
  - Alerta de posible duplicado y de cantidad atípica.
  - Escaneo del código de barras con pantalla de confirmación.
  - El móvil **no crea productos**.
- Se construye en la **prioridad 2**. Si no hay tiempo, el móvil funciona solo con conexión.

## Alternativas consideradas
- **Solo con conexión:** frustra al usuario en la bodega.
- **Sin conexión total con sincronización bidireccional:** requiere semanas de trabajo y resolver conflictos.
- **Encolar siempre:** la validación llega tarde.

## Consecuencias
- Reglas de negocio: RN-63 a RN-67.

## Referencias
- Shapiro et al. (2011), *Conflict-free Replicated Data Types*. https://doi.org/10.1007/978-3-642-24550-3_29
