# ADR-0005: Monolito modular con módulos activables

- **Estado:** Aceptada (2026-11-27)

## Contexto
La plantilla debe servir tanto para tiendas pequeñas como para empresas con varias sedes.

## Decisión
La API es un **monolito modular** (Spring Modulith) con un núcleo siempre activo y módulos opcionales.

- **Núcleo:** seguridad, catálogo, clientes, ventas, inventario básico (stock, entradas, descuento al facturar).
- **Opcionales:** inventario avanzado (ajustes, kardex, alertas), importación CSV, multisede, traslados (requiere multisede), panel de indicadores.

**Prioridad de construcción:** 1) núcleo + inventario avanzado + importación CSV. 2) multisede. 3) traslados + panel, si alcanza el tiempo.

## Reglas
- Un módulo apagado responde "módulo no disponible" en la API, y los clientes ocultan o bloquean sus pantallas (`GET /api/modulos`).
- Las tablas existen siempre. Siempre existe una "Sede principal", así que encender multisede no requiere migrar datos.
- Dependencias: traslados exige multisede. Multisede no se puede apagar con más de una sede activa o con traslados en tránsito.
- Apagar un módulo no borra datos. Cada cambio queda auditado.

## Consecuencias
- Hay que diseñar la multisede en el modelo desde el inicio: stock por sede, usuario asignado a una sede, facturas y movimientos con sede.
- Los límites entre módulos se verifican automáticamente con Spring Modulith.
