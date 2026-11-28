# ADR-0020: Observabilidad y soporte

- **Estado:** Aceptada (2026-11-28)
- **Issue:** [#23](https://github.com/stockia-co/inventario-multiplataforma/issues/23)

## Contexto
Ninguna decisión cubría cómo saber qué pasa con el sistema en producción ni cómo dar soporte. Multi-AZ resuelve la disponibilidad, no la observabilidad.

## Decisión
1. **Salud:** `/actuator/health` (API, base de datos y Keycloak).
2. **Logs JSON con ID de correlación.** Cuando hay un error, el usuario ve un **código de referencia** (por ejemplo, "Error ref. 7F3A-21").
3. **Métricas** con Micrometer en formato Prometheus, tanto técnicas como de negocio.
4. **Alertas** con CloudWatch y AWS Budgets (ADR-0021).
5. **Pantalla "Acerca de / Diagnóstico"** para el ADMIN: versión, plan, vigencia de la licencia, estado de los servicios y un botón "Copiar diagnóstico".
6. Los logs **no incluyen** claves, tokens ni datos personales completos (Ley 1581 de 2012).

La auditoría de negocio va en la base de datos (ADR-0005).

## Alternativas consideradas
- **Logs de texto plano:** no se pueden correlacionar.
- **Trazas distribuidas (OpenTelemetry):** son para microservicios. Quedan como trabajo futuro.
- **APM comercial:** tiene costo y genera dependencia del proveedor.

## Consecuencias
- Solo se usan componentes estándar de Spring Boot, sin atarse a AWS.
- Regla de negocio: RN-69.
