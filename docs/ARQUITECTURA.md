# Arquitectura

> Estado: **decisiones de la Fase 1 cerradas** (ADR 0001 a 0021 en [`adr/`](adr/)). Falta el contrato formal de la
> API (OpenAPI) y el modelo de datos detallado. Las reglas de negocio vigentes están en [`REGLAS-NEGOCIO.md`](REGLAS-NEGOCIO.md).

## Visión general

Es una arquitectura **cliente-servidor**. La API es un **monolito modular por capas** (Spring Modulith) y sus módulos se
activan según el plan del cliente, verificado con una licencia firmada. Los tres clientes (Kotlin Compose
Multiplatform) se autentican con **Keycloak** y consumen la misma API por HTTPS/JSON, con un contrato **OpenAPI**. Las
integraciones externas, como la facturación electrónica, se aíslan con **puertos y adaptadores**. Para documentar la
arquitectura se usan el **modelo C4** y las vistas **4+1**.

```mermaid
graph TD
    subgraph Clientes [Kotlin Compose Multiplatform + módulo shared]
        WEB[Web · administración<br/>solo ADMIN]
        DESK[Escritorio · punto de venta<br/>.exe / .dmg / .deb]
        MOB[Móvil · bodega<br/>.apk · prioridad a la conexión]
    end

    KC[Keycloak<br/>identidad OIDC<br/>AD / Entra ID / Google opcional]

    subgraph Servidor
        API[API REST Spring Boot 4.2<br/>núcleo + módulos activables<br/>licencia Ed25519]
        DB[(PostgreSQL 18<br/>bases inventario y keycloak)]
        FE[Puerto EmisorDocumentoElectronico<br/>adaptador 'sin emisión']
    end

    WEB & DESK & MOB -- login OIDC + PKCE --> KC
    WEB & DESK & MOB -- HTTPS / JSON + token · OpenAPI --> API
    API -- valida token: rol + app --> KC
    API -- Admin API · service account --> KC
    API -- SQL / Flyway --> DB
    KC --> DB
    API -.-> FE
```

## Capas de la API

```mermaid
graph LR
    C[Controller<br/>REST, validación de entrada] --> S[Service<br/>reglas de negocio RN-xx]
    S --> R[Repository<br/>Spring Data JPA]
    R --> DB[(PostgreSQL 18)]
    S -.usa.-> D[Dominio<br/>Producto, Cliente, Factura, Movimiento, Sede, Impuesto]
    S -.puerto.-> P[Adaptadores<br/>Keycloak, emisor electrónico, PDF]
```

## Flujo principal: crear una factura

```mermaid
sequenceDiagram
    actor V as Empleado (punto de venta)
    participant CL as Escritorio
    participant KC as Keycloak
    participant API as API REST
    participant DB as PostgreSQL

    V->>CL: Inicia sesión
    CL->>KC: Authorization Code + PKCE
    KC-->>CL: Token (rol, azp = inventario-escritorio)
    V->>CL: Elige la sede activa y arma la factura
    CL->>API: POST /api/facturas (token, sede activa)
    API->>API: Valida rol + app, sede asignada, licencia y módulo
    API->>DB: Transacción: consecutivo de la sede (FOR UPDATE), impuestos por línea, factura + detalle, descuenta stock y movimientos
    API-->>CL: 201 Factura creada (comprobante interno)
    CL->>API: GET /api/facturas/{id}/pdf?formato=tirilla
```

## Vista física: despliegue (ADR-0021)

```mermaid
graph LR
    U[Usuarios] -- HTTPS --> CF[CloudFront + S3<br/>web Wasm]
    U -- HTTPS --> CADDY
    subgraph EC2 [EC2 t4g.medium · docker-compose]
        CADDY[Caddy<br/>Let's Encrypt] --> API[API]
        CADDY --> KC[Keycloak]
        API --> PG[(PostgreSQL 18)]
        KC --> PG
    end
    PG -- pg_dump diario --> S3[(S3 respaldos)]
    EC2 -.métricas y alertas.-> CW[CloudWatch + Budgets]
```

La **arquitectura objetivo de producción** (RDS Multi-AZ, ECS Fargate, ALB y Secrets Manager) queda documentada,
pero no se despliega por costo (≈ $94/mes frente a ≈ $31/mes). Ver ADR-0021 y [`TRABAJO-FUTURO.md`](TRABAJO-FUTURO.md).

## Modelo de datos (conceptual)

El detalle se define en la Fase 1 junto con OpenAPI. Las entidades principales y sus decisiones son estas:

```mermaid
erDiagram
    SEDE ||--o{ STOCK_SEDE : tiene
    SEDE ||--o{ RANGO_NUMERACION : autoriza
    PRODUCTO ||--o{ STOCK_SEDE : se_guarda_en
    PRODUCTO }o--o{ IMPUESTO : grava
    CLIENTE ||--o{ FACTURA : compra
    SEDE ||--o{ FACTURA : emite
    FACTURA ||--|{ DETALLE_FACTURA : contiene
    PRODUCTO ||--o{ MOVIMIENTO : registra
    SEDE ||--o{ MOVIMIENTO : ocurre_en
    USUARIO }o--o{ SEDE : asignado_a

    PRODUCTO { uuid id PK  varchar sku UK  varchar codigo_barras UK  int precio_sin_iva  bool activo }
    CLIENTE { uuid id PK  varchar tipo_doc  varchar numero  char dv }
    FACTURA { uuid id PK  varchar numero UK  varchar estado  uuid sede_id FK }
    MOVIMIENTO { uuid id PK  varchar tipo  int cantidad  int costo_unitario  uuid sede_id FK }
    USUARIO { uuid id PK  varchar keycloak_sub UK  uuid sede_predeterminada FK }
```

- IDs **UUIDv7** (ADR-0013) · precios **sin IVA** (ADR-0009) · stock **por sede** (ADR-0015).
- El kardex solo admite inserciones; las correcciones se hacen con ajustes o anulaciones (ADR-0016).

## Sistema legado

El punto de partida es `InventoryApp`, una aplicación Java 8 Swing hecha en NetBeans. El script original de la base de
datos está en [`legacy/inventory_bd_original.sql`](legacy/inventory_bd_original.sql). La nueva arquitectura corrige estos
problemas:

| Problema | Dónde | Solución |
|---|---|---|
| Interfaz y SQL en el mismo proceso, MySQL accedido directamente | `Clases/Datos.java` | Toda la persistencia pasa por la API (ADR-0001) |
| SQL armado concatenando texto (inyección SQL) | `Datos.validarUsuario`, etc. | Spring Data JPA, consultas parametrizadas |
| Usuario `root` sin contraseña, escrito en el código | constructor de `Datos` | Variables de entorno, usuario de BD dedicado |
| Claves en texto plano | tabla `usuarios` | Las claves las gestiona Keycloak (ADR-0003) |
| Sin llaves foráneas ni control de stock | `inventory_bd.sql` | Esquema nuevo con Flyway (ADR-0012) |
| IVA desfasado y no aplicado | productos y facturas | Modelo de impuestos configurable (ADR-0009) |

Del legado se reutilizan las entidades, las reglas de facturación (ver `REGLAS-NEGOCIO.md`) y la idea de los
reportes PDF.

## Decisiones (ADR)

| # | Decisión | Issue |
|---|---|---|
| [0001](adr/0001-api-spring-boot-java25.md) | API central en Spring Boot 4.2 + Java 25 | #2 |
| [0002](adr/0002-clientes-kotlin-compose-multiplatform.md) | Clientes en Kotlin + Compose Multiplatform | #3 |
| [0003](adr/0003-keycloak-identidad.md) | Keycloak como proveedor de identidad | #4 |
| [0004](adr/0004-enfoque-por-app-y-roles.md) | Un enfoque por app y seguridad por rol + app | #5 |
| [0005](adr/0005-monolito-modular-modulos-activables.md) | Monolito modular con módulos activables | #6 |
| [0006](adr/0006-planes-comerciales.md) | Planes comerciales que habilitan módulos | #7 |
| [0007](adr/0007-plantilla-sin-datos-importacion-csv.md) | Plantilla sin datos con importación CSV | #8 |
| [0008](adr/0008-licencia-firmada.md) | Licencia firmada sin conexión | #9 |
| [0009](adr/0009-modelo-de-impuestos-configurable.md) | Modelo de impuestos configurable | #10 |
| [0010](adr/0010-facturacion-electronica-puerto.md) | Facturación electrónica fuera de alcance, con puerto preparado | #10 |
| [0011](adr/0011-monorepo-openapi.md) | Monorepo con dos builds y OpenAPI como contrato | #11 |
| [0012](adr/0012-postgresql-18.md) | PostgreSQL 18, una instancia y dos bases | #12 |
| [0013](adr/0013-identificadores-uuidv7.md) | ID interno UUIDv7 y códigos visibles editables | #13 |
| [0014](adr/0014-administracion-de-usuarios.md) | Pantalla propia de usuarios sobre la Admin API de Keycloak | #14 |
| [0015](adr/0015-reglas-de-multisede.md) | Reglas de multisede y numeración por sede | #15 |
| [0016](adr/0016-anulacion-de-facturas.md) | Anulación total con devolución de stock | #16 |
| [0017](adr/0017-movil-con-prioridad-a-la-conexion.md) | Móvil con prioridad a la conexión y cola solo para entradas | #17 |
| [0018](adr/0018-reportes-pdf-en-la-api.md) | La API genera los PDF con plantillas HTML | #18 |
| [0019](adr/0019-pruebas-seguridad-y-flujo-de-trabajo.md) | Pruebas, seguridad y flujo de trabajo en GitHub | #19 |
| [0020](adr/0020-observabilidad-y-soporte.md) | Observabilidad y soporte | #23 |
| [0021](adr/0021-despliegue-ec2-por-fases.md) | Despliegue en EC2 con docker-compose, por fases | #20 |
