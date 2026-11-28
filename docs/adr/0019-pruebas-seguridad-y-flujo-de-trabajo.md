# ADR-0019: Pruebas, seguridad y flujo de trabajo en GitHub

- **Estado:** Aceptada (2026-11-28)
- **Issue:** [#19](https://github.com/stockia-co/inventario-multiplataforma/issues/19)

## Decisión
**Pruebas**
- Unitarias con JUnit 5.
- Integración con **Testcontainers** contra PostgreSQL 18 y Keycloak reales.
- Verificación de módulos con Spring Modulith `verify()`.
- Contrato OpenAPI.
- `shared` con kotlin.test.
- E2E de los flujos críticos con Compose UI tests.
- Importación de CSV con archivos defectuosos.
- Carga con **k6** sobre la numeración.
- Cobertura mínima del 70% en la capa de servicios (JaCoCo).

**Seguridad**
- Automática en la CI: CodeQL, Dependabot, secret scanning con push protection, Trivy y OWASP ZAP *baseline*.
- Pruebas propias: matriz de autorización endpoint × rol × app, BOLA por sede y licencias alteradas.
- Manual: checklist **OWASP ASVS nivel 1**. El pentest profesional queda como trabajo futuro.

**Reglas de negocio como base de las pruebas**
- `docs/REGLAS-NEGOCIO.md` es el documento **normativo**. `LOGICA-NEGOCIO-LEGADO.md` queda congelado.
- Cada prueba cita su regla, por ejemplo `@Tag("RN-27")`. La CI genera la matriz de trazabilidad y **falla si una regla vigente del núcleo no tiene prueba**.
- **CODEOWNERS** protege `docs/REGLAS-NEGOCIO.md` y `docs/adr/`, y se requiere la aprobación del code owner.

**Flujo en GitHub**
- El owner es el code owner. Los colaboradores tienen permiso *Write*.
- `main` protegida: solo por PR, con revisión y CI en verde.
- Una rama por issue y Conventional Commits.
- **Squash prohibido**, porque borra la autoría de cada integrante.
- GitHub Actions compila y prueba cada PR. Las etiquetas `v*` generan los instaladores y el `.apk` en un GitHub Release.

## Consecuencias
- El trabajo colaborativo vale el 40% de la nota y se mide por los commits de cada integrante.
- La matriz de trazabilidad regla → prueba sirve como anexo del documento IEEE.
- GitHub no deja que el autor apruebe su propio PR. Mientras no haya equipo, el owner tiene un *bypass* (#21).
