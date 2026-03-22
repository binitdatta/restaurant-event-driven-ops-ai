"""
db_service.py — Read-only SQLAlchemy access to globalbite_ops MySQL database.
Flask reads directly from MySQL; Spring Boot handles all writes.
"""
import os
from sqlalchemy import create_engine, text
from sqlalchemy.pool import QueuePool
from dotenv import load_dotenv

load_dotenv()


def _build_url() -> str:
    host = os.getenv("DB_HOST", "localhost")
    port = os.getenv("DB_PORT", "3306")
    name = os.getenv("DB_NAME", "globalbite_ops")
    user = os.getenv("DB_USER", "root")
    pwd  = os.getenv("DB_PASSWORD", "root")
    return f"mysql+pymysql://{user}:{pwd}@{host}:{port}/{name}?charset=utf8mb4"


_engine = create_engine(
    _build_url(),
    poolclass=QueuePool,
    pool_size=5,
    max_overflow=10,
    pool_pre_ping=True,
    echo=False,
)


# ── Schema snapshot exposed to the LLM ──────────────────────
SCHEMA_CONTEXT = """
You have READ-ONLY access to the globalbite_ops MySQL database for a global restaurant chain
with 26,000+ locations across US, Europe, Australia, Middle East, and Africa.

TABLES:

1. gb_order_events  — Raw order lifecycle events (contains PII — customer_name, customer_email, customer_phone, delivery_address)
   Columns: id, order_id, correlation_id, event_type, store_id, store_name, country_code, city,
            region, channel, pos_terminal_id, kiosk_id, partner_order_ref,
            customer_id, customer_name, customer_email, customer_phone, delivery_address,
            subtotal_amount, tax_amount, discount_amount, total_amount, currency_code,
            payment_method, payment_reference, item_count, items_json,
            event_time DATETIME, received_at DATETIME, processed TINYINT(1)

2. gb_kitchen_events  — Station-level kitchen events (NO PII)
   Columns: id, order_id, kitchen_ticket_id, store_id, region, event_type, station,
            staff_id, item_sku, item_name, quantity,
            ticket_printed_at, prep_started_at, cook_started_at, ready_at, delivered_at,
            wait_time_secs, total_prep_secs, cook_time_secs,
            event_time DATETIME, received_at DATETIME, processed TINYINT(1)

3. gb_sales_summary  — PII-stripped sales (safe for analytics)
   Columns: id, order_id, store_id, store_name, country_code, city, region, channel,
            customer_hash, customer_tier (GOLD/SILVER/STANDARD/GUEST),
            subtotal_amount, tax_amount, discount_amount, total_amount, currency_code,
            payment_method, item_count, item_skus_csv,
            sale_date DATE, order_placed_at DATETIME, order_delivered_at DATETIME,
            fulfilment_secs, order_status (DELIVERED/CANCELLED/REFUNDED),
            created_at, updated_at

4. gb_kitchen_metrics  — Per-store per-station per-day aggregations (NO PII)
   Columns: id, store_id, store_name, country_code, region, metric_date DATE, station,
            total_orders, total_items,
            avg_wait_time_secs, avg_prep_time_secs, avg_cook_time_secs, avg_total_fulfilment_secs,
            p90_cook_time_secs, p95_fulfilment_secs,
            within_sla_count, sla_pct, remakes_count, cancelled_count,
            peak_hour INT, peak_hour_orders, created_at, updated_at

ENUM VALUES:
- region: US_EAST, US_WEST, US_CENTRAL, US_SOUTH, EUROPE_WEST, EUROPE_EAST, EUROPE_NORTH,
          EUROPE_SOUTH, AUSTRALIA_PACIFIC, MIDDLE_EAST_GULF, MIDDLE_EAST_LEVANT,
          AFRICA_NORTH, AFRICA_WEST, AFRICA_EAST, AFRICA_SOUTH, ASIA_SOUTHEAST, ASIA_EAST, LATIN_AMERICA
- channel: POS, KIOSK, MOBILE_APP, ONLINE, PARTNER_DOORDASH, PARTNER_UBEREATS,
           PARTNER_DELIVEROO, PARTNER_TALABAT, PARTNER_ZOMATO, PARTNER_OTHER
- event_type: ORDER_PLACED, PAYMENT_ACCEPTED, PAYMENT_DECLINED, ORDER_SENT_TO_KITCHEN,
              ITEM_BEING_PREPARED, ITEM_COOKED, ORDER_READY_FOR_PICKUP, ORDER_DELIVERED,
              ORDER_CANCELLED, PARTIAL_REFUND, FULL_REFUND
- station: GRILL, FRYER, ASSEMBLY, DRINKS, PACKAGING
- customer_tier: GOLD, SILVER, STANDARD, GUEST
- order_status: DELIVERED, CANCELLED, REFUNDED

GEOGRAPHIC MAPPING (use in WHERE clauses):
- "US" or "United States" → region IN ('US_EAST','US_WEST','US_CENTRAL','US_SOUTH')
- "Europe" → region IN ('EUROPE_WEST','EUROPE_EAST','EUROPE_NORTH','EUROPE_SOUTH')
- "Middle East" → region IN ('MIDDLE_EAST_GULF','MIDDLE_EAST_LEVANT')
- "Africa" → region IN ('AFRICA_NORTH','AFRICA_WEST','AFRICA_EAST','AFRICA_SOUTH')
- "Australia" or "APAC" → region = 'AUSTRALIA_PACIFIC'
- "Asia" → region IN ('ASIA_SOUTHEAST','ASIA_EAST')
- Specific city names → use city = '<city>' on gb_sales_summary or gb_order_events
- Specific country → use country_code (ISO: USA, GBR, FRA, DEU, AUS, ARE, SAU, ZAF, NGA, KEN, SGP, etc.)

IMPORTANT RULES:
- Always use LIMIT (max 200 rows unless asked for summary/aggregation)
- For PII questions (customer names, emails, phones) query gb_order_events only
- For revenue/sales analytics use gb_sales_summary (no PII)
- For kitchen performance use gb_kitchen_metrics or gb_kitchen_events
- Prefer gb_sales_summary over gb_order_events for financial aggregations
- Use DATE(event_time) or sale_date for date filtering
- sla_pct is already a percentage (e.g. 95.5 means 95.5%)
- fulfilment_secs is in seconds (divide by 60 for minutes)
- Always alias aggregate columns for clarity
"""


def run_query(sql: str, params: dict = None) -> tuple[list[dict], list[str]]:
    """Execute a SELECT query and return (rows, columns)."""
    with _engine.connect() as conn:
        result = conn.execute(text(sql), params or {})
        cols = list(result.keys())
        rows = [dict(zip(cols, row)) for row in result.fetchall()]
    return rows, cols


def health_check() -> bool:
    """Ping the database."""
    try:
        with _engine.connect() as conn:
            conn.execute(text("SELECT 1"))
        return True
    except Exception:
        return False
