# ADR-0002: Clientes en Kotlin + Compose Multiplatform

- **Estado:** Aceptada (2026-11-27)

## Contexto
El enunciado exige tres entregables: web funcional, ejecutable de escritorio (".exe, .jar o equivalente multiplataforma") y paquete móvil (".apk o equivalente"). No exige lenguaje. Se busca que sea fácil de mantener en el tiempo.

## Decisión
Los tres clientes se construyen con **Kotlin + Compose Multiplatform**, con un módulo `shared` (modelos, cliente de la API, validaciones y componentes visuales) y una app por entorno: `androidApp` (.apk), `desktopApp` (.exe/.msi, .dmg, .deb) y `webApp` (Kotlin/Wasm).

## Alternativas consideradas
- Escritorio en Java Swing reutilizando el legado + web React/Vue + móvil Kotlin: tres bases de código y tres lenguajes de interfaz.
- React + Vite, Vue, Angular, Thymeleaf/HTMX, Vaadin para la web.

## Consecuencias
- Un solo lenguaje y un código común para los tres clientes: menos duplicación y reglas sincronizadas.
- Las pantallas Swing del legado no se reutilizan. La lógica pasa a la API.
- Los instaladores de escritorio se compilan en el sistema operativo de cada uno, usando GitHub Actions.
- **Riesgo:** el soporte web (Wasm) es la parte menos madura. Se debe verificar su estado antes de crear el proyecto.
- Si el docente exige que el *código* del escritorio sea Java, se reabre esta decisión.
