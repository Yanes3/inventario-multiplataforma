# Historial de cambios

- 2026-11-27: creación del proyecto, documentación inicial, repositorio en GitHub y backlog inicial de issues. Se toma como referencia el sistema legado `InventoryApp` (Java Swing + MySQL).
- 2026-11-27: extracción de la lógica de negocio del legado (`docs/LOGICA-NEGOCIO-LEGADO.md`): 23 reglas, 15 defectos y mapeo a endpoints.
- 2026-11-27: se agrega al alcance el proceso de control de inventario (stock, entradas de mercancía, ajustes, descuento al facturar, kardex y alertas de stock mínimo): RN-24 a RN-35.
- 2026-11-27: configuración de las skills de gestión (mattpocock-skills): GitHub Issues como gestor de tareas, etiquetas de triage y `docs/agents/`.
- 2026-11-27: se eliminan del repo (incluido el historial) los datos de ejemplo del legado (datos personales y claves). El sistema pasa a ser una plantilla: instalación limpia, administrador inicial e importación CSV (RN-36 a RN-42).
- 2026-11-27: sesión de decisiones (grilling) 1: 7 ADR en `docs/adr/` (Spring Boot 4.2 + Java 25, Kotlin Compose Multiplatform, Keycloak, enfoque por app y roles, monolito modular, planes comerciales, plantilla con CSV). Pendientes registrados como issues en GitHub.
- 2026-11-28: README rediseñado con secciones automáticas y GitHub Action `actualizar-readme` que lo mantiene al día (estado de fases, ADR, stack, estructura, documentación y aportes del equipo).
