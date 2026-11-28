# ADR-0008: Licencia firmada sin conexión para verificar el plan

- **Estado:** Aceptada (2026-11-28)
- **Issue:** [#9](https://github.com/stockia-co/inventario-multiplataforma/issues/9)

## Contexto
El ADR-0006 define qué módulos trae cada plan, pero no cómo sabe la API qué plan compró la empresa. El repositorio es público (ADR-0007).

## Decisión
- La licencia es un **JWT firmado con Ed25519** con estos datos: empresa, plan, vencimiento y límites (por ejemplo, número máximo de sedes). La API trae solo la **clave pública** y verifica la firma.
- El ADMIN carga la licencia desde la web.
- **Sin licencia, el sistema arranca en Básico.**
- Al vencer hay **15 días de gracia**. Después la empresa vuelve al Básico **sin borrar datos**: los módulos quedan bloqueados, no eliminados.
- **El generador** (un CLI en Java con la clave privada) vive en el repo privado `inventario-licencias`, dentro de la organización `stockia-co`, y lo mantiene el owner.
- **Licencias de prueba:** tres para "Empresa Demo" (una por plan), con vencimiento poco después de la entrega para mostrar en vivo la gracia, más una licencia Empresarial de desarrollo por integrante, guardada en su `.env` local. Se reparten por un canal privado.
- La clave privada se guarda en un gestor de contraseñas, con respaldo.

## Alternativas consideradas
- **Variable de configuración** (`PLAN=...`): no protege nada.
- **Servidor de licencias en línea:** hay que mantener otro servicio y no funciona sin internet.

## Consecuencias
- La firma asimétrica permite tener el repo público: quien tiene la clave pública verifica, pero no puede emitir.
- **Límite conocido:** como el código es abierto, un programador puede quitar la verificación. La protección real vendría con un SaaS o con compilaciones privadas.
- **Riesgo:** si se pierde la clave privada, no se pueden emitir licencias nuevas. Se mitiga con un respaldo, o rotando el par de claves y reemitiendo las licencias.
- Reglas de negocio: RN-43 y RN-44.
