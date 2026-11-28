-- =====================================================================================================================
-- Stockia · V1 · Esquema inicial (PostgreSQL 18)
-- Decisiones: ADR-0012 (PostgreSQL 18), ADR-0013 (UUIDv7), ADR-0022 (convenciones del modelo, #26 decisión 4).
-- Convenciones:
--   * Tablas y columnas en inglés y snake_case (GLOSSARY.md).
--   * Una empresa por instalación: no hay company_id (single-tenant).
--   * id uuid DEFAULT uuidv7(); fechas timestamptz; dinero numeric(19,4); version para ETag / bloqueo optimista.
--   * Borrado lógico con "active" (RN-34). Los movimientos y la auditoría solo admiten inserciones (RN-31).
-- =====================================================================================================================

-- ---------------------------------------------------------------------------------------------------------------------
-- Utilidades
-- ---------------------------------------------------------------------------------------------------------------------

-- Actualiza updated_at e incrementa version en cada UPDATE.
CREATE FUNCTION touch_row() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    NEW.updated_at := now();
    NEW.version := OLD.version + 1;
    RETURN NEW;
END $$;

-- Impide modificar o borrar filas de tablas inmutables (kardex y auditoría, RN-31).
CREATE FUNCTION forbid_change() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    RAISE EXCEPTION 'La tabla % es inmutable: solo admite inserciones (RN-31)', TG_TABLE_NAME
        USING ERRCODE = 'integrity_constraint_violation';
END $$;

-- ---------------------------------------------------------------------------------------------------------------------
-- Configuración, catálogos y licencia
-- ---------------------------------------------------------------------------------------------------------------------

CREATE TABLE document_type (
    id          uuid PRIMARY KEY DEFAULT uuidv7(),
    code        varchar(10)  NOT NULL,
    name        varchar(80)  NOT NULL,
    country     char(2)      NOT NULL CHECK (country ~ '^[A-Z]{2}$'),
    validation  varchar(40)  NOT NULL,                -- estrategia por país (ADR-0013 ajustado por #26)
    active      boolean      NOT NULL DEFAULT true,
    created_at  timestamptz  NOT NULL DEFAULT now(),
    updated_at  timestamptz  NOT NULL DEFAULT now(),
    created_by  varchar(64)  NOT NULL DEFAULT 'system',
    updated_by  varchar(64)  NOT NULL DEFAULT 'system',
    version     bigint       NOT NULL DEFAULT 0,
    UNIQUE (country, code)
);

-- Una sola fila: la empresa dueña de la instalación (decisión 4a de la #26).
CREATE TABLE company_settings (
    id                  boolean PRIMARY KEY DEFAULT true CHECK (id),
    legal_name          varchar(160) NOT NULL,
    trade_name          varchar(160),
    document_type_id    uuid         NOT NULL REFERENCES document_type (id),
    document_number     varchar(20)  NOT NULL,
    check_digit         varchar(1),
    country             char(2)      NOT NULL CHECK (country ~ '^[A-Z]{2}$'),
    currency            char(3)      NOT NULL CHECK (currency ~ '^[A-Z]{3}$'),
    currency_decimals   smallint     NOT NULL DEFAULT 0 CHECK (currency_decimals BETWEEN 0 AND 4),
    locale              varchar(20)  NOT NULL,
    time_zone           varchar(40)  NOT NULL,
    vat_registered      boolean      NOT NULL DEFAULT true,          -- RN-47
    address             varchar(200),
    phone               varchar(16)  CHECK (phone ~ '^\+[1-9][0-9]{6,14}$'),
    email               varchar(160),
    logo_path           varchar(300),
    created_at          timestamptz  NOT NULL DEFAULT now(),
    updated_at          timestamptz  NOT NULL DEFAULT now(),
    created_by          varchar(64)  NOT NULL DEFAULT 'system',
    updated_by          varchar(64)  NOT NULL DEFAULT 'system',
    version             bigint       NOT NULL DEFAULT 0
);

-- Estado de cada módulo (ADR-0005). Que esté en el plan lo decide la licencia; aquí solo si el ADMIN lo encendió.
CREATE TABLE module_state (
    code        varchar(30) PRIMARY KEY
                CHECK (code IN ('core', 'inventory-advanced', 'csv-import', 'multi-branch', 'transfers', 'dashboard')),
    enabled     boolean     NOT NULL DEFAULT false,
    created_at  timestamptz NOT NULL DEFAULT now(),
    updated_at  timestamptz NOT NULL DEFAULT now(),
    created_by  varchar(64) NOT NULL DEFAULT 'system',
    updated_by  varchar(64) NOT NULL DEFAULT 'system',
    version     bigint      NOT NULL DEFAULT 0
);

-- Licencias cargadas (ADR-0008). Solo una vigente.
CREATE TABLE license (
    id            uuid PRIMARY KEY DEFAULT uuidv7(),
    token         text         NOT NULL,
    plan          varchar(20)  NOT NULL CHECK (plan IN ('BASIC', 'PROFESSIONAL', 'ENTERPRISE')),
    company_name  varchar(160) NOT NULL,
    expires_at    timestamptz  NOT NULL,
    limits        jsonb        NOT NULL DEFAULT '{}'::jsonb,
    current       boolean      NOT NULL DEFAULT true,
    created_at    timestamptz  NOT NULL DEFAULT now(),
    created_by    varchar(64)  NOT NULL
);
CREATE UNIQUE INDEX ux_license_current ON license (current) WHERE current;

-- ---------------------------------------------------------------------------------------------------------------------
-- Sedes y usuarios
-- ---------------------------------------------------------------------------------------------------------------------

CREATE TABLE branch (
    id          uuid PRIMARY KEY DEFAULT uuidv7(),
    code        varchar(10)  NOT NULL UNIQUE,
    name        varchar(80)  NOT NULL,
    address     varchar(200),
    city        varchar(80),
    phone       varchar(16)  CHECK (phone ~ '^\+[1-9][0-9]{6,14}$'),
    main        boolean      NOT NULL DEFAULT false,              -- "Sede principal" (ADR-0005)
    active      boolean      NOT NULL DEFAULT true,
    created_at  timestamptz  NOT NULL DEFAULT now(),
    updated_at  timestamptz  NOT NULL DEFAULT now(),
    created_by  varchar(64)  NOT NULL DEFAULT 'system',
    updated_by  varchar(64)  NOT NULL DEFAULT 'system',
    version     bigint       NOT NULL DEFAULT 0,
    CHECK (NOT (main AND NOT active))                             -- la principal no se inactiva
);
CREATE UNIQUE INDEX ux_branch_main ON branch (main) WHERE main;

-- Usuario de negocio: la identidad, el rol y la clave viven en Keycloak (ADR-0014).
CREATE TABLE app_user (
    id                 uuid PRIMARY KEY DEFAULT uuidv7(),
    keycloak_sub       varchar(64)  NOT NULL UNIQUE,
    email              varchar(160) NOT NULL,
    display_name       varchar(160) NOT NULL,
    default_branch_id  uuid         NOT NULL REFERENCES branch (id),
    federated          boolean      NOT NULL DEFAULT false,
    active             boolean      NOT NULL DEFAULT true,
    last_login_at      timestamptz,
    created_at         timestamptz  NOT NULL DEFAULT now(),
    updated_at         timestamptz  NOT NULL DEFAULT now(),
    created_by         varchar(64)  NOT NULL DEFAULT 'system',
    updated_by         varchar(64)  NOT NULL DEFAULT 'system',
    version            bigint       NOT NULL DEFAULT 0
);

-- Sedes asignadas (RN-55).
CREATE TABLE user_branch (
    user_id     uuid NOT NULL REFERENCES app_user (id),
    branch_id   uuid NOT NULL REFERENCES branch (id),
    created_at  timestamptz NOT NULL DEFAULT now(),
    created_by  varchar(64) NOT NULL DEFAULT 'system',
    PRIMARY KEY (user_id, branch_id)
);

-- Resoluciones y rangos de numeración por sede (RN-57).
CREATE TABLE numbering_range (
    id                 uuid PRIMARY KEY DEFAULT uuidv7(),
    branch_id          uuid         NOT NULL REFERENCES branch (id),
    prefix             varchar(10)  NOT NULL,
    resolution_number  varchar(40)  NOT NULL,
    from_number        bigint       NOT NULL CHECK (from_number >= 1),
    to_number          bigint       NOT NULL,
    next_number        bigint       NOT NULL,
    valid_from         date         NOT NULL,
    valid_to           date         NOT NULL,
    active             boolean      NOT NULL DEFAULT true,
    created_at         timestamptz  NOT NULL DEFAULT now(),
    updated_at         timestamptz  NOT NULL DEFAULT now(),
    created_by         varchar(64)  NOT NULL DEFAULT 'system',
    updated_by         varchar(64)  NOT NULL DEFAULT 'system',
    version            bigint       NOT NULL DEFAULT 0,
    CHECK (to_number >= from_number),
    CHECK (next_number BETWEEN from_number AND to_number + 1),     -- to_number + 1 = rango agotado
    CHECK (valid_to >= valid_from)
);
CREATE INDEX ix_numbering_range_branch ON numbering_range (branch_id) WHERE active;

-- ---------------------------------------------------------------------------------------------------------------------
-- Catálogo
-- ---------------------------------------------------------------------------------------------------------------------

CREATE TABLE tax (
    id          uuid PRIMARY KEY DEFAULT uuidv7(),
    name        varchar(80)    NOT NULL,
    kind        varchar(20)    NOT NULL CHECK (kind IN ('VAT', 'CONSUMPTION', 'HEALTH', 'OTHER')),
    method      varchar(20)    NOT NULL CHECK (method IN ('PERCENTAGE', 'FIXED_PER_UNIT')),
    rate        numeric(19, 4) NOT NULL CHECK (rate >= 0),
    valid_from  date           NOT NULL,
    valid_to    date,
    active      boolean        NOT NULL DEFAULT true,
    created_at  timestamptz    NOT NULL DEFAULT now(),
    updated_at  timestamptz    NOT NULL DEFAULT now(),
    created_by  varchar(64)    NOT NULL DEFAULT 'system',
    updated_by  varchar(64)    NOT NULL DEFAULT 'system',
    version     bigint         NOT NULL DEFAULT 0,
    CHECK (valid_to IS NULL OR valid_to >= valid_from)
);

CREATE TABLE product (
    id                     uuid PRIMARY KEY DEFAULT uuidv7(),
    sku                    varchar(40)    NOT NULL,
    barcode                varchar(20),
    name                   varchar(120)   NOT NULL,
    description            varchar(500),
    unit_price             numeric(19, 4) NOT NULL CHECK (unit_price > 0),   -- sin impuestos (RN-12, RN-48)
    default_minimum_stock  integer        NOT NULL DEFAULT 0 CHECK (default_minimum_stock >= 0),
    active                 boolean        NOT NULL DEFAULT true,
    created_at             timestamptz    NOT NULL DEFAULT now(),
    updated_at             timestamptz    NOT NULL DEFAULT now(),
    created_by             varchar(64)    NOT NULL DEFAULT 'system',
    updated_by             varchar(64)    NOT NULL DEFAULT 'system',
    version                bigint         NOT NULL DEFAULT 0
);
CREATE UNIQUE INDEX ux_product_sku ON product (upper(sku));                                   -- RN-51
CREATE UNIQUE INDEX ux_product_barcode ON product (barcode) WHERE barcode IS NOT NULL;      -- RN-51
CREATE INDEX ix_product_name ON product (lower(name) text_pattern_ops);                      -- búsqueda por prefijo (RN-15)

CREATE TABLE product_tax (
    product_id  uuid NOT NULL REFERENCES product (id),
    tax_id      uuid NOT NULL REFERENCES tax (id),
    PRIMARY KEY (product_id, tax_id)
);

CREATE TABLE customer (
    id                uuid PRIMARY KEY DEFAULT uuidv7(),
    document_type_id  uuid         NOT NULL REFERENCES document_type (id),
    document_number   varchar(20)  NOT NULL,
    check_digit       varchar(1),
    first_name        varchar(80)  NOT NULL,
    last_name         varchar(80),
    email             varchar(160),
    phone             varchar(16)  CHECK (phone ~ '^\+[1-9][0-9]{6,14}$'),
    address           varchar(200),
    city              varchar(80),
    birth_date        date,
    walk_in           boolean      NOT NULL DEFAULT false,         -- "Consumidor final" (RN-53)
    active            boolean      NOT NULL DEFAULT true,
    created_at        timestamptz  NOT NULL DEFAULT now(),
    updated_at        timestamptz  NOT NULL DEFAULT now(),
    created_by        varchar(64)  NOT NULL DEFAULT 'system',
    updated_by        varchar(64)  NOT NULL DEFAULT 'system',
    version           bigint       NOT NULL DEFAULT 0,
    UNIQUE (document_type_id, document_number),                    -- RN-52
    CHECK (NOT (walk_in AND NOT active))                           -- RN-53: no se inactiva
);
CREATE UNIQUE INDEX ux_customer_walk_in ON customer (walk_in) WHERE walk_in;
CREATE INDEX ix_customer_name ON customer (lower(first_name) text_pattern_ops);              -- RN-11

-- ---------------------------------------------------------------------------------------------------------------------
-- Inventario: saldo por sede (branch_stock) + historial inmutable (stock_movement)
-- ---------------------------------------------------------------------------------------------------------------------

CREATE TABLE branch_stock (
    branch_id      uuid           NOT NULL REFERENCES branch (id),
    product_id     uuid           NOT NULL REFERENCES product (id),
    quantity       integer        NOT NULL DEFAULT 0 CHECK (quantity >= 0),        -- RN-27
    minimum_stock  integer        NOT NULL DEFAULT 0 CHECK (minimum_stock >= 0),   -- RN-24, RN-58
    average_cost   numeric(19, 4) NOT NULL DEFAULT 0 CHECK (average_cost >= 0),    -- RN-70
    created_at     timestamptz    NOT NULL DEFAULT now(),
    updated_at     timestamptz    NOT NULL DEFAULT now(),
    created_by     varchar(64)    NOT NULL DEFAULT 'system',
    updated_by     varchar(64)    NOT NULL DEFAULT 'system',
    version        bigint         NOT NULL DEFAULT 0,
    PRIMARY KEY (branch_id, product_id)
);
CREATE INDEX ix_branch_stock_alert ON branch_stock (branch_id) WHERE quantity <= minimum_stock;  -- RN-32

CREATE TABLE goods_receipt (
    id                 uuid PRIMARY KEY DEFAULT uuidv7(),
    branch_id          uuid         NOT NULL REFERENCES branch (id),
    client_reference   uuid         UNIQUE,                                         -- RN-64
    supplier_name      varchar(120) NOT NULL,
    supplier_document  varchar(40)  NOT NULL,                                       -- RN-65
    received_at        timestamptz  NOT NULL DEFAULT now(),
    app                varchar(10)  NOT NULL CHECK (app IN ('web', 'desktop', 'mobile')),
    observation        varchar(500),
    created_at         timestamptz  NOT NULL DEFAULT now(),
    created_by         varchar(64)  NOT NULL
);
CREATE UNIQUE INDEX ux_goods_receipt_supplier_doc
    ON goods_receipt (lower(btrim(supplier_name)), upper(btrim(supplier_document)));     -- RN-65

CREATE TABLE goods_receipt_line (
    id                uuid PRIMARY KEY DEFAULT uuidv7(),
    goods_receipt_id  uuid           NOT NULL REFERENCES goods_receipt (id),
    line_number       integer        NOT NULL,
    product_id        uuid           NOT NULL REFERENCES product (id),
    quantity          integer        NOT NULL CHECK (quantity > 0),
    unit_cost         numeric(19, 4) NOT NULL CHECK (unit_cost >= 0),                -- RN-70
    UNIQUE (goods_receipt_id, line_number)
);

CREATE TABLE stock_adjustment (
    id                  uuid PRIMARY KEY DEFAULT uuidv7(),
    branch_id           uuid           NOT NULL REFERENCES branch (id),
    product_id          uuid           NOT NULL REFERENCES product (id),
    quantity_delta      integer        NOT NULL CHECK (quantity_delta <> 0),
    reason              varchar(10)    NOT NULL CHECK (reason IN ('LOSS', 'DAMAGE', 'COUNT', 'OTHER')),  -- RN-26
    observation         varchar(500)   NOT NULL,
    unit_cost           numeric(19, 4) CHECK (unit_cost >= 0),
    resulting_quantity  integer        NOT NULL CHECK (resulting_quantity >= 0),
    created_at          timestamptz    NOT NULL DEFAULT now(),
    created_by          varchar(64)    NOT NULL
);

CREATE TABLE transfer (
    id              uuid PRIMARY KEY DEFAULT uuidv7(),
    from_branch_id  uuid         NOT NULL REFERENCES branch (id),
    to_branch_id    uuid         NOT NULL REFERENCES branch (id),
    status          varchar(12)  NOT NULL DEFAULT 'IN_TRANSIT' CHECK (status IN ('IN_TRANSIT', 'RECEIVED')),
    sent_at         timestamptz  NOT NULL DEFAULT now(),
    sent_by         varchar(64)  NOT NULL,
    received_at     timestamptz,
    received_by     varchar(64),
    observation     varchar(500),
    created_at      timestamptz  NOT NULL DEFAULT now(),
    updated_at      timestamptz  NOT NULL DEFAULT now(),
    created_by      varchar(64)  NOT NULL DEFAULT 'system',
    updated_by      varchar(64)  NOT NULL DEFAULT 'system',
    version         bigint       NOT NULL DEFAULT 0,
    CHECK (from_branch_id <> to_branch_id),
    CHECK ((status = 'RECEIVED') = (received_at IS NOT NULL))
);

CREATE TABLE transfer_line (
    id           uuid PRIMARY KEY DEFAULT uuidv7(),
    transfer_id  uuid           NOT NULL REFERENCES transfer (id),
    product_id   uuid           NOT NULL REFERENCES product (id),
    quantity     integer        NOT NULL CHECK (quantity > 0),
    unit_cost    numeric(19, 4) NOT NULL CHECK (unit_cost >= 0),
    UNIQUE (transfer_id, product_id)
);

-- ---------------------------------------------------------------------------------------------------------------------
-- Ventas
-- ---------------------------------------------------------------------------------------------------------------------

CREATE TABLE voidance_reason (
    id          uuid PRIMARY KEY DEFAULT uuidv7(),
    code        varchar(30)  NOT NULL UNIQUE,
    name        varchar(80)  NOT NULL,
    active      boolean      NOT NULL DEFAULT true,
    created_at  timestamptz  NOT NULL DEFAULT now(),
    updated_at  timestamptz  NOT NULL DEFAULT now(),
    created_by  varchar(64)  NOT NULL DEFAULT 'system',
    updated_by  varchar(64)  NOT NULL DEFAULT 'system',
    version     bigint       NOT NULL DEFAULT 0
);

CREATE TABLE invoice (
    id                     uuid PRIMARY KEY DEFAULT uuidv7(),
    branch_id              uuid           NOT NULL REFERENCES branch (id),
    numbering_range_id     uuid           NOT NULL REFERENCES numbering_range (id),
    sequence_number        bigint         NOT NULL,
    number                 varchar(30)    NOT NULL UNIQUE,                     -- prefijo + consecutivo (RN-57)
    customer_id            uuid           NOT NULL REFERENCES customer (id),
    issued_at              timestamptz    NOT NULL DEFAULT now(),
    issued_by              varchar(64)    NOT NULL,
    app                    varchar(10)    NOT NULL CHECK (app IN ('web', 'desktop', 'mobile')),
    currency               char(3)        NOT NULL,
    subtotal               numeric(19, 4) NOT NULL CHECK (subtotal >= 0),
    tax_total              numeric(19, 4) NOT NULL CHECK (tax_total >= 0),
    total                  numeric(19, 4) NOT NULL CHECK (total >= 0),
    notes                  varchar(500),
    status                 varchar(10)    NOT NULL DEFAULT 'ISSUED' CHECK (status IN ('ISSUED', 'VOIDED')),
    electronic_issuer      varchar(40)    NOT NULL DEFAULT 'none',            -- puerto ADR-0010
    electronic_status      varchar(20)    NOT NULL DEFAULT 'NOT_APPLICABLE'
                           CHECK (electronic_status IN ('NOT_APPLICABLE', 'PENDING', 'ACCEPTED', 'REJECTED')),
    voided_at              timestamptz,
    voided_by              varchar(64),
    voidance_reason_id     uuid           REFERENCES voidance_reason (id),
    voidance_observation   varchar(500),
    voidance_request_id    uuid,
    created_at             timestamptz    NOT NULL DEFAULT now(),
    updated_at             timestamptz    NOT NULL DEFAULT now(),
    created_by             varchar(64)    NOT NULL DEFAULT 'system',
    updated_by             varchar(64)    NOT NULL DEFAULT 'system',
    version                bigint         NOT NULL DEFAULT 0,
    UNIQUE (numbering_range_id, sequence_number),                               -- sin números repetidos
    CHECK (total = subtotal + tax_total),
    -- Una factura anulada tiene todos los datos de la anulación; una emitida no tiene ninguno (RN-59).
    CHECK ((status = 'VOIDED') = (voided_at IS NOT NULL AND voided_by IS NOT NULL
                                  AND voidance_reason_id IS NOT NULL AND voidance_observation IS NOT NULL))
);
CREATE INDEX ix_invoice_branch_issued ON invoice (branch_id, issued_at DESC);
CREATE INDEX ix_invoice_customer ON invoice (customer_id);

CREATE TABLE invoice_line (
    id           uuid PRIMARY KEY DEFAULT uuidv7(),
    invoice_id   uuid           NOT NULL REFERENCES invoice (id),
    line_number  integer        NOT NULL,
    product_id   uuid           NOT NULL REFERENCES product (id),
    sku          varchar(40)    NOT NULL,                                       -- copia histórica (RN-21)
    description  varchar(120)   NOT NULL,
    quantity     integer        NOT NULL CHECK (quantity > 0),
    unit_price   numeric(19, 4) NOT NULL CHECK (unit_price >= 0),
    unit_cost    numeric(19, 4) NOT NULL CHECK (unit_cost >= 0),                -- para devolver al costo original (RN-61)
    subtotal     numeric(19, 4) NOT NULL,
    tax_total    numeric(19, 4) NOT NULL,
    total        numeric(19, 4) NOT NULL,
    UNIQUE (invoice_id, line_number),
    CHECK (total = subtotal + tax_total)
);

CREATE TABLE invoice_line_tax (
    invoice_line_id  uuid           NOT NULL REFERENCES invoice_line (id),
    tax_id           uuid           NOT NULL REFERENCES tax (id),
    name             varchar(80)    NOT NULL,                                   -- copia histórica
    kind             varchar(20)    NOT NULL,
    method           varchar(20)    NOT NULL,
    rate             numeric(19, 4) NOT NULL,
    amount           numeric(19, 4) NOT NULL CHECK (amount >= 0),
    PRIMARY KEY (invoice_line_id, tax_id)
);

CREATE TABLE voidance_request (
    id               uuid PRIMARY KEY DEFAULT uuidv7(),
    invoice_id       uuid         NOT NULL REFERENCES invoice (id),
    requested_at     timestamptz  NOT NULL DEFAULT now(),
    requested_by     varchar(64)  NOT NULL,
    reason_id        uuid         NOT NULL REFERENCES voidance_reason (id),
    observation      varchar(500) NOT NULL,
    status           varchar(10)  NOT NULL DEFAULT 'PENDING' CHECK (status IN ('PENDING', 'APPROVED', 'REJECTED')),
    resolved_at      timestamptz,
    resolved_by      varchar(64),
    resolution_note  varchar(500),
    created_at       timestamptz  NOT NULL DEFAULT now(),
    updated_at       timestamptz  NOT NULL DEFAULT now(),
    created_by       varchar(64)  NOT NULL DEFAULT 'system',
    updated_by       varchar(64)  NOT NULL DEFAULT 'system',
    version          bigint       NOT NULL DEFAULT 0,
    CHECK ((status = 'PENDING') = (resolved_at IS NULL))
);
CREATE UNIQUE INDEX ux_voidance_request_pending ON voidance_request (invoice_id) WHERE status = 'PENDING';  -- RN-60

ALTER TABLE invoice
    ADD CONSTRAINT fk_invoice_voidance_request FOREIGN KEY (voidance_request_id) REFERENCES voidance_request (id);

-- ---------------------------------------------------------------------------------------------------------------------
-- Kardex: historial inmutable de movimientos (RN-30, RN-31, RN-33, RN-70)
-- ---------------------------------------------------------------------------------------------------------------------

CREATE TABLE stock_movement (
    id                  uuid PRIMARY KEY DEFAULT uuidv7(),
    branch_id           uuid           NOT NULL REFERENCES branch (id),
    product_id          uuid           NOT NULL REFERENCES product (id),
    type                varchar(15)    NOT NULL
                        CHECK (type IN ('RECEIPT', 'ADJUSTMENT', 'SALE', 'VOIDANCE', 'TRANSFER_OUT', 'TRANSFER_IN')),
    quantity            integer        NOT NULL CHECK (quantity <> 0),          -- con signo
    resulting_quantity  integer        NOT NULL CHECK (resulting_quantity >= 0),
    unit_cost           numeric(19, 4) CHECK (unit_cost >= 0),
    average_cost_after  numeric(19, 4) CHECK (average_cost_after >= 0),
    reference_kind      varchar(20)    NOT NULL
                        CHECK (reference_kind IN ('GOODS_RECEIPT', 'STOCK_ADJUSTMENT', 'INVOICE', 'TRANSFER')),
    reference_id        uuid           NOT NULL,
    reference_label     varchar(40),
    occurred_at         timestamptz    NOT NULL DEFAULT now(),
    created_by          varchar(64)    NOT NULL,
    -- El signo debe corresponder al tipo de movimiento.
    CHECK (CASE type
               WHEN 'RECEIPT'      THEN quantity > 0
               WHEN 'VOIDANCE'     THEN quantity > 0
               WHEN 'TRANSFER_IN'  THEN quantity > 0
               WHEN 'SALE'         THEN quantity < 0
               WHEN 'TRANSFER_OUT' THEN quantity < 0
               ELSE true
           END)
);
CREATE INDEX ix_stock_movement_ledger ON stock_movement (product_id, branch_id, occurred_at, id);
CREATE INDEX ix_stock_movement_reference ON stock_movement (reference_kind, reference_id);
CREATE TRIGGER trg_stock_movement_immutable
    BEFORE UPDATE OR DELETE ON stock_movement FOR EACH ROW EXECUTE FUNCTION forbid_change();

-- ---------------------------------------------------------------------------------------------------------------------
-- Idempotencia y auditoría (#26 decisiones 3d y 4e)
-- ---------------------------------------------------------------------------------------------------------------------

CREATE TABLE idempotency_key (
    user_sub         varchar(64)  NOT NULL,
    key              varchar(64)  NOT NULL,
    request_hash     char(64)     NOT NULL,          -- SHA-256 del contenido: otro contenido con la misma clave → 422
    response_status  smallint     NOT NULL,
    response_body    jsonb        NOT NULL,
    created_at       timestamptz  NOT NULL DEFAULT now(),
    PRIMARY KEY (user_sub, key)
);
CREATE INDEX ix_idempotency_key_created ON idempotency_key (created_at);   -- limpieza periódica

CREATE TABLE audit_log (
    id           uuid PRIMARY KEY DEFAULT uuidv7(),
    occurred_at  timestamptz  NOT NULL DEFAULT now(),
    actor        varchar(64)  NOT NULL,
    app          varchar(10)  CHECK (app IN ('web', 'desktop', 'mobile')),
    action       varchar(20)  NOT NULL
                 CHECK (action IN ('CREATE', 'UPDATE', 'DEACTIVATE', 'VOID', 'ENABLE', 'DISABLE', 'LICENSE_LOADED')),
    entity_type  varchar(40)  NOT NULL,
    entity_id    uuid         NOT NULL,
    before       jsonb,
    after        jsonb,
    trace_id     varchar(20)
);
CREATE INDEX ix_audit_log_entity ON audit_log (entity_type, entity_id, occurred_at DESC);
CREATE INDEX ix_audit_log_occurred ON audit_log (occurred_at DESC);
CREATE TRIGGER trg_audit_log_immutable
    BEFORE UPDATE OR DELETE ON audit_log FOR EACH ROW EXECUTE FUNCTION forbid_change();

-- ---------------------------------------------------------------------------------------------------------------------
-- Triggers de updated_at / version en las tablas editables
-- ---------------------------------------------------------------------------------------------------------------------

DO $$
DECLARE t text;
BEGIN
    FOREACH t IN ARRAY ARRAY['document_type', 'company_settings', 'module_state', 'branch', 'app_user',
                             'numbering_range', 'tax', 'product', 'customer', 'branch_stock', 'transfer',
                             'voidance_reason', 'invoice', 'voidance_request']
    LOOP
        EXECUTE format('CREATE TRIGGER trg_%1$s_touch BEFORE UPDATE ON %1$I FOR EACH ROW EXECUTE FUNCTION touch_row()', t);
    END LOOP;
END $$;
