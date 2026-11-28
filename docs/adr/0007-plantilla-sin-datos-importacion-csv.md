# ADR-0007: El sistema es una plantilla sin datos, con importación CSV

- **Estado:** Aceptada (2026-11-27)

## Decisión
El repositorio no contiene datos de empresas, datos personales ni claves. La instalación crea la estructura vacía, los catálogos y un administrador inicial que debe cambiar su clave. Cada empresa carga productos, clientes e inventario inicial por **importación CSV** con validación completa del archivo y grabación todo o nada (RN-36 a RN-42). Las demostraciones usan CSV ficticios en `database/ejemplos/`.

## Consecuencias
- Se eliminaron del repo los datos del legado, incluido el historial de git.
- El repositorio pudo hacerse público.
