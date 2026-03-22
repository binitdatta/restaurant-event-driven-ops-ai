-- ============================================================
--  GlobalBite Ops Platform — DDL Schema
--  Database : globalbite_ops
--  Engine   : MySQL 8.0
--  Charset  : utf8mb4 / utf8mb4_unicode_ci
-- ============================================================

CREATE DATABASE IF NOT EXISTS globalbite_ops
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE globalbite_ops;

-- ============================================================
--  ENUMS (implemented as VARCHAR with CHECK constraints)
--  MySQL 8.0 supports CHECK constraints natively.
--  Hibernate maps Java enums to ENUM or VARCHAR — we use
--  VARCHAR so adding new enum values never requires ALTER TABLE.
-- ============================================================

-- ============================================================
--  TABLE: gb_order_events
--  Raw order lifecycle events — contains full PII.
--  Restricted access. One row per event per order stage.
-- ============================================================
CREATE TABLE IF NOT EXISTS gb_order_events (
    id                  BIGINT          NOT NULL AUTO_INCREMENT,

    -- Correlation
    order_id            VARCHAR(64)     NOT NULL COMMENT 'Correlation ID linking all events for one order',
    correlation_id      VARCHAR(64)     NULL,

    -- Event classification
    event_type          VARCHAR(40)     NOT NULL COMMENT 'ORDER_PLACED | PAYMENT_ACCEPTED | PAYMENT_DECLINED | ORDER_SENT_TO_KITCHEN | ITEM_BEING_PREPARED | ITEM_COOKED | ORDER_READY_FOR_PICKUP | ORDER_DELIVERED | ORDER_CANCELLED | PARTIAL_REFUND | FULL_REFUND',

    -- Store / location
    store_id            VARCHAR(20)     NOT NULL COMMENT 'Store code e.g. US-CHI-0042',
    store_name          VARCHAR(120)    NULL,
    country_code        VARCHAR(3)      NULL COMMENT 'ISO 3166-1 alpha-3',
    city                VARCHAR(80)     NULL,
    region              VARCHAR(30)     NULL COMMENT 'US_EAST | US_WEST | US_CENTRAL | US_SOUTH | EUROPE_WEST | EUROPE_EAST | EUROPE_NORTH | EUROPE_SOUTH | AUSTRALIA_PACIFIC | MIDDLE_EAST_GULF | MIDDLE_EAST_LEVANT | AFRICA_NORTH | AFRICA_WEST | AFRICA_EAST | AFRICA_SOUTH | ASIA_SOUTHEAST | ASIA_EAST | LATIN_AMERICA',

    -- Channel
    channel             VARCHAR(30)     NULL COMMENT 'POS | KIOSK | MOBILE_APP | ONLINE | PARTNER_DOORDASH | PARTNER_UBEREATS | PARTNER_DELIVEROO | PARTNER_TALABAT | PARTNER_ZOMATO | PARTNER_OTHER',
    pos_terminal_id     VARCHAR(30)     NULL,
    kiosk_id            VARCHAR(30)     NULL,
    partner_order_ref   VARCHAR(80)     NULL,

    -- !! PII FIELDS — restricted !!
    customer_id         VARCHAR(64)     NULL COMMENT 'PII: Loyalty/session ID',
    customer_name       VARCHAR(120)    NULL COMMENT 'PII: Full name',
    customer_email      VARCHAR(180)    NULL COMMENT 'PII: Email address',
    customer_phone      VARCHAR(30)     NULL COMMENT 'PII: Phone number',
    delivery_address    TEXT            NULL COMMENT 'PII: Full delivery address',

    -- Financials
    subtotal_amount     DECIMAL(12,2)   NULL,
    tax_amount          DECIMAL(10,2)   NULL,
    discount_amount     DECIMAL(10,2)   NULL,
    total_amount        DECIMAL(12,2)   NULL,
    currency_code       VARCHAR(5)      NULL COMMENT 'ISO 4217',
    payment_method      VARCHAR(30)     NULL COMMENT 'CARD | CASH | MOBILE_PAY | PARTNER',
    payment_reference   VARCHAR(80)     NULL,

    -- Order content
    item_count          INT             NULL,
    items_json          TEXT            NULL COMMENT 'JSON array: [{sku, name, qty, unit_price}]',

    -- Timing
    event_time          DATETIME(3)     NOT NULL COMMENT 'Business timestamp of event (millisecond precision)',
    received_at         DATETIME(3)     NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT 'Wall-clock time message was persisted',

    -- Processing flag
    processed           TINYINT(1)      NOT NULL DEFAULT 0 COMMENT '1 once PII-stripped summary has been derived',

    -- Raw message for audit / replay
    raw_payload         TEXT            NULL,

    PRIMARY KEY (id),

    INDEX idx_oe_order_id    (order_id),
    INDEX idx_oe_event_type  (event_type),
    INDEX idx_oe_store_id    (store_id),
    INDEX idx_oe_event_time  (event_time),
    INDEX idx_oe_channel     (channel),
    INDEX idx_oe_region      (region),
    INDEX idx_oe_customer_id (customer_id),
    INDEX idx_oe_processed   (processed),

    -- Composite for the most common management query pattern
    INDEX idx_oe_store_time  (store_id, event_time DESC),
    INDEX idx_oe_region_time (region,   event_time DESC)

) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci
  COMMENT='Raw order lifecycle events. Contains PII. Restricted access.';


-- ============================================================
--  TABLE: gb_kitchen_events
--  Station-level kitchen lifecycle events.
--  No customer PII — staffId is an opaque identifier only.
-- ============================================================
CREATE TABLE IF NOT EXISTS gb_kitchen_events (
    id                  BIGINT          NOT NULL AUTO_INCREMENT,

    order_id            VARCHAR(64)     NOT NULL,
    kitchen_ticket_id   VARCHAR(64)     NULL COMMENT 'KDS ticket reference',

    store_id            VARCHAR(20)     NOT NULL,
    region              VARCHAR(30)     NULL,

    event_type          VARCHAR(40)     NOT NULL,

    -- Station context
    station             VARCHAR(30)     NULL COMMENT 'GRILL | FRYER | ASSEMBLY | DRINKS | PACKAGING',
    staff_id            VARCHAR(30)     NULL COMMENT 'Opaque staff identifier — NOT a name',

    -- Item detail
    item_sku            VARCHAR(40)     NULL,
    item_name           VARCHAR(120)    NULL,
    quantity            INT             NULL,

    -- Lifecycle timestamps
    ticket_printed_at   DATETIME(3)     NULL COMMENT 'KDS ticket printed',
    prep_started_at     DATETIME(3)     NULL COMMENT 'Staff started preparation',
    cook_started_at     DATETIME(3)     NULL COMMENT 'Cooking began',
    ready_at            DATETIME(3)     NULL COMMENT 'Item marked ready',
    delivered_at        DATETIME(3)     NULL COMMENT 'Handed off to customer',

    -- Derived timing metrics (computed by consumer)
    wait_time_secs      BIGINT          NULL COMMENT 'prep_started_at - ticket_printed_at',
    total_prep_secs     BIGINT          NULL COMMENT 'ready_at - prep_started_at',
    cook_time_secs      BIGINT          NULL COMMENT 'ready_at - cook_started_at',

    event_time          DATETIME(3)     NOT NULL,
    received_at         DATETIME(3)     NOT NULL DEFAULT CURRENT_TIMESTAMP(3),

    processed           TINYINT(1)      NOT NULL DEFAULT 0,

    PRIMARY KEY (id),

    INDEX idx_ke_order_id    (order_id),
    INDEX idx_ke_store_id    (store_id),
    INDEX idx_ke_event_type  (event_type),
    INDEX idx_ke_event_time  (event_time),
    INDEX idx_ke_station     (station),
    INDEX idx_ke_store_time  (store_id, event_time DESC)

) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci
  COMMENT='Kitchen station lifecycle events. No PII.';


-- ============================================================
--  TABLE: gb_sales_summary
--  PII-stripped summary — one row per completed order.
--  Safe for broad internal distribution and analytics.
-- ============================================================
CREATE TABLE IF NOT EXISTS gb_sales_summary (
    id                  BIGINT          NOT NULL AUTO_INCREMENT,

    order_id            VARCHAR(64)     NOT NULL COMMENT 'One summary row per order',

    -- Store
    store_id            VARCHAR(20)     NOT NULL,
    store_name          VARCHAR(120)    NULL,
    country_code        VARCHAR(3)      NULL,
    city                VARCHAR(80)     NULL,
    region              VARCHAR(30)     NULL,

    -- Channel
    channel             VARCHAR(30)     NULL,

    -- Customer — anonymised
    customer_hash       VARCHAR(64)     NULL COMMENT 'SHA-256(customer_id) — one-way, no reverse',
    customer_tier       VARCHAR(20)     NULL COMMENT 'GOLD | SILVER | STANDARD | GUEST',

    -- Financials
    subtotal_amount     DECIMAL(12,2)   NULL,
    tax_amount          DECIMAL(10,2)   NULL,
    discount_amount     DECIMAL(10,2)   NULL,
    total_amount        DECIMAL(12,2)   NULL,
    currency_code       VARCHAR(5)      NULL,
    payment_method      VARCHAR(30)     NULL,

    -- Items (sanitised — no personalisation data)
    item_count          INT             NULL,
    item_skus_csv       VARCHAR(500)    NULL COMMENT 'Comma-separated SKU list only',

    -- Timing
    sale_date           DATE            NOT NULL COMMENT 'Partition-friendly date column',
    order_placed_at     DATETIME(3)     NULL,
    order_delivered_at  DATETIME(3)     NULL,
    fulfilment_secs     BIGINT          NULL COMMENT 'order_delivered_at - order_placed_at in seconds',

    -- Status
    order_status        VARCHAR(30)     NULL COMMENT 'DELIVERED | CANCELLED | REFUNDED',

    created_at          DATETIME(3)     NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    updated_at          DATETIME(3)     NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),

    PRIMARY KEY (id),
    UNIQUE KEY uq_ss_order_id      (order_id),

    INDEX idx_ss_store_id    (store_id),
    INDEX idx_ss_sale_date   (sale_date),
    INDEX idx_ss_region      (region),
    INDEX idx_ss_channel     (channel),
    INDEX idx_ss_country     (country_code),
    INDEX idx_ss_status      (order_status),
    INDEX idx_ss_placed_at   (order_placed_at DESC),

    -- Composite for revenue roll-up queries
    INDEX idx_ss_region_date (region, sale_date),
    INDEX idx_ss_store_date  (store_id, sale_date)

) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci
  COMMENT='PII-stripped order summary. Safe for analytics distribution.';


-- ============================================================
--  TABLE: gb_kitchen_metrics
--  Per-store, per-station, per-day aggregated performance.
--  Computed by KitchenMetricsAggregatorService (async + nightly).
--  No PII.
-- ============================================================
CREATE TABLE IF NOT EXISTS gb_kitchen_metrics (
    id                          BIGINT          NOT NULL AUTO_INCREMENT,

    store_id                    VARCHAR(20)     NOT NULL,
    store_name                  VARCHAR(120)    NULL,
    country_code                VARCHAR(3)      NULL,
    region                      VARCHAR(30)     NULL,

    metric_date                 DATE            NOT NULL,
    station                     VARCHAR(30)     NOT NULL COMMENT 'GRILL | FRYER | ASSEMBLY | DRINKS | PACKAGING',

    -- Volume
    total_orders                INT             NULL,
    total_items                 INT             NULL,

    -- Average timings (seconds)
    avg_wait_time_secs          DOUBLE          NULL COMMENT 'ticket_printed → prep_started',
    avg_prep_time_secs          DOUBLE          NULL COMMENT 'prep_started → ready',
    avg_cook_time_secs          DOUBLE          NULL COMMENT 'cook_started → ready',
    avg_total_fulfilment_secs   DOUBLE          NULL COMMENT 'avg_wait + avg_prep combined',

    -- Percentile timings
    p90_cook_time_secs          DOUBLE          NULL COMMENT '90th percentile cook time',
    p95_fulfilment_secs         DOUBLE          NULL COMMENT '95th percentile total prep time',

    -- SLA (target: ≤ 300 seconds total prep)
    within_sla_count            INT             NULL COMMENT 'Orders completed within 300s',
    sla_pct                     DOUBLE          NULL COMMENT 'within_sla_count / total_orders * 100',

    -- Quality
    remakes_count               INT             NULL DEFAULT 0 COMMENT 'Items re-cooked due to quality failure',
    cancelled_count             INT             NULL DEFAULT 0,

    -- Peak throughput
    peak_hour                   INT             NULL COMMENT 'Hour of day (0-23) with highest order volume',
    peak_hour_orders            INT             NULL,

    created_at                  DATETIME(3)     NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    updated_at                  DATETIME(3)     NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),

    PRIMARY KEY (id),
    UNIQUE KEY uq_km_store_date_station (store_id, metric_date, station),

    INDEX idx_km_region      (region),
    INDEX idx_km_metric_date (metric_date),
    INDEX idx_km_store_date  (store_id, metric_date DESC),
    INDEX idx_km_sla         (sla_pct),

    -- For global SLA roll-up query
    INDEX idx_km_date_sla    (metric_date, sla_pct)

) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci
  COMMENT='Per-store per-station daily kitchen performance aggregations. No PII.';


-- ============================================================
--  VIEWS
-- ============================================================

-- Daily revenue summary across all regions (uses PII-safe table only)
CREATE OR REPLACE VIEW vw_daily_revenue AS
SELECT
    sale_date,
    region,
    country_code,
    channel,
    COUNT(*)                        AS order_count,
    SUM(total_amount)               AS gross_revenue,
    AVG(total_amount)               AS avg_order_value,
    SUM(discount_amount)            AS total_discounts,
    AVG(fulfilment_secs)            AS avg_fulfilment_secs
FROM gb_sales_summary
WHERE order_status = 'DELIVERED'
GROUP BY sale_date, region, country_code, channel;


-- Store-level kitchen SLA summary for the last 30 days
CREATE OR REPLACE VIEW vw_store_sla_30d AS
SELECT
    store_id,
    store_name,
    region,
    COUNT(DISTINCT metric_date)     AS days_measured,
    AVG(sla_pct)                    AS avg_sla_pct,
    MIN(sla_pct)                    AS worst_sla_pct,
    MAX(sla_pct)                    AS best_sla_pct,
    AVG(avg_cook_time_secs)         AS avg_cook_secs,
    AVG(p90_cook_time_secs)         AS avg_p90_cook_secs,
    SUM(total_orders)               AS total_orders,
    SUM(remakes_count)              AS total_remakes
FROM gb_kitchen_metrics
WHERE metric_date >= CURDATE() - INTERVAL 30 DAY
GROUP BY store_id, store_name, region;


-- Unprocessed order events pending summary derivation
CREATE OR REPLACE VIEW vw_pending_summary_events AS
SELECT
    order_id,
    store_id,
    region,
    channel,
    total_amount,
    currency_code,
    event_time,
    received_at,
    TIMESTAMPDIFF(MINUTE, received_at, NOW()) AS age_minutes
FROM gb_order_events
WHERE event_type = 'ORDER_PLACED'
  AND processed  = 0
ORDER BY received_at ASC;