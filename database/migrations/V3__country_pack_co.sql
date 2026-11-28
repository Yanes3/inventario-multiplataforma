-- =====================================================================================================================
-- Stockia · V3 · Paquete de país: Colombia (CO) — #26 decisión 2c
-- Para otro país se crea un paquete equivalente (tipos de documento, impuestos, moneda, idioma y zona horaria).
-- Tarifas vigentes a 2026-11-28 (fuentes en la issue #10). El ADMIN las mantiene actualizadas (ADR-0009).
-- =====================================================================================================================

INSERT INTO document_type (code, name, country, validation) VALUES
    ('CC',   'Cédula de ciudadanía',                 'CO', 'CO_NUMERIC'),
    ('NIT',  'Número de Identificación Tributaria',  'CO', 'CO_NIT_CHECK_DIGIT'),
    ('CE',   'Cédula de extranjería',                'CO', 'ALPHANUMERIC'),
    ('PA',   'Pasaporte',                            'CO', 'ALPHANUMERIC'),
    ('TI',   'Tarjeta de identidad',                 'CO', 'CO_NUMERIC'),
    ('NUIP', 'Número único de identificación personal', 'CO', 'CO_NUMERIC');

-- Empresa: valores iniciales que el administrador debe completar en el primer ingreso (RN-37).
INSERT INTO company_settings (legal_name, document_type_id, document_number, country, currency, currency_decimals,
                              locale, time_zone, vat_registered)
SELECT 'Mi empresa (por configurar)', id, '000000000', 'CO', 'COP', 0, 'es-CO', 'America/Bogota', true
FROM document_type WHERE country = 'CO' AND code = 'NIT';

-- Impuestos de Colombia (ADR-0009). IBUA: valor fijo por unidad de 100 ml; la tarifa depende del contenido de azúcar,
-- así que se cargan los dos tramos de 2026 y el ADMIN asigna el que corresponde a cada producto.
-- ⚠️ Valores de fuente secundaria: verificar contra la Resolución DIAN 000247 de 2025 antes de producción.
INSERT INTO tax (name, kind, method, rate, valid_from) VALUES
    ('IVA Excluido',                    'VAT',         'PERCENTAGE',     0,  DATE '2026-01-01'),
    ('IVA Exento 0%',                   'VAT',         'PERCENTAGE',     0,  DATE '2026-01-01'),
    ('IVA 5%',                          'VAT',         'PERCENTAGE',     5,  DATE '2026-01-01'),
    ('IVA 19%',                         'VAT',         'PERCENTAGE',    19,  DATE '2026-01-01'),
    ('INC 8%',                          'CONSUMPTION', 'PERCENTAGE',     8,  DATE '2026-01-01'),
    ('Ultraprocesados 20%',             'HEALTH',      'PERCENTAGE',    20,  DATE '2026-01-01'),
    ('IBUA 5–9 g azúcar (por 100 ml)',  'HEALTH',      'FIXED_PER_UNIT', 40, DATE '2026-01-01'),
    ('IBUA ≥ 9 g azúcar (por 100 ml)',  'HEALTH',      'FIXED_PER_UNIT', 68, DATE '2026-01-01');

-- "Consumidor final" (RN-53): número 222222222222, convención de la DIAN para ventas sin identificar al comprador.
INSERT INTO customer (document_type_id, document_number, first_name, walk_in)
SELECT id, '222222222222', 'Consumidor final', true
FROM document_type WHERE country = 'CO' AND code = 'CC';
