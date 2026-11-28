# ADR-0011: Monorepo con dos builds y OpenAPI como contrato

- **Estado:** Aceptada (2026-11-28)
- **Issue:** [#11](https://github.com/stockia-co/inventario-multiplataforma/issues/11)

## Contexto
El enunciado pide un único enlace con todo el proyecto. La API (Spring) y los clientes (Compose Multiplatform y Android) usan plugins y ciclos de versión distintos.

## Decisión
```
inventario-multiplataforma/
├── api/            Spring Boot (build Gradle propio)
├── clients/        Compose Multiplatform (build Gradle propio)
│   ├── shared/  androidApp/  desktopApp/  webApp/
├── infra/          docker-compose, Caddy, scripts de despliegue
├── database/       migraciones Flyway y ejemplos/ (CSV ficticios)
├── docs/
└── CONTRIBUTING.md
```
- **Dos builds de Gradle independientes:** `api/` y `clients/`.
- **El contrato entre la API y los clientes es OpenAPI:** la API publica la especificación y los clientes generan su código a partir de ella. No se comparten clases.
- **`CONTRIBUTING.md`** documenta la estructura, dónde va cada cambio y cómo correr cada parte.
- Fuera del monorepo solo queda `inventario-licencias`, el repo privado del ADR-0008.

## Alternativas consideradas
- **Un repo por componente:** rompe el requisito del enlace único.
- **Un solo build de Gradle:** acopla Spring con Android.
- **DTO compartidos con KMP:** ata la API a Kotlin Multiplatform.

## Consecuencias
- Corresponde a la **vista de desarrollo** del modelo 4+1 (Kruchten, 1995): cada contenedor del diagrama C4 tiene su carpeta.
- Cada integrante puede trabajar en su carpeta sin pisar a los demás.
- Ningún cliente accede directamente a la base de datos, que era el defecto principal del legado.

## Referencias
- Kruchten, P. (1995). *The "4+1" View Model of Software Architecture*. IEEE Software 12(6). https://doi.org/10.1109/52.469759
