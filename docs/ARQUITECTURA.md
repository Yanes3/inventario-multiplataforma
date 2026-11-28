# Arquitectura

> Estado: **en definición**. Las decisiones tomadas están en [`adr/`](adr/). Las pendientes son issues abiertas
> con la etiqueta `tipo:decision` (milestone Fase 1).

## Visión general

Es una arquitectura **cliente-servidor** cuya API es un **monolito modular por capas** con módulos activables según
el plan del cliente. Los tres clientes (Kotlin Compose Multiplatform) se autentican con **Keycloak** y consumen la
misma API por HTTP/JSON. Para documentarla se usa el **modelo C4** (contexto, contenedores y componentes).

```mermaid
graph TD
    subgraph Clientes [Kotlin Compose Multiplatform + módulo shared]
        WEB[Web · administración<br/>solo ADMIN]
        DESK[Escritorio · punto de venta<br/>.exe / .dmg / .deb]
        MOB[Móvil · bodega<br/>.apk]
    end

    KC[Keycloak<br/>identidad OIDC<br/>AD / Entra ID / Google opcional]

    subgraph Servidor
        API[API REST Spring Boot<br/>núcleo + módulos activables]
        DB[(Base de datos)]
    end

    WEB & DESK & MOB -- login OIDC + PKCE --> KC
    WEB & DESK & MOB -- HTTPS / JSON + token --> API
    API -- valida token: rol + app --> KC
    API -- SQL --> DB
```

## Capas de la API

```mermaid
graph LR
    C[Controller<br/>REST, validación de entrada] --> S[Service<br/>reglas de negocio]
    S --> R[Repository<br/>acceso a datos]
    R --> DB[(MySQL)]
    S -.usa.-> D[Dominio<br/>Producto, Cliente, Usuario, Factura]
```

## Flujo principal: crear una factura

```mermaid
sequenceDiagram
    actor V as Vendedor
    participant CL as Cliente (web/escritorio/móvil)
    participant API as API REST
    participant DB as MySQL

    V->>CL: Inicia sesión
    CL->>API: POST /auth/login
    API->>DB: Verifica usuario y hash de clave
    API-->>CL: JWT
    V->>CL: Arma factura (cliente + productos)
    CL->>API: POST /facturas (JWT)
    API->>DB: Transacción: factura + detalle + descuenta stock
    API-->>CL: 201 Factura creada
```

## Modelo de datos (base del legado, con mejoras previstas)

```mermaid
erDiagram
    USUARIOS { varchar idUsuario PK  int idPerfil  varchar clave }
    CLIENTES { varchar idCliente PK  varchar nombres  varchar apellidos  varchar telefono }
    PRODUCTOS { varchar idProducto PK  varchar descripcion  int precio  int stock "nuevo" }
    FACTURA { int idFactura PK  varchar idCliente FK  date fecha }
    DETALLEFACTURA { int idFactura PK  int idLinea PK  varchar idProducto FK  int precio  int cantidad }

    CLIENTES ||--o{ FACTURA : tiene
    FACTURA ||--|{ DETALLEFACTURA : contiene
    PRODUCTOS ||--o{ DETALLEFACTURA : aparece_en
```

Mejoras sobre el esquema original: llaves foráneas (hoy no existen), columna `stock` en `productos` (hoy no se
controlan existencias) y claves de usuario guardadas como hash.

## Sistema legado

El punto de partida es `InventoryApp`, una aplicación Java 8 Swing hecha en NetBeans. El script original de la BD está en
[`legacy/inventory_bd_original.sql`](legacy/inventory_bd_original.sql). Tiene estos problemas, que la nueva arquitectura corrige:

| Problema | Dónde | Solución |
|---|---|---|
| Interfaz y SQL en el mismo proceso, MySQL accedido directo | `Clases/Datos.java` | Toda la persistencia pasa a la API |
| SQL armado concatenando texto (inyección SQL) | `Datos.validarUsuario`, etc. | Consultas parametrizadas / ORM |
| Usuario `root` sin contraseña quemado en el código | constructor de `Datos` | Configuración por variables de entorno |
| Claves en texto plano | tabla `usuarios` | Hash (BCrypt) |
| Sin llaves foráneas ni control de stock | `inventory_bd.sql` | Migración del esquema |

Lo que se reutiliza: las entidades (`Cliente`, `Producto`, `Usuario`), las reglas de facturación, el diseño de
pantallas Swing (para el cliente de escritorio) y la generación de reportes PDF.

## Decisiones (ADR)

| # | Decisión | Estado |
|---|---|---|
| [0001](adr/0001-api-spring-boot-java25.md) | API central en Spring Boot 4.2 + Java 25 | Aceptada |
| [0002](adr/0002-clientes-kotlin-compose-multiplatform.md) | Clientes en Kotlin + Compose Multiplatform | Aceptada |
| [0003](adr/0003-keycloak-identidad.md) | Keycloak como proveedor de identidad | Aceptada |
| [0004](adr/0004-enfoque-por-app-y-roles.md) | Un enfoque por app y seguridad por rol + app | Aceptada |
| [0005](adr/0005-monolito-modular-modulos-activables.md) | Monolito modular con módulos activables | Aceptada |
| [0006](adr/0006-planes-comerciales.md) | Planes comerciales que habilitan módulos | Aceptada |
| [0007](adr/0007-plantilla-sin-datos-importacion-csv.md) | Plantilla sin datos con importación CSV | Aceptada |
| — | Licencia, base de datos, IVA, anulación de facturas, modo sin conexión, despliegue AWS… | Pendientes (issues `tipo:decision`) |
