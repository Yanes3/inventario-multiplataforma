# ADR-0010: Facturación electrónica fuera de alcance, pero con un puerto preparado

- **Estado:** Aceptada (2026-11-28)
- **Issue:** [#10](https://github.com/stockia-co/inventario-multiplataforma/issues/10)

## Contexto
En Colombia, una factura con validez legal tiene que ser **electrónica**: un XML en formato UBL 2.1, firmado digitalmente, validado por la DIAN y con su código CUFE. El POS también tiene su versión electrónica, el documento equivalente POS electrónico.

## Decisión
- El sistema emite un **comprobante de venta interno** con la leyenda "Comprobante de venta – no es factura electrónica".
- La API define el puerto **`EmisorDocumentoElectronico`** (`emitir(factura)`), con un adaptador **"sin emisión"** por defecto. Para conectar un proveedor tecnológico autorizado solo hay que escribir un adaptador nuevo, sin tocar el módulo de ventas. Otros países (SUNAT, SAT, SII) tendrían el suyo.
- **La numeración es compatible con la DIAN desde ahora:** prefijo, resolución y rango autorizado por sede (ADR-0015).

## Alternativas consideradas
| Opción | Esfuerzo | Por qué no |
|---|---|---|
| **Puerto preparado, sin emitir** ✅ | 2–3 días | — |
| Ambiente de pruebas de un proveedor tecnológico | 3–6 semanas | Requiere habilitación ante la DIAN, certificado de firma, notas crédito, manejo de contingencias y dependencia de un tercero en la demo |
| Integración directa con la DIAN (UBL + XAdES) | Meses | Es un proyecto aparte |

## Consecuencias
- La entrega no corre riesgo, y el diseño muestra el patrón **puertos y adaptadores** aislando un requisito legal que cambia según el país y el año.
- Va en las secciones de "Trabajo futuro" y "Lecciones aprendidas" del documento IEEE.
- Regla de negocio: RN-50.
