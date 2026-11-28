# ADR-0018: La API genera los PDF con plantillas HTML

- **Estado:** Aceptada (2026-11-28)
- **Issue:** [#18](https://github.com/stockia-co/inventario-multiplataforma/issues/18)

## Decisión
- La API genera los PDF en `GET /api/reportes/...pdf` usando **`spring-boot-starter-thymeleaf`** (oficial) y **OpenHTMLtoPDF** (LGPL, la única dependencia externa).
- Formatos **carta** y **tirilla de 80 mm**, con logo y datos de la empresa configurables.
- Reportes: comprobante de venta, inventario por sede, kardex, ventas por período y anulaciones.
- Al crear el proyecto hay que verificar la compatibilidad con Spring Boot 4.2.0 (publicada el 19/11/2026). Plan B: 4.1.x.

## Alternativas consideradas
- **JasperReports 7:** es muy bueno para reportes complejos, pero exige aprender Jaspersoft Studio y el formato `.jrxml`. *Nota:* se pensó que tenía conflictos con Spring Framework 7, pero su núcleo no depende de Spring, así que **no se descarta por eso**.
- **Solo Apache PDFBox:** obliga a dibujar todo por coordenadas.
- **Que cada cliente imprima el HTML:** Compose Desktop no tiene visor HTML y el resultado no es uniforme entre clientes.

## Consecuencias
- El formato es único para todos los clientes y el equipo ya conoce HTML y CSS.
- **Trabajo futuro:** JasperReports para reportes complejos e impresión ESC/POS.
- Regla de negocio: RN-68.
