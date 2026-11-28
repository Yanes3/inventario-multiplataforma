# Glosario (español → inglés)

El negocio y las reglas (`docs/REGLAS-NEGOCIO.md`) se escriben en español. El contrato OpenAPI, el código y la base de datos
están en inglés (ADR-0022). Este glosario es la **única traducción válida**: si un término no aparece, se agrega aquí
antes de usarlo en el código.

| Español | Inglés (código / API) | Tabla | Definición |
|---|---|---|---|
| Empresa | `Company` | `company_settings` | La organización dueña de la instalación (una por instalación, ADR-0022) |
| Sede | `Branch` | `branch` | Punto físico de operación (tienda, bodega). Siempre existe la "Sede principal" |
| Sede activa | `activeBranch` | — | Sede en la que opera el usuario en la jornada; viaja en `X-Branch-Id` (RN-55) |
| Sede predeterminada | `defaultBranch` | `app_user.default_branch_id` | Sede que se preselecciona al iniciar |
| Usuario | `User` | `app_user` | Persona que usa el sistema; su identidad vive en Keycloak (`sub`) |
| Rol | `Role` | — (Keycloak) | `ADMIN` o `EMPLEADO` (en el contrato: `ADMIN`, `EMPLOYEE`) |
| App / cliente | `App` | — (Keycloak `azp`) | `web`, `desktop`, `mobile` |
| Módulo | `Module` | `module_state` | Funcionalidad activable (ADR-0005) |
| Plan | `Plan` | — (licencia) | `BASIC`, `PROFESSIONAL`, `ENTERPRISE` |
| Licencia | `License` | `license` | JWT firmado que fija el plan (ADR-0008) |
| Producto | `Product` | `product` | Artículo que se vende y se inventaría |
| Código (SKU) | `sku` | `product.sku` | Código visible, único y editable |
| Código de barras | `barcode` | `product.barcode` | EAN/UPC opcional |
| Precio sin impuestos | `unitPrice` | `product.unit_price` | Precio base; los impuestos se calculan aparte (RN-48) |
| Impuesto | `Tax` | `tax` | IVA, INC, saludable u otro (RN-45) |
| Tipo de impuesto | `TaxKind` | `tax.kind` | `VAT` (IVA), `CONSUMPTION` (INC), `HEALTH` (saludable), `OTHER` |
| Forma de cálculo | `TaxMethod` | `tax.method` | `PERCENTAGE` o `FIXED_PER_UNIT` |
| Responsable de IVA | `vatRegistered` | `company_settings.vat_registered` | Si es falso, no se aplica IVA (RN-47) |
| Cliente | `Customer` | `customer` | Comprador |
| Consumidor final | `walkInCustomer` | `customer.walk_in` | Cliente predefinido para ventas sin registro (RN-53) |
| Tipo de documento | `DocumentType` | `document_type` | CC, NIT, CE, pasaporte…; catálogo por país |
| Dígito de verificación | `checkDigit` | `customer.check_digit` | DV del NIT (estrategia de Colombia) |
| Factura / comprobante de venta | `Invoice` | `invoice` | Documento de venta (comprobante interno, RN-50) |
| Línea de factura | `InvoiceLine` | `invoice_line` | Producto, cantidad, precio e impuestos |
| Impuesto de la línea | `InvoiceLineTax` | `invoice_line_tax` | Impuesto aplicado y su valor (copia histórica) |
| Numeración / rango autorizado | `NumberingRange` | `numbering_range` | Prefijo, resolución, desde/hasta y vigencia (RN-57) |
| Consecutivo | `sequenceNumber` | `numbering_range.next_number` | Número siguiente, sin huecos |
| Anulación | `Voidance` | `invoice.voided_*` | Anulación total de una factura (RN-59) |
| Solicitud de anulación | `VoidanceRequest` | `voidance_request` | Petición del EMPLEADO al ADMIN (RN-60) |
| Motivo de anulación | `VoidanceReason` | `voidance_reason` | Catálogo configurable |
| Proveedor | `Supplier` | `goods_receipt.supplier_name` | Quien entrega la mercancía |
| Entrada de mercancía | `GoodsReceipt` | `goods_receipt` | Ingreso de mercancía a una sede (RN-25) |
| Documento del proveedor | `supplierDocument` | `goods_receipt.supplier_document` | Remisión o factura del proveedor (RN-65) |
| Ajuste de inventario | `StockAdjustment` | `stock_adjustment` | Corrección por diferencias físicas (RN-26) |
| Motivo de ajuste | `AdjustmentReason` | `stock_adjustment.reason` | `LOSS`, `DAMAGE`, `COUNT`, `OTHER` |
| Stock / existencias | `Stock` | `branch_stock` | Saldo por producto y sede (RN-58) |
| Stock mínimo | `minimumStock` | `branch_stock.minimum_stock` | Umbral de alerta (RN-32) |
| Movimiento | `StockMovement` | `stock_movement` | Registro inmutable de cada cambio de stock (RN-30) |
| Tipo de movimiento | `MovementType` | `stock_movement.type` | `RECEIPT`, `ADJUSTMENT`, `SALE`, `VOIDANCE`, `TRANSFER_OUT`, `TRANSFER_IN` |
| Kardex | `StockLedger` | (vista sobre `stock_movement`) | Historial de movimientos con saldo y costo (RN-33) |
| Costo promedio ponderado | `averageCost` | `branch_stock.average_cost` | Valoración del inventario (RN-70) |
| Alerta de stock | `StockAlert` | — | Producto con stock ≤ mínimo (RN-32) |
| Traslado | `Transfer` | `transfer` | Envío de mercancía entre sedes (módulo traslados) |
| Importación | `Import` | — | Carga masiva por CSV (RN-38 a RN-41) |
| Bitácora de auditoría | `AuditLog` | `audit_log` | Quién cambió qué y cuándo (ADR-0022) |
| Diagnóstico | `Diagnostics` | — | Estado del sistema para soporte (ADR-0020) |
| Cierre de caja | `DailySales` | — | Reporte de ventas del día por usuario y sede |
| Paquete de país | `CountryPack` | — | Catálogos iniciales de un país (documentos, impuestos, moneda) |
