# Lógica de negocio del sistema legado (InventoryApp)

> ⚠️ **Documento congelado (2026-11-28).** Es el análisis histórico del sistema legado. Las reglas vigentes, con su estado
> (vigente, ajustada o reemplazada), están en [`REGLAS-NEGOCIO.md`](REGLAS-NEGOCIO.md), que es el documento normativo.

Extraída del código fuente de `InventoryApp` (Java 8 + Swing + MySQL). Sirve de base para diseñar la API y los
tres clientes.

> En el legado, **toda la lógica vive en los formularios Swing** (validaciones, cálculos, permisos). `Datos.java`
> solo ejecuta SQL. En la nueva arquitectura, estas reglas pasan a la **capa de servicios de la API** para que
> web, escritorio y móvil se comporten igual.

## 1. Módulos y funcionalidades

| Módulo | Pantalla legado | Funcionalidades |
|---|---|---|
| Autenticación | `FrmLogin`, `FrmCambioClave` | Iniciar sesión, cambiar clave, cambiar de usuario, salir |
| Usuarios | `FrmUsuarios` | CRUD, navegación (primero/anterior/siguiente/último), búsqueda por ID |
| Clientes | `FrmClientes`, `FrmBusquedaCliente` | CRUD, navegación, búsqueda por ID, nombres o apellidos |
| Productos | `FrmProductos`, `FrmBusquedaProducto` | CRUD, navegación, búsqueda por ID o descripción |
| Facturación | `FrmFactura` | Crear factura con detalle, agregar o quitar líneas, totales |
| Reportes | `FrmReporteFacturas`, `Reporte` | Reporte PDF de facturas con 4 filtros y totales |
| Menú | `FrmPrincipal` | Menú según el perfil del usuario |

## 2. Entidades y catálogos

| Entidad | Campos | Notas |
|---|---|---|
| Usuario | idUsuario (≤10), nombres, apellidos, clave (≤10), perfil | |
| Cliente | idCliente (≤10), tipoId, nombres, apellidos, dirección, teléfono, ciudad, fechaNacimiento, fechaIngreso | |
| Producto | idProducto (≤12), descripción, precio (entero, COP), iva, notas | Las notas se usan como código de referencia (ej. `IN103-003`) |
| Factura | idFactura (consecutivo), idCliente, fecha | |
| DetalleFactura | idFactura, idLinea (0..n), idProducto, descripción, precio, cantidad | Copia la descripción y el precio del momento de la venta |

**Catálogos quemados en la interfaz.** No existen como tablas y se guardan por índice:

| Catálogo | Valores |
|---|---|
| Perfil | 1 = Administrador, 2 = Empleado |
| IVA | 0%, 10%, 16% |
| Tipo de identificación | 1 Cédula de ciudadanía, 2 NIT, 3 Tarjeta de identidad, 4 Registro civil, 5 Cédula de extranjería, 6 Pasaporte |
| Ciudad | 72 ciudades de Colombia (1 = Cali, 2 = Aguachica, … 9 = Bogotá …). El índice depende del orden en el combo |

## 3. Reglas de negocio

### 3.1 Autenticación y permisos
- **RN-01:** El login valida que exista un usuario con ese `idUsuario` y esa `clave`. Si falla, muestra "Usuario o clave incorrecto".
- **RN-02:** Después del login se obtiene el perfil del usuario.
- **RN-03 (permisos):**

  | Opción | Administrador (1) | Empleado (2) |
  |---|---|---|
  | Usuarios | ✅ | ❌ |
  | Clientes | ✅ | ❌ |
  | Productos | ✅ | ✅ |
  | Nueva factura | ✅ | ✅ |
  | Reporte de facturas | ✅ | ✅ |
  | Cambio de clave / de usuario | ✅ | ✅ |

  El empleado no gestiona clientes, pero sí factura a clientes existentes y puede buscarlos desde la factura.
- **RN-04 (cambio de clave):** Exige la clave actual, la nueva y la confirmación, las tres obligatorias. La actual debe coincidir con la de la sesión, y la nueva debe ser igual a la confirmación.

### 3.2 Usuarios
- **RN-05:** Son obligatorios el ID, el perfil, los nombres, los apellidos, la clave y la confirmación. La clave debe ser igual a la confirmación.
- **RN-06:** Al crear, el ID no puede existir ("Usuario ya existente"). Al modificar, el ID debe existir. El ID no se puede editar.
- **RN-07:** Borrar pide confirmación.

### 3.3 Clientes
- **RN-08:** Son obligatorios el ID, el tipo de identificación, los nombres y los apellidos. La dirección, el teléfono, la ciudad y las fechas son opcionales.
- **RN-09:** La fecha de nacimiento debe ser anterior a hoy.
- **RN-10:** Al crear, el ID no puede existir. Al modificar, debe existir. Borrar pide confirmación.
- **RN-11 (búsqueda):** Busca por ID, nombres o apellidos con coincidencia por prefijo (`LIKE 'texto%'`). Si el criterio está vacío, lista todos.

### 3.4 Productos
- **RN-12:** Son obligatorios el ID, la descripción y el precio. El precio debe ser un entero mayor que 0. Las notas son opcionales.
- **RN-13:** Cada producto tiene una tasa de IVA (0%, 10% o 16%).
- **RN-14:** Al crear, el ID no puede existir. Al modificar, debe existir. Borrar pide confirmación.
- **RN-15 (búsqueda):** Busca por ID o descripción con coincidencia por prefijo.

### 3.5 Facturación (núcleo del negocio)
- **RN-16:** La factura se crea con la fecha del día. El número es `max(idFactura) + 1`.
- **RN-17 (agregar línea):** Exige un producto seleccionado y una cantidad entera mayor que 0. La línea guarda el ID, la descripción, el precio actual, la cantidad y el valor (`cantidad × precio`).
- **RN-18 (quitar línea):** Quita la línea del producto seleccionado. También existe "eliminar todo", que pide confirmación.
- **RN-19 (totales):** Total de cantidad = Σ cantidades. Total de valor = Σ (cantidad × precio). **El IVA no se aplica al total.**
- **RN-20 (grabar):** Exige un cliente seleccionado y al menos una línea, y pide confirmación. Inserta el encabezado y una fila de detalle por línea, con `idLinea` desde 0.
- **RN-21:** El precio y la descripción se copian al detalle. Así, si el producto cambia después, la factura conserva los valores históricos.

### 3.6 Reportes
- **RN-22:** El reporte de facturas en PDF tiene 4 filtros: todas, por cliente, por rango de números de factura y por rango de fechas. Cada filtro valida que sus campos estén completos.
- **RN-23:** Para cada factura muestra un encabezado (número, cliente, nombre y fecha), el detalle (línea, producto, descripción, precio, cantidad y valor) y un **total de factura** (cantidad y valor). Al final muestra un **total general**.

## 4. Defectos y vacíos encontrados (a corregir en la nueva versión)

| # | Hallazgo | Impacto | Corrección propuesta |
|---|---|---|---|
| D-01 | Todo el SQL se arma concatenando texto, incluido el login | **Inyección SQL**: se puede entrar sin clave | Consultas parametrizadas / ORM |
| D-02 | Claves en texto plano, máximo 10 caracteres | Seguridad | Hash BCrypt, columna más larga |
| D-03 | Conexión `root` sin clave, quemada en el código | Seguridad / despliegue | Variables de entorno, usuario de BD dedicado |
| D-04 | **IVA desfasado**: se guarda el índice del combo (1 = 0%, 2 = 10%, 3 = 16%), pero se lee como 0 = 0%, 1 = 10%, 2 = 16% | Los productos muestran un IVA distinto al elegido | Catálogo de IVA en BD con su porcentaje |
| D-05 | El IVA existe pero nunca se usa en la factura | Los totales no reflejan impuestos | Calcular subtotal, IVA y total por línea y por factura |
| D-06 | **No hay control de existencias** (no hay stock) | No es realmente un inventario | Columna `stock`, descontarlo al facturar, validar disponibilidad y registrar entradas |
| D-07 | El número de factura se calcula con `max + 1`, fuera de transacción | Dos ventas simultáneas pueden chocar | `AUTO_INCREMENT` y transacción |
| D-08 | El encabezado y el detalle se graban sin transacción, y los errores se ignoran | Pueden quedar facturas sin detalle | Transacción única: factura + detalle + stock |
| D-09 | No hay llaves foráneas | Se puede borrar un cliente o producto con facturas | Llaves foráneas y borrado lógico (`activo`) |
| D-10 | Los catálogos (tipo de ID, ciudad, perfil, IVA) dependen del orden de los combos | Frágil, no se puede compartir entre clientes | Tablas de catálogo y endpoints `GET` |
| D-11 | Los permisos solo se aplican deshabilitando menús | Se pueden saltar fácilmente | Autorización por rol en la API (JWT) |
| D-12 | El reporte agrupa por factura sin `ORDER BY` | El agrupamiento puede salir mal | `ORDER BY idFactura, idLinea` |
| D-13 | En el reporte, el valor no incluye IVA | Inconsistente con D-05 | Usar los mismos cálculos del servicio de facturas |
| D-14 | "Cancelar" en cambio de clave cierra toda la aplicación (`System.exit`) | Mala experiencia | Solo cerrar el diálogo |
| D-15 | Al buscar desde la factura aparece un mensaje de depuración con el ID elegido | Ruido | Quitarlo |

## 5. Nuevo proceso: control de inventario

El legado **no maneja cantidades**: no tiene columna de stock, entradas de mercancía ni movimientos, y al facturar no
descuenta nada (ver D-06). Este proceso es la funcionalidad nueva que convierte el sistema en un inventario real.
Cierra el ciclo **entra mercancía → se vende → baja el stock → se consulta**.

```mermaid
graph LR
    E[Entrada de mercancía] -->|+ stock| P[(Stock del producto)]
    A[Ajuste<br/>pérdida, daño, conteo] -->|± stock| P
    F[Factura de venta] -->|− stock| P
    P --> K[Kardex<br/>historial de movimientos]
    P --> AL[Alertas de<br/>stock mínimo]
```

### 5.1 Reglas

- **RN-24 (stock):** Cada producto tiene `stock` (entero ≥ 0) y `stockMinimo` (entero ≥ 0). Un producto nuevo empieza
  con stock 0. El stock **no se edita directamente** en el formulario del producto: solo cambia por movimientos.
- **RN-25 (entrada de mercancía):** Registra la llegada de mercancía. Tiene un encabezado (fecha, usuario, proveedor
  y número de documento de soporte opcionales, observación) y una o más líneas (producto y cantidad entera > 0).
  Suma la cantidad al stock de cada producto. La pueden hacer el Administrador y el Empleado.
- **RN-26 (ajuste de inventario):** Corrige el stock por diferencias físicas. Tiene producto, cantidad (positiva o
  negativa) y motivo obligatorio: `PERDIDA`, `DANO`, `CONTEO` u `OTRO`, más una observación. **Solo el Administrador**
  puede hacerlo.
- **RN-27 (el stock nunca es negativo):** Ningún ajuste o venta puede dejar el stock por debajo de 0.
- **RN-28 (la venta descuenta stock):** Al grabar una factura (RN-20) se valida que haya stock suficiente para cada
  producto, sumando las líneas repetidas del mismo producto. Si falta stock de alguno, **se rechaza toda la factura**
  y se indica qué productos y cuánto hay disponible. Si todo está bien, se descuenta en la **misma transacción** que
  graba la factura (corrige D-07 y D-08).
- **RN-29 (stock visible al vender):** Al agregar una línea a la factura se muestra el stock disponible del producto.
- **RN-30 (movimientos):** Cada entrada, ajuste o venta genera un movimiento por producto con: tipo (`ENTRADA`,
  `AJUSTE`, `SALIDA`), cantidad con signo, stock resultante, fecha, usuario y referencia (número de entrada o de
  factura, o motivo del ajuste).
- **RN-31 (los movimientos no se modifican):** Los movimientos no se editan ni se borran. Un error se corrige con un
  nuevo ajuste, así se conserva la trazabilidad.
- **RN-32 (alerta de stock mínimo):** Los productos con `stock ≤ stockMinimo` aparecen en un listado de alertas,
  ordenado por el faltante.
- **RN-33 (kardex):** Para cada producto se puede consultar el historial de movimientos, con filtro por rango de
  fechas, mostrando la cantidad y el saldo después de cada movimiento.
- **RN-34 (no se borra lo que tiene historia):** Un producto con movimientos o facturas no se borra físicamente.
  Se **inactiva**: deja de aparecer para vender y para registrar entradas, pero conserva su historial
  (corrige D-09). Lo mismo aplica a los clientes con facturas.
- **RN-35 (inventario inicial):** Para cargar las existencias iniciales se usa una entrada de mercancía o un ajuste con
  motivo `CONTEO`.

### 5.2 Permisos actualizados

| Opción | Administrador | Empleado |
|---|---|---|
| Registrar entrada de mercancía | ✅ | ✅ |
| Registrar ajuste de inventario | ✅ | ❌ |
| Consultar stock, kardex y alertas | ✅ | ✅ |
| Definir stock mínimo (en el producto) | ✅ | ✅ |

### 5.3 Modelo de datos nuevo

```mermaid
erDiagram
    PRODUCTOS { varchar idProducto PK  int stock  int stockMinimo  bool activo }
    ENTRADA { int idEntrada PK  date fecha  varchar idUsuario FK  varchar proveedor  varchar documento  text observacion }
    MOVIMIENTO { int idMovimiento PK  varchar idProducto FK  varchar tipo  int cantidad  int stockResultante  datetime fecha  varchar idUsuario FK  int idEntrada FK  int idFactura FK  varchar motivo  text observacion }

    ENTRADA ||--|{ MOVIMIENTO : genera
    PRODUCTOS ||--o{ MOVIMIENTO : registra
```

Las ventas generan movimientos `SALIDA` con `idFactura`. Los ajustes generan movimientos `AJUSTE` con `motivo`.

### 5.4 Uso por entorno (propuesto)

| Entorno | Enfoque |
|---|---|
| Escritorio (.exe) | Punto de venta: facturación con validación de stock, clientes, productos, reportes PDF |
| Web | Administración: usuarios, catálogos, ajustes, kardex, reportes |
| Móvil (.apk) | Bodega: consultar stock, registrar entradas, ver alertas de stock mínimo |

Los tres consumen la misma API. Las reglas viven en el servidor, no en los clientes.

## 6. Nuevo proceso: instalación como plantilla e importación CSV

El legado traía los datos de una tienda puestos directamente en el script SQL, incluidos datos personales de clientes y
claves de usuarios. El nuevo sistema es una **plantilla multiempresa por despliegue**: cada comercio instala su
propia copia vacía y carga sus datos.

- **RN-36 (instalación limpia):** El script de base de datos crea solo la estructura y los catálogos fijos (tipos de
  identificación, ciudades, tasas de IVA, perfiles). No incluye datos de ninguna empresa.
- **RN-37 (administrador inicial):** La primera vez que se inicia el sistema se crea un usuario Administrador con clave
  temporal, tomada de una variable de entorno. **Debe cambiarla en el primer ingreso** y no puede usar el sistema hasta hacerlo.
- **RN-38 (importación CSV):** El Administrador puede importar desde CSV: **productos**, **clientes** e
  **inventario inicial** (código de producto y cantidad, que genera ajustes con motivo `CONTEO`, ver RN-35).
- **RN-39 (plantillas):** Para cada tipo de importación se puede descargar una plantilla CSV con los encabezados exactos.
- **RN-40 (validación de la importación):** Antes de grabar, el archivo se valida completo: encabezados, campos
  obligatorios, tipos, duplicados dentro del archivo y contra la BD, y las mismas reglas del formulario (RN-08, RN-12).
  Se muestra un resumen con las filas válidas y las filas con error (número de fila y motivo).
- **RN-41 (todo o nada):** Si hay filas con error, no se importa nada; el usuario corrige el archivo y lo vuelve a subir.
  Si todo es válido, se graba en una sola transacción.
- **RN-42 (sin datos sensibles en el repo):** El repositorio no contiene datos personales ni claves. Para las
  demostraciones se usan CSV ficticios en `database/ejemplos/`.

## 7. Mapeo hacia la nueva API (borrador)

| Regla | Endpoint propuesto |
|---|---|
| RN-01/02 | `POST /api/auth/login` → JWT con rol |
| RN-04 | `PUT /api/auth/clave` |
| RN-05…07 | `/api/usuarios` (solo ADMIN) |
| RN-08…11 | `/api/clientes` (escritura: ADMIN, lectura: todos), `GET /api/clientes?q=&campo=` |
| RN-12…15 | `/api/productos`, `GET /api/productos?q=&campo=` |
| RN-16…21 + D-05/06/07/08 | `POST /api/facturas` (transacción: valida stock, calcula IVA y totales, descuenta stock) |
| RN-22/23 | `GET /api/reportes/facturas?tipo=&desde=&hasta=&cliente=` (JSON) y `/pdf` |
| D-10 | `GET /api/catalogos/{tipos-id,ciudades,iva,perfiles}` |
| RN-25 | `POST /api/inventario/entradas`, `GET /api/inventario/entradas` |
| RN-26 | `POST /api/inventario/ajustes` (solo ADMIN) |
| RN-32 | `GET /api/inventario/alertas` |
| RN-33 | `GET /api/productos/{id}/kardex?desde=&hasta=` |
| RN-37 | `PUT /api/auth/clave` (obligatorio si el token indica `debeCambiarClave`) |
| RN-38…41 | `POST /api/importaciones/{productos,clientes,inventario}?validarSolo=true\|false` (multipart CSV, solo ADMIN) |
| RN-39 | `GET /api/importaciones/{productos,clientes,inventario}/plantilla` |
