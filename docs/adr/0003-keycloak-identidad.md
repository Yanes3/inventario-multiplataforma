# ADR-0003: Keycloak como proveedor de identidad

- **Estado:** Aceptada (2026-11-27)

## Contexto
El sistema es una plantilla para cualquier empresa. Algunas querrán autenticar con su Active Directory, Entra ID o Google.

## Decisión
**Keycloak** (OAuth2/OIDC) en su propio contenedor. La API valida tokens como *resource server*. Cada app es un cliente distinto de Keycloak: `inventario-web`, `inventario-escritorio` e `inventario-movil`.

## Alternativas consideradas
- JWT propio + refresh token: sin dependencias, pero integrar el AD exige cambiar código.
- Amazon Cognito: ata la plantilla a AWS e impide el despliegue local.
- Spring Authorization Server: demasiado complejo para el alcance.

## Consecuencias
- Conectar AD/LDAP, Entra ID y Google se hace por configuración, sin código.
- Ya vienen incluidos: cambio de clave en el primer ingreso (RN-37), recuperación de clave, bloqueo por intentos, MFA y revocación de sesiones.
- La tabla `usuarios` deja de guardar claves. Solo guarda el identificador del usuario en Keycloak para la auditoría.
- Un contenedor adicional (≈1 GB de RAM). Los clientes usan el flujo OAuth2 Authorization Code + PKCE (el login abre el navegador).
