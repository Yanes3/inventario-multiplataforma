# Arquitectura

> Estado: **Fase 1 completa** (ADR 0001 a 0022 en [`adr/`](adr/)). Contrato de la API en [`api/openapi/`](../api/openapi/)
> y esquema en [`database/migrations/`](../database/migrations/). Las reglas de negocio vigentes están en [`REGLAS-NEGOCIO.md`](REGLAS-NEGOCIO.md).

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

## Modelo de datos (ADR-0022)

El esquema completo está en [`database/migrations/V1__initial_schema.sql`](../database/migrations/V1__initial_schema.sql).
El diagrama muestra las tablas principales; los nombres siguen [`GLOSSARY.md`](../GLOSSARY.md).

```mermaid
erDiagram
    branch ||--o{ branch_stock : "saldo por sede"
    product ||--o{ branch_stock : ""
    product }o--o{ tax : "product_tax"
    branch ||--o{ numbering_range : autoriza
    app_user }o--o{ branch : "user_branch (sedes asignadas)"
    customer }o--|| document_type : identifica
    invoice }o--|| customer : ""
    invoice }o--|| branch : emite
    invoice }o--|| numbering_range : numera
    invoice ||--|{ invoice_line : contiene
    invoice_line ||--o{ invoice_line_tax : "impuestos copiados"
    invoice ||--o{ voidance_request : "solicitudes"
    invoice }o--o| voidance_reason : "motivo de anulación"
    goods_receipt ||--|{ goods_receipt_line : contiene
    transfer ||--|{ transfer_line : contiene
    product ||--o{ stock_movement : "kardex (inmutable)"
    branch ||--o{ stock_movement : ""

    product { uuid id PK  varchar sku UK  varchar barcode UK  numeric unit_price  int default_minimum_stock  bool active  bigint version }
    branch_stock { uuid branch_id PK  uuid product_id PK  int quantity "CHECK >= 0"  int minimum_stock  numeric average_cost }
    stock_movement { uuid id PK  varchar type  int quantity "con signo"  int resulting_quantity  numeric unit_cost  varchar reference_kind  uuid reference_id }
    invoice { uuid id PK  varchar number UK  bigint sequence_number  varchar status  numeric subtotal  numeric tax_total  numeric total  varchar electronic_status }
    invoice_line { uuid id PK  int line_number  varchar sku  numeric unit_price  numeric unit_cost  numeric total }
    numbering_range { uuid id PK  varchar prefix  varchar resolution_number  bigint from_number  bigint to_number  bigint next_number }
    customer { uuid id PK  varchar document_number  varchar check_digit  bool walk_in  bool active }
    tax { uuid id PK  varchar kind  varchar method  numeric rate  date valid_from }
    goods_receipt { uuid id PK  varchar supplier_name  varchar supplier_document  uuid client_reference UK }
    app_user { uuid id PK  varchar keycloak_sub UK  uuid default_branch_id FK }
```

Tablas de soporte: `company_settings` (una fila), `module_state`, `license`, `voidance_reason`, `stock_adjustment`,
`idempotency_key` y `audit_log` (inmutable).

**Lo que protege la propia base de datos** (verificado en la CI con `database/tests/verify_constraints.sql`):
stock nunca negativo (RN-27), kardex y auditoría inmutables (RN-31), SKU y documento únicos (RN-51, RN-52), un solo
"Consumidor final" (RN-53), rangos de numeración válidos (RN-57), anulación con todos sus datos (RN-59), documento del
proveedor único (RN-65), signo del movimiento según su tipo y total = subtotal + impuestos.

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
| [0022](adr/0022-contrato-openapi-y-modelo-de-datos.md) | Contrato OpenAPI v1 y convenciones del modelo de datos | #26 |
