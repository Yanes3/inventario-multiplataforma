# ADR-0014: Pantalla propia de usuarios sobre la Admin API de Keycloak

- **Estado:** Aceptada (2026-11-28)
- **Issue:** [#14](https://github.com/stockia-co/inventario-multiplataforma/issues/14)

## Contexto
La consola de Keycloak es técnica, está en inglés y permite cambiar configuración crítica. El ADMIN del negocio necesita algo simple.

## Decisión
- **Pantalla en la web, solo para el ADMIN:** crear usuarios, asignar rol y sedes, activar o desactivar, y forzar el cambio de clave.
- La API se conecta a Keycloak con una **service account** (*client credentials*) que tiene **solo** los roles `manage-users` y `view-users`.
- **Dónde vive cada dato:**
  - **En Keycloak:** usuario, clave, MFA y **rol**, porque viaja en el token.
  - **En la base `inventario`:** el `sub` de Keycloak, las **sedes asignadas**, la sede predeterminada y el estado.
- La consola de Keycloak se usa **solo para la configuración técnica** (federación con AD o Entra ID, políticas).
- Los usuarios federados llegan creados desde el directorio. En la pantalla solo se les asigna rol y sede.

## Alternativas consideradas
- **Usar la consola de Keycloak:** es técnica y peligrosa para un usuario de negocio.
- **Guardar la sede como atributo en Keycloak:** mezcla datos de negocio con datos de identidad.
- **Service account con `realm-admin`:** viola el principio de mínimo privilegio.

## Consecuencias
- La API nunca maneja claves.
- Reemplaza las reglas RN-01 a RN-07 del legado. Regla de negocio: RN-54.
