# ADR-0021: Despliegue en una EC2 con docker-compose, por fases

- **Estado:** Aceptada (2026-11-28)
- **Issue:** [#20](https://github.com/stockia-co/inventario-multiplataforma/issues/20)

## Contexto
El ACA exige la **web "funcional, publicada"**. Desplegar en AWS es un *plus* que se propuso el equipo. Se usa **una cuenta nueva de AWS** con el plan gratuito: $100 de crédito más hasta $100 por actividades, durante 6 meses. La entrega es el **11/01/2027** y el sistema debe quedar arriba hasta el 11/03/2027.

## Decisión
- **EC2 `t4g.medium`** (ARM, 4 GB) en us-east-1, con **docker-compose** para la API, Keycloak y PostgreSQL 18. Es el mismo archivo que se usa en local.
- La web va en **S3 + CloudFront**, con **HTTPS** mediante Caddy y Let's Encrypt.
- **Respaldo diario** a S3. **AWS Budgets** con alertas de $10, $25 y $50. Alertas en **CloudWatch**.
- **Plan B:** el mismo docker-compose en local.

| Fase | Cuándo | Qué | Costo |
|---|---|---|---|
| 0 | Hoy → ~08/12/2026 | Todo en local. `infra/` y el script de despliegue probados | $0 |
| 1 | ~08/12/2026 | Cuenta nueva + Budgets. Prueba de humo de 2–3 días con un esqueleto | ≈ $3 |
| 2 | 18–23/12/2026 | Despliegue real 24/7 | — |
| 3 | 11/01 → 11/03/2027 | Sigue arriba. Al final, checklist de cierre | — |
| **Total** | | | **≈ $81–86** |

## Alternativas consideradas (precios oficiales de us-east-1, consultados el 2026-11-28)
| Opción | USD/mes |
|---|---|
| Lightsail 4 GB | ≈ 23,5 (no se pudo confirmar que esté incluido en el plan gratuito) |
| **EC2 t4g.medium + 30 GB gp3 + IPv4** ✅ | ≈ 30,6 |
| App Runner (API + Keycloak) + RDS | ≈ 65,6 |
| RDS + Fargate (2 servicios) + ALB | ≈ 94,1 (supera los créditos) |

## Consecuencias
- **RDS + Fargate + ALB queda documentada como la arquitectura objetivo de producción** en el documento IEEE, con esta tabla como justificación.
- Hay que encontrar temprano los problemas de Keycloak detrás del proxy, de las URL de redirección y de CORS (fase 1).
- Los recursos olvidados (EBS, IP, snapshots) siguen cobrando, por eso existe la checklist de cierre.
