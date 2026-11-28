# ADR-0001: API central en Spring Boot 4.2 + Java 25

- **Estado:** Aceptada (2026-11-27)

## Contexto
Los tres clientes (web, escritorio y móvil) deben compartir datos y reglas de negocio. El legado accedía a MySQL directamente desde Swing, con SQL concatenado (inyección SQL), claves en texto plano y sin transacciones.

## Decisión
Una única API REST en **Spring Boot 4.2** sobre **Java 25 (LTS)**.

## Alternativas consideradas
- Node.js + Express, .NET: agregan un lenguaje fuera de Java/Kotlin.
- Quarkus, Micronaut: más livianos y con menos documentación. Quarkus queda como alternativa si la memoria en AWS es un problema.
- Javalin: obliga a programar a mano la seguridad y las transacciones.
- Ktor: el servidor quedaría en Kotlin y se pierde la cercanía con el legado.
- Java 27: es la más nueva, pero no es LTS (soporte hasta el 31 de marzo de 2027). Java 25 LTS tiene soporte hasta septiembre de 2030.

## Consecuencias
- Spring Data JPA (consultas parametrizadas), `@Transactional` y Spring Security corrigen los defectos D-01, D-07, D-08 y D-11 del legado.
- La organización en capas Controller → Service → Repository coincide con la arquitectura del documento.
- Soporte gratuito de Spring Boot 4.2 hasta el 31 de diciembre de 2027. Se actualiza versión menor cada 6 meses.
- Consume más memoria (≈300–500 MB), lo que se tiene en cuenta al elegir la instancia en AWS.
