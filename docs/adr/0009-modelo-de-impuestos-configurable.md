# ADR-0009: Modelo de impuestos configurable

- **Estado:** Aceptada (2026-11-28)
- **Issue:** [#10](https://github.com/stockia-co/inventario-multiplataforma/issues/10)

## Contexto
El legado usa tasas de IVA de 0, 10 y 16%, que no existen en Colombia, y además nunca aplica el IVA a la factura (defectos D-04, D-05 y D-13). La plantilla tiene que servir a dos perfiles muy distintos: la tienda de barrio, que suele ser *no responsable de IVA*, y la empresa grande, que necesita el IVA discriminado y a veces INC o impuestos saludables. Las tarifas cambian por ley: el impuesto a ultraprocesados fue de 10% en 2023, 15% en 2024–2025 y 20% en 2026, y la tarifa del IBUA se fija cada año por resolución de la DIAN.

## Decisión
- Una **tabla de impuestos** que el ADMIN puede editar. Cada impuesto tiene **tipo** (IVA, INC, saludable u otro), **forma de cálculo** (porcentaje o valor fijo por unidad o volumen), tarifa y vigencia. Un impuesto en uso no se borra: se desactiva.
- **Carga inicial:** IVA Excluido, IVA Exento 0%, IVA 5%, IVA 19%, INC 8%, ultraprocesados 20% e IBUA (valor fijo por cada 100 ml).
- Un producto puede tener **varios impuestos**.
- Un ajuste de empresa **"Responsable de IVA" (sí/no)**. Si está en "no", no se aplica IVA.
- **El precio se guarda sin IVA.** La pantalla de producto **muestra siempre el valor sin impuestos y con impuestos**, y el usuario puede escribir cualquiera de los dos.
- **Redondeo** por línea según los decimales de la moneda configurada (para COP, 0). *Ajustado el 2026-11-28 por la #26: antes decía "a pesos".* La factura muestra subtotal, impuestos y total por línea, y el desglose por impuesto en el total general.

## Alternativas consideradas
- **Tarifas fijas en el código:** cada cambio de ley obligaría a sacar una versión nueva.
- **Precio con IVA incluido:** obliga a calcular el IVA hacia atrás y genera errores de redondeo.

## Consecuencias
- Corrige D-04, D-05 y D-13. La misma tabla sirve para otros países (IGV, IVA de México, VAT).
- **Fuera de alcance:** retenciones (retefuente, reteIVA y reteICA) y manejo de varias monedas (ver `docs/TRABAJO-FUTURO.md`).
- Reglas de negocio: RN-45 a RN-49.

## Referencias
- DIAN, Resolución 000247 de 2025 (IBUA 2026): https://normograma.dian.gov.co/dian//compilacion/docs/resolucion_dian_0247_2025.htm
- Fuentes completas en la issue #10.
