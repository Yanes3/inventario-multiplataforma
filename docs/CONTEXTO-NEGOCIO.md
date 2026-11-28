# Contexto de negocio

## Qué es

Proyecto ACA de **Arquitectura de Software** (CUN, Ingeniería de Sistemas). Hay que diseñar y construir un
**sistema completo multiplataforma** de inventario y facturación con tres entornos operativos que
comparten la misma lógica de negocio:

| Entorno | Entregable |
|---|---|
| Sitio web | Interfaz web funcional, publicada |
| Software de escritorio | Ejecutable `.exe` (Java) |
| Aplicación móvil | Instalador `.apk` (Kotlin) |

## Problema que resuelve

Un pequeño comercio minorista necesita administrar **productos, existencias, clientes, usuarios y facturas**
desde cualquier dispositivo:
- en el mostrador (escritorio),
- desde la oficina o la casa (web),
- y en bodega o en la calle (móvil).

La versión anterior era una aplicación de escritorio aislada que se conectaba directo a MySQL local. Eso impedía usarla
desde otros dispositivos y tenía fallas de seguridad (ver [`ARQUITECTURA.md`](ARQUITECTURA.md#sistema-legado)).

## El producto es una plantilla

El sistema **no trae datos de ninguna empresa**. Se entrega como una plantilla que cualquier comercio puede
desplegar y llenar con su propia información:
- La instalación crea la estructura vacía y un usuario administrador inicial, que debe cambiar su clave al primer ingreso.
- Cada empresa carga sus productos, clientes e inventario inicial por **importación de archivos CSV**, con plantillas descargables.
- El repositorio público no contiene datos personales ni claves. Para las demostraciones se usan archivos CSV
  con datos **ficticios** (`database/ejemplos/`).

## Actores

| Actor | Qué hace |
|---|---|
| Administrador | Gestiona usuarios, productos, clientes; consulta reportes |
| Vendedor / cajero | Crea facturas, consulta productos y clientes |
| Bodeguero | Consulta y ajusta existencias (principalmente desde móvil) |

En el sistema legado, los perfiles se distinguen por `usuarios.idPerfil`.

## Stakeholders

- **Docente** del curso: evalúa el documento IEEE, el repositorio y el video.
- **Equipo** (grupo): todos deben tener aportes visibles en el historial de GitHub.
  Integrantes: _pendiente de registrar (nombre completo + usuario de GitHub)_.

## Restricciones de la entrega

- Documento titulado **"Proyecto"**, en norma IEEE (guía CUN de Ingeniería de Sistemas), con 3 capítulos:
  1. Anteproyecto: introducción, objetivo (qué / cómo / cuándo / dónde), justificación con **≥ 3 citas
     de las bases de datos de la biblioteca de la universidad** y contextualización.
  2. Aplicación: modelo arquitectónico, tipo de arquitectura, estructura y relación modular con
     diagramas, explicación del código, **enlace al repo** y **enlace al video (≤ 5 min, todos con cámara)**.
  3. Conclusiones: estado final, ventajas y retos, importancia profesional.
- El repositorio debe contener: el código de los 3 entornos, los ejecutables compilados, los scripts de BD, los diagramas
  y un README con instrucciones de instalación y ejecución.
- **Sin el producto en el repo y enlazado en el Cap. 2, la nota es 0.0.**
- Rúbrica: 40% trabajo colaborativo (historial del repo + video). El resto, 10% por criterio.
- Plus que se propone el equipo: dejar el sistema **desplegado y funcional en AWS** (aprovechando un bootcamp de AWS).
- Fecha de entrega: _pendiente de confirmar_.
