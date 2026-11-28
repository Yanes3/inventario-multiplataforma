-- =====================================================================================================================
-- Stockia · V2 · Catálogos base independientes del país (RN-36: instalación limpia, sin datos de empresas)
-- =====================================================================================================================

-- Módulos: el núcleo siempre encendido; el resto apagado hasta que el ADMIN lo active dentro de su plan (ADR-0005/0006).
INSERT INTO module_state (code, enabled) VALUES
    ('core', true),
    ('inventory-advanced', false),
    ('csv-import', false),
    ('multi-branch', false),
    ('transfers', false),
    ('dashboard', false);

-- Siempre existe la "Sede principal" (ADR-0005): encender multisede no requiere migrar datos.
INSERT INTO branch (code, name, main) VALUES ('PRI', 'Sede principal', true);

-- Motivos de anulación (RN-59); el ADMIN puede agregar o desactivar.
INSERT INTO voidance_reason (code, name) VALUES
    ('DATA_ENTRY_ERROR', 'Error de digitación'),
    ('CUSTOMER_WITHDREW', 'El cliente desiste de la compra'),
    ('PRODUCT_RETURNED', 'Producto devuelto'),
    ('OTHER', 'Otro');
