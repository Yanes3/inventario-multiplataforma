# ADR-0015: Reglas de multisede y numeración por sede

- **Estado:** Aceptada (2026-11-28)
- **Issue:** [#15](https://github.com/stockia-co/inventario-multiplataforma/issues/15)

## Decisión
**Usuarios y sedes**
- Un EMPLEADO puede tener **varias sedes asignadas**, con una predeterminada.
- Al iniciar la jornada, el empleado elige la **sede activa**. Cada operación queda registrada con esa sede.
- **La API valida** en cada operación que la sede activa esté asignada al usuario.
- Se puede **consultar el stock de otras sedes en modo solo lectura**.
- El **ADMIN es global**.

**Numeración**
- Cada sede tiene su **prefijo, resolución y rango autorizado** (desde/hasta) con vigencia. Ejemplo: `CEN-0001`.
- Hay **alertas** cuando queda el 10% del rango o faltan 30 días para el vencimiento. Si el rango se agota o vence, la sede **no puede facturar**.
- El **consecutivo no tiene huecos**: se toma con `SELECT ... FOR UPDATE` dentro de la transacción de la factura.

**Catálogo y stock**
- El catálogo y los precios son **únicos para la empresa**. El stock, el stock mínimo y las alertas son **por sede**.
- Con el módulo apagado, todo opera en la "Sede principal" (ADR-0005).

## Alternativas consideradas
- **Una sola sede por empleado:** es rígido frente a turnos y refuerzos.
- **Cualquier sede sin asignación:** riesgo de control interno.
- **Secuencias de PostgreSQL para la numeración:** pueden dejar huecos.
- **Precios por sede:** queda como trabajo futuro.

## Consecuencias
- La numeración sigue el modelo de la DIAN, así que la factura electrónica futura (ADR-0010) no requiere migrar datos.
- Reemplaza la regla RN-16 del legado. Reglas de negocio: RN-55 a RN-58.
