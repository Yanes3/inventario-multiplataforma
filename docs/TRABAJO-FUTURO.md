# Trabajo futuro y lecciones aprendidas

Insumo para el capítulo 3 del documento IEEE (conclusiones, ventajas y retos). Cada punto indica de dónde viene.

## Trabajo futuro

### Negocio y normativa
| Mejora | Origen |
|---|---|
| Adaptador de facturación electrónica y documento equivalente POS electrónico con un proveedor tecnológico autorizado | ADR-0010 |
| Notas crédito electrónicas y devolución parcial | ADR-0010, ADR-0016 |
| Adaptadores de facturación para otros países (SUNAT, SAT, SII) | ADR-0010 |
| Retenciones (retefuente, reteIVA, reteICA) | ADR-0009 |
| Varias monedas | ADR-0009 |
| Precios distintos por sede | ADR-0015 |
| Rol BODEGUERO separado del EMPLEADO | ADR-0004 |

### Plataforma
| Mejora | Origen |
|---|---|
| Arquitectura objetivo: RDS Multi-AZ, ECS Fargate, ALB y Secrets Manager | ADR-0021 |
| Réplica de lectura para reportes e instancia separada para Keycloak | ADR-0012 |
| SaaS multiempresa (una base o un esquema por empresa) | ADR-0008, ADR-0012 |
| Trazas distribuidas con OpenTelemetry | ADR-0020 |
| JasperReports para reportes complejos e impresión directa ESC/POS | ADR-0018 |
| Pentest profesional | ADR-0019 |

## Lecciones aprendidas (se completan durante el proyecto)
- **Los requisitos legales son más grandes de lo que parecen.** La factura electrónica de la DIAN implica un proyecto
  aparte. Aislarla con un puerto desde el diseño permitió acotar el alcance sin cerrar la puerta (ADR-0010).
- **Elegir versiones vigentes y con soporte largo, no la última que salió.** Java 25 LTS, PostgreSQL 18 y Spring Boot
  4.2 se eligieron cruzando el soporte de cada componente (ADR-0001, ADR-0012).
- **Verificar los argumentos técnicos.** El supuesto conflicto entre JasperReports y Spring 7 resultó débil al
  revisarlo, y no se usó como motivo de descarte (ADR-0018).
- **El costo también es arquitectura.** La arquitectura "de libro" (RDS + Fargate + ALB) superaba el presupuesto. Se
  desplegó una versión simple y la completa quedó documentada como objetivo (ADR-0021).
- **Documentar el porqué de cada decisión en su issue** facilitó la trazabilidad y la redacción del documento.
