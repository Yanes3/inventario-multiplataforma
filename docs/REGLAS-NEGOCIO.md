# Reglas de negocio (documento normativo)

> **Este documento es la única fuente de verdad sobre lo que el sistema debe hacer.** Las pruebas citan el ID de la
> regla que verifican (`@Tag("RN-27")`) y la CI falla si una regla vigente del núcleo no tiene prueba (ADR-0019).
> Lo protege `CODEOWNERS`: cualquiera puede proponer cambios por PR, pero solo el responsable los aprueba.
>
> El análisis original del sistema legado está en [`LOGICA-NEGOCIO-LEGADO.md`](LOGICA-NEGOCIO-LEGADO.md), que queda
> **congelado** como registro histórico.

**Estados:** **Vigente** = se aplica tal cual · **Ajustada** = sigue vigente con los cambios indicados ·
**Reemplazada** = ya no se aplica; manda la regla indicada.

## 1. Reglas que vienen del legado (RN-01 a RN-42)

El texto completo está en `LOGICA-NEGOCIO-LEGADO.md`. Esta tabla indica su estado actual.

| Regla | Tema | Estado | Qué cambia / origen |
|---|---|---|---|
| RN-01, RN-02 | Login y perfil | Reemplazada | Login OIDC en Keycloak; el rol viaja en el token (ADR-0003) |
| RN-03 | Permisos por perfil | Reemplazada | Rol + app en la API (ADR-0004) |
| RN-04 | Cambio de clave | Reemplazada | Lo gestiona Keycloak (ADR-0003) |
| RN-05 a RN-07 | Usuarios | Reemplazada | RN-54 (ADR-0014) |
| RN-08 | Datos obligatorios del cliente | Ajustada | La identificación es tipo + número (RN-52) |
| RN-09 | Fecha de nacimiento < hoy | Vigente | — |
| RN-10 | Crear, modificar y borrar clientes | Ajustada | Identificación según RN-52; con facturas se inactiva (RN-34) |
| RN-11 | Búsqueda de clientes por prefijo | Vigente | — |
| RN-12 | Datos obligatorios del producto | Ajustada | Código = SKU (RN-51); precio entero > 0 **sin IVA** (RN-48) |
| RN-13 | Tasa de IVA 0/10/16 % | Reemplazada | RN-45 y RN-46 (ADR-0009) |
| RN-14 | Crear, modificar y borrar productos | Ajustada | SKU editable (RN-51); con historia se inactiva (RN-34) |
| RN-15 | Búsqueda de productos por prefijo | Ajustada | También por código de barras (RN-51) |
| RN-16 | Número de factura `max + 1` | Reemplazada | RN-57 (ADR-0015) |
| RN-17 | Agregar línea | Vigente | Además muestra el stock (RN-29) |
| RN-18 | Quitar línea | Vigente | — |
| RN-19 | Totales sin IVA | Reemplazada | RN-49 (ADR-0009) |
| RN-20 | Grabar factura | Ajustada | Cliente o "Consumidor final" (RN-53); en la sede activa (RN-55); transacción con stock (RN-28) |
| RN-21 | Copiar precio y descripción al detalle | Ajustada | También se copian los impuestos aplicados y el costo unitario (RN-61) |
| RN-22 | Filtros del reporte de facturas | Ajustada | Se agrega filtro por sede; PDF generado por la API (RN-68) |
| RN-23 | Contenido del reporte | Ajustada | Incluye impuestos; excluye anuladas de las ventas netas (RN-62) |
| RN-24 | Stock y stock mínimo | Ajustada | Por sede (RN-58) |
| RN-25 | Entrada de mercancía | Ajustada | Documento del proveedor obligatorio y único (RN-65); costo unitario (RN-70); en la sede activa |
| RN-26 | Ajuste de inventario (solo ADMIN) | Vigente | Por sede; solo desde la web y en línea (RN-63) |
| RN-27 | El stock nunca es negativo | Vigente | Por sede |
| RN-28 | La venta descuenta stock | Vigente | De la sede activa |
| RN-29 | Stock visible al vender | Vigente | — |
| RN-30 | Movimientos | Ajustada | Se agrega el tipo `ANULACION` (RN-61) y la sede |
| RN-31 | Los movimientos no se modifican | Vigente | — |
| RN-32 | Alerta de stock mínimo | Ajustada | Por sede (RN-58) |
| RN-33 | Kardex | Ajustada | Por sede, valorado a costo promedio ponderado (RN-70) |
| RN-34 | No se borra lo que tiene historia | Vigente | — |
| RN-35 | Inventario inicial | Vigente | — |
| RN-36 | Instalación limpia | Vigente | — |
| RN-37 | Administrador inicial | Ajustada | Se crea en Keycloak con cambio de clave obligatorio |
| RN-38 a RN-41 | Importación CSV | Ajustada | Productos por SKU (RN-51), clientes por tipo + número (RN-52) |
| RN-42 | Sin datos sensibles en el repo | Vigente | — |

## 2. Reglas nuevas (RN-43 en adelante)

### 2.1 Licencia y planes (ADR-0008, #9)
- **RN-43 (sin licencia = Básico):** sin una licencia válida cargada, solo están disponibles los módulos del plan Básico.
- **RN-44 (verificación de la licencia):** la API acepta la licencia solo si la firma es válida con la clave pública.
  Al vencer hay 15 días de gracia con aviso visible. Después se vuelve al Básico: los módulos del plan superior quedan
  bloqueados y **no se borra ningún dato**.

### 2.2 Impuestos (ADR-0009, #10)
- **RN-45 (catálogo de impuestos):** cada impuesto tiene tipo (IVA, INC, saludable u otro), forma de cálculo
  (porcentaje o valor fijo por unidad o volumen), tarifa y vigencia. Uno que esté en uso no se borra: se desactiva.
- **RN-46 (impuestos del producto):** un producto puede tener cero o más impuestos.
- **RN-47 (responsable de IVA):** si la empresa no es responsable de IVA, no se aplica IVA en ninguna venta.
- **RN-48 (precio sin IVA):** el precio se guarda sin impuestos. La pantalla de producto muestra el precio sin impuestos
  y con impuestos, y permite escribir cualquiera de los dos.
- **RN-49 (cálculo de la factura):** por cada línea se calcula el subtotal, cada impuesto y el total, redondeando por
  línea según los decimales de la moneda configurada (COP: 0). La factura muestra el desglose por impuesto y el total general.

### 2.3 Comprobante de venta (ADR-0010, #10)
- **RN-50 (comprobante interno):** el documento de venta lleva la leyenda "Comprobante de venta – no es factura
  electrónica" mientras no haya un emisor electrónico configurado.

### 2.4 Identificadores (ADR-0013, #13)
- **RN-51 (códigos de producto):** el SKU es obligatorio, único por empresa y editable. El código de barras es opcional
  y, si se registra, único por empresa.
- **RN-52 (identificación del cliente):** la combinación de tipo y número de documento es única. Cada tipo de documento
  aplica la validación de su país; en Colombia, el NIT valida el dígito de verificación.
- **RN-53 (consumidor final):** existe un cliente predefinido "Consumidor final" para las ventas sin registro del
  comprador. No se puede borrar ni inactivar.

### 2.5 Usuarios (ADR-0014, #14)
- **RN-54 (administración de usuarios):** solo el ADMIN, desde la web, crea usuarios, les asigna rol y sedes, los
  activa o desactiva y fuerza el cambio de clave. Las claves solo las maneja Keycloak.

### 2.6 Multisede (ADR-0015, #15)
- **RN-55 (sede activa):** cada EMPLEADO tiene una o más sedes asignadas y una predeterminada. Al iniciar la jornada
  elige la sede activa, y toda operación queda registrada en ella. La API rechaza las operaciones en sedes no asignadas.
  El ADMIN opera en todas.
- **RN-56 (consulta entre sedes):** el empleado puede consultar el stock de otras sedes, sin modificarlo.
- **RN-57 (numeración por sede):** cada sede tiene prefijo, resolución, rango autorizado y vigencia. El consecutivo no
  tiene huecos. Se alerta cuando queda el 10 % del rango o faltan 30 días para el vencimiento. Si el rango se agota o la
  resolución vence, la sede no puede facturar.
- **RN-58 (catálogo único, stock por sede):** el catálogo y los precios son únicos para la empresa. El stock, el stock
  mínimo y las alertas son por sede.

### 2.7 Anulación de facturas (ADR-0016, #16)
- **RN-59 (anulación):** solo el ADMIN anula, y siempre la factura completa. Requiere un motivo de la lista y una
  observación. La factura pasa a ANULADA, conserva su número y nunca se borra.
- **RN-60 (solicitud de anulación):** el EMPLEADO puede solicitar la anulación desde el punto de venta. Queda pendiente
  hasta que el ADMIN la apruebe o la rechace.
- **RN-61 (devolución de stock):** al anular se genera un movimiento `ANULACION` por cada línea, en la misma sede y al
  costo unitario original.
- **RN-62 (reportes con anulaciones):** las ventas se reportan netas, sin las anuladas. Hay un reporte de anulaciones
  por sede, usuario y motivo.

### 2.8 Móvil y entradas (ADR-0017, #17)
- **RN-63 (prioridad a la conexión):** con conexión, la entrada se envía y se valida en el momento. Solo sin conexión se
  encola, con un aviso visible. Las entradas en cola caducan a las 24 horas.
- **RN-64 (idempotencia):** cada entrada lleva un identificador generado en el dispositivo. Si llega dos veces, se
  registra una sola.
- **RN-65 (documento del proveedor):** toda entrada lleva el número de remisión o factura del proveedor. No se acepta otra
  entrada con el mismo proveedor y el mismo documento.
- **RN-66 (alertas de carga):** se pide confirmación si llega el mismo producto, con la misma cantidad y en la misma sede
  en pocos minutos, o si la cantidad es atípica frente al histórico del producto.
- **RN-67 (el móvil no crea productos):** desde el móvil solo se eligen productos existentes del catálogo.

### 2.9 Reportes y soporte (ADR-0018 y ADR-0020)
- **RN-68 (reportes PDF):** los PDF los genera la API en formato carta o tirilla de 80 mm, con logo y datos de la empresa.
- **RN-69 (código de referencia del error):** ante un error inesperado, el usuario ve un código de referencia que
  permite ubicar el registro en los logs.

### 2.10 Valoración del inventario (ADR-0016, NIIF para pymes sección 13)
- **RN-70 (costo promedio ponderado):** cada línea de entrada registra su costo unitario. El inventario y el kardex se
  valoran a costo promedio ponderado por producto y sede.
