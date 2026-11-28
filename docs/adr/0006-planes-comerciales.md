# ADR-0006: Planes comerciales que habilitan módulos

- **Estado:** Aceptada (2026-11-27)

## Decisión
El cliente ve todos los módulos, pero solo puede activar los de su plan. Los demás se muestran bloqueados con el aviso "Disponible en el plan X — Mejorar plan". El ADMIN activa o desactiva los módulos de su plan desde la web.

| Módulo | Básico | Profesional | Empresarial |
|---|---|---|---|
| Núcleo | ✅ | ✅ | ✅ |
| Importación CSV | ✅ | ✅ | ✅ |
| Inventario avanzado | 🔒 | ✅ | ✅ |
| Panel de indicadores | 🔒 | ✅ | ✅ |
| Multisede | 🔒 | 🔒 | ✅ |
| Traslados | 🔒 | 🔒 | ✅ |
| Login con AD / Entra ID | 🔒 | 🔒 | ✅ |

Los precios son una decisión comercial y quedan fuera del sistema.

## Pendiente relacionado
El mecanismo para verificar el plan (licencia firmada propuesta) está en discusión: ver la issue de la licencia.
