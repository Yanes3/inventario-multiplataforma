# Arquitectura

> Estado: **propuesta inicial**. Las decisiones marcadas con *(por decidir)* se cierran en los issues de la
> fase 1 del repositorio y se registran como ADR en la sección [Decisiones](#decisiones-adr).

## Visión general

Es una arquitectura **cliente-servidor por capas**: una única **API REST** concentra la lógica de negocio y el acceso a
datos, y los tres clientes (web, escritorio y móvil) solo la consumen por HTTP/JSON. Para documentarla se usa
el **modelo C4** (contexto, contenedores y componentes).

```mermaid
graph TD
    subgraph Clientes
        WEB[Sitio web<br/>navegador]
        DESK[Escritorio Java<br/>.exe]
        MOB[App móvil Kotlin<br/>.apk]
    end

    subgraph Servidor
        API[API REST<br/>controladores → servicios → repositorios]
        DB[(MySQL<br/>inventory_bd)]
    end

    WEB -- HTTPS / JSON + JWT --> API
    DESK -- HTTPS / JSON + JWT --> API
    MOB -- HTTPS / JSON + JWT --> API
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
| 001 | Una API REST central compartida por los tres clientes | Propuesta |
| 002 | Tecnología de la API *(por decidir: Spring Boot propuesto)* | Pendiente |
| 003 | Tecnología de la web *(por decidir: React + Vite propuesto)* | Pendiente |
| 004 | Autenticación con JWT | Propuesta |
| 005 | Despliegue en AWS + alternativa local con Docker | Propuesta |
