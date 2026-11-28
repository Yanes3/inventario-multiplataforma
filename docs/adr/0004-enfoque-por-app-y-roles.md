# ADR-0004: Un enfoque por app y seguridad por rol + app

- **Estado:** Aceptada (2026-11-27)

## Decisión
| App | Enfoque | Roles |
|---|---|---|
| Escritorio (.exe) | Punto de venta: facturar, clientes (crear/editar; inactivar solo ADMIN), consultar productos y stock, reporte PDF | ADMIN, EMPLEADO |
| Móvil (.apk) | Bodega: consultar stock, registrar entradas, alertas de stock mínimo, kardex | ADMIN, EMPLEADO |
| Web | Administración: usuarios y roles, productos (precio, IVA, stock mínimo), clientes, ajustes, importación CSV, kardex, alertas, reportes, indicadores | Solo ADMIN |

Dos roles: **ADMIN** y **EMPLEADO**. La API autoriza combinando **rol + cliente de Keycloak** (el claim `azp`). Por ejemplo, un ajuste solo se acepta si viene de `inventario-web`.

## Alternativas consideradas
- La misma app en los tres entornos, filtrada solo por rol: tres apps iguales, mayor superficie de ataque.
- Un tercer rol BODEGUERO: se puede agregar después en Keycloak sin cambiar la arquitectura.

## Consecuencias
- Mínimo privilegio por dispositivo: perder un celular no expone la facturación, los precios ni la administración.
- Cambios frente al legado: el EMPLEADO puede registrar clientes y ya no puede editar productos ni precios.
