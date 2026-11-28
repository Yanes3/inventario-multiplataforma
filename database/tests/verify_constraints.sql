-- =====================================================================================================================
-- Verifica que la base de datos proteja las reglas de negocio que le corresponden.
-- Cada caso DEBE fallar; si alguno se acepta, el script lanza un error y la CI queda en rojo.
-- Todo corre en una transacción que se revierte: no deja datos.
-- =====================================================================================================================
\o /dev/null
BEGIN;

CREATE FUNCTION pg_temp.expect_error(label text, stmt text) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
    EXECUTE stmt;
    RAISE EXCEPTION 'FALLÓ: % (la base de datos aceptó la operación)', label;
EXCEPTION
    WHEN raise_exception THEN RAISE;                 -- re-lanza el FALLÓ de arriba
    WHEN others THEN RAISE NOTICE 'ok: %', label;
END $$;

-- Datos mínimos
INSERT INTO product (sku, name, unit_price) VALUES ('TEST-1', 'Producto de prueba', 2500);
INSERT INTO branch_stock (branch_id, product_id, quantity)
    SELECT b.id, p.id, 5 FROM branch b, product p WHERE b.main AND p.sku = 'TEST-1';
INSERT INTO stock_movement (branch_id, product_id, type, quantity, resulting_quantity, reference_kind, reference_id, created_by)
    SELECT b.id, p.id, 'RECEIPT', 5, 5, 'GOODS_RECEIPT', uuidv7(), 'ci' FROM branch b, product p WHERE b.main AND p.sku = 'TEST-1';
INSERT INTO goods_receipt (branch_id, supplier_name, supplier_document, app, created_by)
    SELECT id, 'Proveedor S.A.', 'REM-100', 'mobile', 'ci' FROM branch WHERE main;
INSERT INTO numbering_range (branch_id, prefix, resolution_number, from_number, to_number, next_number, valid_from, valid_to)
    SELECT id, 'PRI', 'R-CI', 1, 100, 1, current_date, current_date + 365 FROM branch WHERE main;

DO $$
BEGIN
    IF (SELECT count(*) FROM numbering_range WHERE resolution_number = 'R-CI') <> 1
       OR (SELECT count(*) FROM customer WHERE walk_in) <> 1
       OR (SELECT count(*) FROM branch_stock) < 1 THEN
        RAISE EXCEPTION 'FALLÓ: faltan datos iniciales para las pruebas';
    END IF;
END $$;

SELECT pg_temp.expect_error('RN-27 stock negativo', $$UPDATE branch_stock SET quantity = -1$$);
SELECT pg_temp.expect_error('RN-31 kardex: UPDATE', $$UPDATE stock_movement SET quantity = 99$$);
SELECT pg_temp.expect_error('RN-31 kardex: DELETE', $$DELETE FROM stock_movement$$);
SELECT pg_temp.expect_error('RN-31 auditoría: DELETE',
    $$INSERT INTO audit_log (actor, action, entity_type, entity_id) VALUES ('ci', 'CREATE', 'Product', uuidv7());
      DELETE FROM audit_log$$);
SELECT pg_temp.expect_error('RN-51 SKU duplicado (sin importar mayúsculas)',
    $$INSERT INTO product (sku, name, unit_price) VALUES ('test-1', 'Otro', 1000)$$);
SELECT pg_temp.expect_error('RN-12 precio debe ser > 0', $$INSERT INTO product (sku, name, unit_price) VALUES ('Z', 'Gratis', 0)$$);
SELECT pg_temp.expect_error('RN-53 consumidor final no se inactiva', $$UPDATE customer SET active = false WHERE walk_in$$);
SELECT pg_temp.expect_error('RN-53 un solo consumidor final',
    $$INSERT INTO customer (document_type_id, document_number, first_name, walk_in)
      SELECT document_type_id, '1', 'Otro', true FROM customer WHERE walk_in$$);
SELECT pg_temp.expect_error('RN-52 documento duplicado',
    $$INSERT INTO customer (document_type_id, document_number, first_name)
      SELECT document_type_id, document_number, 'Copia' FROM customer WHERE walk_in$$);
SELECT pg_temp.expect_error('ADR-0005 una sola sede principal', $$INSERT INTO branch (code, name, main) VALUES ('X', 'Otra', true)$$);
SELECT pg_temp.expect_error('ADR-0005 la sede principal no se inactiva', $$UPDATE branch SET active = false WHERE main$$);
SELECT pg_temp.expect_error('RN-30 una venta no puede sumar stock',
    $$INSERT INTO stock_movement (branch_id, product_id, type, quantity, resulting_quantity, reference_kind, reference_id, created_by)
      SELECT branch_id, product_id, 'SALE', 3, 8, 'INVOICE', uuidv7(), 'ci' FROM branch_stock LIMIT 1$$);
SELECT pg_temp.expect_error('RN-65 documento del proveedor repetido',
    $$INSERT INTO goods_receipt (branch_id, supplier_name, supplier_document, app, created_by)
      SELECT id, ' proveedor s.a. ', 'rem-100', 'web', 'ci' FROM branch WHERE main$$);
SELECT pg_temp.expect_error('RN-57 rango con fin menor que el inicio',
    $$INSERT INTO numbering_range (branch_id, prefix, resolution_number, from_number, to_number, next_number, valid_from, valid_to)
      SELECT id, 'PRI', 'R1', 100, 10, 100, current_date, current_date FROM branch WHERE main$$);
SELECT pg_temp.expect_error('RN-59 anulada sin motivo',
    $$INSERT INTO invoice (branch_id, numbering_range_id, sequence_number, number, customer_id, issued_by, app, currency,
                           subtotal, tax_total, total, status)
      SELECT r.branch_id, r.id, 1, 'PRI-1', c.id, 'ci', 'desktop', 'COP', 100, 19, 119, 'VOIDED'
      FROM numbering_range r, customer c WHERE r.resolution_number = 'R-CI' AND c.walk_in$$);
SELECT pg_temp.expect_error('Total = subtotal + impuestos',
    $$INSERT INTO invoice (branch_id, numbering_range_id, sequence_number, number, customer_id, issued_by, app, currency,
                           subtotal, tax_total, total)
      SELECT r.branch_id, r.id, 1, 'PRI-1', c.id, 'ci', 'desktop', 'COP', 100, 19, 500
      FROM numbering_range r, customer c WHERE r.resolution_number = 'R-CI' AND c.walk_in$$);
SELECT pg_temp.expect_error('E.164 en teléfonos', $$INSERT INTO branch (code, name, phone) VALUES ('T', 'Tel', '3001234567')$$);

-- La versión (ETag) debe incrementarse sola.
DO $$
DECLARE v bigint;
BEGIN
    UPDATE product SET name = 'Producto renombrado' WHERE sku = 'TEST-1' RETURNING version INTO v;
    IF v <> 1 THEN RAISE EXCEPTION 'FALLÓ: version esperada 1, obtenida %', v; END IF;
    RAISE NOTICE 'ok: version se incrementa en cada UPDATE';
END $$;

ROLLBACK;
