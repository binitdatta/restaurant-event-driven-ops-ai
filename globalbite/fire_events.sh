#!/usr/bin/env bash
# ============================================================
#  GlobalBite Ops Platform — Event Pipeline Test Script
#  Fires a complete order lifecycle through all 6 event APIs:
#    ORDER_PLACED → PAYMENT_ACCEPTED → ORDER_SENT_KITCHEN
#    → ITEM_PREPARED → ITEM_COOKED → ORDER_DELIVERED
#
#  Usage:
#    chmod +x fire_events.sh
#    ./fire_events.sh
#
#  Prerequisites: app running on localhost:7081
# ============================================================

BASE_URL="http://localhost:7081"
DELAY=1   # seconds between calls (reduce to 0 for speed)

# ── Colours ──────────────────────────────────────────────────
GREEN='\033[0;32m'
AMBER='\033[0;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
BOLD='\033[1m'
RESET='\033[0m'

# ── Helper ───────────────────────────────────────────────────
post() {
    local label="$1"
    local endpoint="$2"
    local body="$3"

    echo ""
    echo -e "${AMBER}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
    echo -e "${BOLD}▶  ${label}${RESET}"
    echo -e "${CYAN}   POST ${BASE_URL}${endpoint}${RESET}"

    RESPONSE=$(curl -s -w "\n%{http_code}" \
        -X POST "${BASE_URL}${endpoint}" \
        -H "Content-Type: application/json" \
        -d "${body}")

    HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
    BODY=$(echo "$RESPONSE" | head -n -1)

    if [[ "$HTTP_CODE" == "200" || "$HTTP_CODE" == "202" ]]; then
        echo -e "${GREEN}   ✓  HTTP ${HTTP_CODE}${RESET}"
        echo -e "   ${BODY}" | python3 -m json.tool 2>/dev/null || echo "   ${BODY}"
    else
        echo -e "${RED}   ✗  HTTP ${HTTP_CODE}${RESET}"
        echo "   ${BODY}"
    fi

    sleep "$DELAY"
}

# ════════════════════════════════════════════════════════════
#  ORDER 1 — Chicago POS, Gold loyalty customer, USD
# ════════════════════════════════════════════════════════════
echo ""
echo -e "${BOLD}${AMBER}╔══════════════════════════════════════════════════════╗${RESET}"
echo -e "${BOLD}${AMBER}║   GlobalBite Event Pipeline Test                     ║${RESET}"
echo -e "${BOLD}${AMBER}╚══════════════════════════════════════════════════════╝${RESET}"
echo -e "${CYAN}  Firing Order 1: Chicago POS | USD | Gold customer${RESET}"

TS_PLACED="$(date -u +%Y-%m-%dT%H:%M:%SZ)"

post "1/6  ORDER_PLACED — Chicago POS" \
    "/api/events/order-placed" \
    '{
      "orderId":         "TEST-ORD-001",
      "correlationId":   "COR-TEST-001",
      "storeId":         "US-CHI-042",
      "storeName":       "GlobalBite Chicago River North",
      "countryCode":     "USA",
      "city":            "Chicago",
      "region":          "US_CENTRAL",
      "channel":         "POS",
      "posTerminalId":   "POS-LANE-03",
      "customerId":      "LOYALTY-TEST-9988",
      "customerName":    "Alice Testington",
      "customerEmail":   "alice.t@testmail.com",
      "customerPhone":   "+1 312 555 0199",
      "subtotalAmount":  18.48,
      "taxAmount":       1.66,
      "discountAmount":  0.00,
      "totalAmount":     20.14,
      "currencyCode":    "USD",
      "itemCount":       3,
      "itemsJson":       "[{\"sku\":\"GB-BURGER-DBL\",\"qty\":1,\"unit_price\":8.49},{\"sku\":\"GB-FRIES-LG\",\"qty\":1,\"unit_price\":4.00},{\"sku\":\"GB-SODA-LG\",\"qty\":1,\"unit_price\":2.99}]",
      "eventTime":       "'"$TS_PLACED"'"
    }'

post "2/6  PAYMENT_ACCEPTED — Card payment" \
    "/api/events/payment-accepted" \
    '{
      "orderId":          "TEST-ORD-001",
      "correlationId":    "COR-TEST-001",
      "storeId":          "US-CHI-042",
      "region":           "US_CENTRAL",
      "paymentMethod":    "CARD",
      "paymentReference": "TXN-TEST-CC-00001",
      "totalAmount":      20.14,
      "currencyCode":     "USD",
      "eventTime":        "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'"
    }'

post "3/6  ORDER_SENT_TO_KITCHEN — Grill station" \
    "/api/events/order-sent-kitchen" \
    '{
      "orderId":          "TEST-ORD-001",
      "kitchenTicketId":  "KT-TEST-001",
      "storeId":          "US-CHI-042",
      "region":           "US_CENTRAL",
      "station":          "GRILL",
      "itemSku":          "GB-BURGER-DBL",
      "itemName":         "Double Burger",
      "quantity":         1,
      "ticketPrintedAt":  "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'",
      "eventTime":        "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'"
    }'

sleep 2  # simulate prep delay

post "4/6  ITEM_BEING_PREPARED — Cook starts" \
    "/api/events/item-prepared" \
    '{
      "orderId":          "TEST-ORD-001",
      "kitchenTicketId":  "KT-TEST-001",
      "storeId":          "US-CHI-042",
      "region":           "US_CENTRAL",
      "station":          "GRILL",
      "staffId":          "STAFF-CHI-07",
      "itemSku":          "GB-BURGER-DBL",
      "quantity":         1,
      "prepStartedAt":    "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'",
      "eventTime":        "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'"
    }'

sleep 3  # simulate cook time

post "5/6  ITEM_COOKED — Item ready (triggers kitchen metrics)" \
    "/api/events/item-cooked" \
    '{
      "orderId":          "TEST-ORD-001",
      "kitchenTicketId":  "KT-TEST-001",
      "storeId":          "US-CHI-042",
      "region":           "US_CENTRAL",
      "station":          "GRILL",
      "staffId":          "STAFF-CHI-07",
      "itemSku":          "GB-BURGER-DBL",
      "quantity":         1,
      "cookStartedAt":    "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'",
      "readyAt":          "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'",
      "eventTime":        "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'"
    }'

sleep 1

post "6/6  ORDER_DELIVERED — Triggers PII strip + sales summary" \
    "/api/events/order-delivered" \
    '{
      "orderId":          "TEST-ORD-001",
      "correlationId":    "COR-TEST-001",
      "storeId":          "US-CHI-042",
      "region":           "US_CENTRAL",
      "channel":          "POS",
      "deliveredAt":      "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'",
      "eventTime":        "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'"
    }'


# ════════════════════════════════════════════════════════════
#  ORDER 2 — Dubai Mall Kiosk, Talabat partner, AED
# ════════════════════════════════════════════════════════════
echo ""
echo -e "${CYAN}  Firing Order 2: Dubai Kiosk | AED | Talabat partner${RESET}"

post "1/6  ORDER_PLACED — Dubai Kiosk" \
    "/api/events/order-placed" \
    '{
      "orderId":         "TEST-ORD-002",
      "correlationId":   "COR-TEST-002",
      "storeId":         "AE-DXB-029",
      "storeName":       "GlobalBite Dubai Mall",
      "countryCode":     "ARE",
      "city":            "Dubai",
      "region":          "MIDDLE_EAST_GULF",
      "channel":         "PARTNER_TALABAT",
      "partnerOrderRef": "TAL-TEST-88001",
      "customerId":      "LOYALTY-ME-5512",
      "customerName":    "Omar Al-Farsi",
      "customerEmail":   "omar.alfarsi@email.ae",
      "customerPhone":   "+971 50 555 8822",
      "subtotalAmount":  44.00,
      "taxAmount":       0.00,
      "discountAmount":  5.00,
      "totalAmount":     39.00,
      "currencyCode":    "AED",
      "itemCount":       2,
      "itemsJson":       "[{\"sku\":\"GB-BURGER-DBL\",\"qty\":2,\"unit_price\":16.00},{\"sku\":\"GB-FRIES-LG\",\"qty\":2,\"unit_price\":6.00}]",
      "eventTime":       "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'"
    }'

post "2/6  PAYMENT_ACCEPTED — Partner payment" \
    "/api/events/payment-accepted" \
    '{
      "orderId":          "TEST-ORD-002",
      "storeId":          "AE-DXB-029",
      "region":           "MIDDLE_EAST_GULF",
      "paymentMethod":    "PARTNER",
      "paymentReference": "TAL-PAY-TEST-88001",
      "totalAmount":      39.00,
      "currencyCode":     "AED",
      "eventTime":        "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'"
    }'

post "3/6  ORDER_SENT_TO_KITCHEN — Fryer station" \
    "/api/events/order-sent-kitchen" \
    '{
      "orderId":          "TEST-ORD-002",
      "kitchenTicketId":  "KT-TEST-002",
      "storeId":          "AE-DXB-029",
      "region":           "MIDDLE_EAST_GULF",
      "station":          "FRYER",
      "itemSku":          "GB-FRIES-LG",
      "itemName":         "Large Fries",
      "quantity":         2,
      "ticketPrintedAt":  "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'",
      "eventTime":        "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'"
    }'

sleep 2

post "4/6  ITEM_BEING_PREPARED — Fryer" \
    "/api/events/item-prepared" \
    '{
      "orderId":          "TEST-ORD-002",
      "kitchenTicketId":  "KT-TEST-002",
      "storeId":          "AE-DXB-029",
      "region":           "MIDDLE_EAST_GULF",
      "station":          "FRYER",
      "staffId":          "STAFF-DXB-03",
      "itemSku":          "GB-FRIES-LG",
      "quantity":         2,
      "prepStartedAt":    "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'",
      "eventTime":        "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'"
    }'

sleep 3

post "5/6  ITEM_COOKED — Ready" \
    "/api/events/item-cooked" \
    '{
      "orderId":          "TEST-ORD-002",
      "kitchenTicketId":  "KT-TEST-002",
      "storeId":          "AE-DXB-029",
      "region":           "MIDDLE_EAST_GULF",
      "station":          "FRYER",
      "staffId":          "STAFF-DXB-03",
      "itemSku":          "GB-FRIES-LG",
      "quantity":         2,
      "cookStartedAt":    "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'",
      "readyAt":          "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'",
      "eventTime":        "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'"
    }'

post "6/6  ORDER_DELIVERED — Dubai delivery complete" \
    "/api/events/order-delivered" \
    '{
      "orderId":          "TEST-ORD-002",
      "storeId":          "AE-DXB-029",
      "region":           "MIDDLE_EAST_GULF",
      "channel":          "PARTNER_TALABAT",
      "partnerOrderRef":  "TAL-TEST-88001",
      "deliveredAt":      "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'",
      "eventTime":        "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'"
    }'


# ════════════════════════════════════════════════════════════
#  ORDER 3 — London Mobile App, Assembly station, GBP
# ════════════════════════════════════════════════════════════
echo ""
echo -e "${CYAN}  Firing Order 3: London Mobile App | GBP | Assembly${RESET}"

post "1/6  ORDER_PLACED — London Mobile App" \
    "/api/events/order-placed" \
    '{
      "orderId":         "TEST-ORD-003",
      "correlationId":   "COR-TEST-003",
      "storeId":         "GB-LON-022",
      "storeName":       "GlobalBite London Oxford Street",
      "countryCode":     "GBR",
      "city":            "London",
      "region":          "EUROPE_WEST",
      "channel":         "MOBILE_APP",
      "customerId":      "LOYALTY-EU-7711",
      "customerName":    "Sophie Clarke",
      "customerEmail":   "sophie.c@outlook.com",
      "customerPhone":   "+44 20 7946 0112",
      "deliveryAddress": "22 Baker St, London W1U 3BW",
      "subtotalAmount":  14.75,
      "taxAmount":       0.00,
      "discountAmount":  2.00,
      "totalAmount":     12.75,
      "currencyCode":    "GBP",
      "itemCount":       2,
      "itemsJson":       "[{\"sku\":\"GB-CHICKEN-WRAP\",\"qty\":1,\"unit_price\":9.75},{\"sku\":\"GB-SODA-MD\",\"qty\":1,\"unit_price\":5.00}]",
      "eventTime":       "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'"
    }'

post "2/6  PAYMENT_ACCEPTED — Apple Pay" \
    "/api/events/payment-accepted" \
    '{
      "orderId":          "TEST-ORD-003",
      "storeId":          "GB-LON-022",
      "region":           "EUROPE_WEST",
      "paymentMethod":    "MOBILE_PAY",
      "paymentReference": "APPLE-PAY-TEST-44001",
      "totalAmount":      12.75,
      "currencyCode":     "GBP",
      "eventTime":        "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'"
    }'

post "3/6  ORDER_SENT_TO_KITCHEN — Assembly station" \
    "/api/events/order-sent-kitchen" \
    '{
      "orderId":          "TEST-ORD-003",
      "kitchenTicketId":  "KT-TEST-003",
      "storeId":          "GB-LON-022",
      "region":           "EUROPE_WEST",
      "station":          "ASSEMBLY",
      "itemSku":          "GB-CHICKEN-WRAP",
      "itemName":         "Crispy Chicken Wrap",
      "quantity":         1,
      "ticketPrintedAt":  "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'",
      "eventTime":        "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'"
    }'

sleep 2

post "4/6  ITEM_BEING_PREPARED — Assembly" \
    "/api/events/item-prepared" \
    '{
      "orderId":          "TEST-ORD-003",
      "kitchenTicketId":  "KT-TEST-003",
      "storeId":          "GB-LON-022",
      "region":           "EUROPE_WEST",
      "station":          "ASSEMBLY",
      "staffId":          "STAFF-LON-09",
      "itemSku":          "GB-CHICKEN-WRAP",
      "quantity":         1,
      "prepStartedAt":    "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'",
      "eventTime":        "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'"
    }'

sleep 2

post "5/6  ITEM_COOKED — Wrap ready" \
    "/api/events/item-cooked" \
    '{
      "orderId":          "TEST-ORD-003",
      "kitchenTicketId":  "KT-TEST-003",
      "storeId":          "GB-LON-022",
      "region":           "EUROPE_WEST",
      "station":          "ASSEMBLY",
      "staffId":          "STAFF-LON-09",
      "itemSku":          "GB-CHICKEN-WRAP",
      "quantity":         1,
      "cookStartedAt":    "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'",
      "readyAt":          "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'",
      "eventTime":        "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'"
    }'

post "6/6  ORDER_DELIVERED — London delivery complete" \
    "/api/events/order-delivered" \
    '{
      "orderId":          "TEST-ORD-003",
      "storeId":          "GB-LON-022",
      "region":           "EUROPE_WEST",
      "channel":          "MOBILE_APP",
      "deliveredAt":      "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'",
      "eventTime":        "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'"
    }'


# ════════════════════════════════════════════════════════════
#  ORDER 4 — Sydney Kiosk, Drinks station, AUD
# ════════════════════════════════════════════════════════════
echo ""
echo -e "${CYAN}  Firing Order 4: Sydney Kiosk | AUD | Drinks station${RESET}"

post "1/6  ORDER_PLACED — Sydney Kiosk" \
    "/api/events/order-placed" \
    '{
      "orderId":         "TEST-ORD-004",
      "storeId":         "AU-SYD-018",
      "storeName":       "GlobalBite Sydney CBD",
      "countryCode":     "AUS",
      "city":            "Sydney",
      "region":          "AUSTRALIA_PACIFIC",
      "channel":         "KIOSK",
      "kioskId":         "KIOSK-02",
      "customerId":      "LOYALTY-AU-3301",
      "customerName":    "Ethan Nguyen",
      "customerEmail":   "ethan.ng@gmail.com",
      "customerPhone":   "+61 2 9555 0334",
      "subtotalAmount":  8.90,
      "taxAmount":       0.81,
      "discountAmount":  0.00,
      "totalAmount":     9.71,
      "currencyCode":    "AUD",
      "itemCount":       2,
      "itemsJson":       "[{\"sku\":\"GB-SHAKE-CHOC\",\"qty\":1,\"unit_price\":5.90},{\"sku\":\"GB-SODA-LG\",\"qty\":1,\"unit_price\":3.00}]",
      "eventTime":       "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'"
    }'

post "2/6  PAYMENT_ACCEPTED — Card" \
    "/api/events/payment-accepted" \
    '{
      "orderId":          "TEST-ORD-004",
      "storeId":          "AU-SYD-018",
      "region":           "AUSTRALIA_PACIFIC",
      "paymentMethod":    "CARD",
      "paymentReference": "TXN-AUD-TEST-61001",
      "totalAmount":      9.71,
      "currencyCode":     "AUD",
      "eventTime":        "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'"
    }'

post "3/6  ORDER_SENT_TO_KITCHEN — Drinks station" \
    "/api/events/order-sent-kitchen" \
    '{
      "orderId":          "TEST-ORD-004",
      "kitchenTicketId":  "KT-TEST-004",
      "storeId":          "AU-SYD-018",
      "region":           "AUSTRALIA_PACIFIC",
      "station":          "DRINKS",
      "itemSku":          "GB-SHAKE-CHOC",
      "itemName":         "Chocolate Shake",
      "quantity":         1,
      "ticketPrintedAt":  "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'",
      "eventTime":        "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'"
    }'

sleep 1

post "4/6  ITEM_BEING_PREPARED — Drinks" \
    "/api/events/item-prepared" \
    '{
      "orderId":          "TEST-ORD-004",
      "kitchenTicketId":  "KT-TEST-004",
      "storeId":          "AU-SYD-018",
      "region":           "AUSTRALIA_PACIFIC",
      "station":          "DRINKS",
      "staffId":          "STAFF-SYD-02",
      "itemSku":          "GB-SHAKE-CHOC",
      "quantity":         1,
      "prepStartedAt":    "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'",
      "eventTime":        "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'"
    }'

sleep 1

post "5/6  ITEM_COOKED — Shake ready" \
    "/api/events/item-cooked" \
    '{
      "orderId":          "TEST-ORD-004",
      "kitchenTicketId":  "KT-TEST-004",
      "storeId":          "AU-SYD-018",
      "region":           "AUSTRALIA_PACIFIC",
      "station":          "DRINKS",
      "staffId":          "STAFF-SYD-02",
      "itemSku":          "GB-SHAKE-CHOC",
      "quantity":         1,
      "cookStartedAt":    "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'",
      "readyAt":          "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'",
      "eventTime":        "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'"
    }'

post "6/6  ORDER_DELIVERED — Sydney pickup complete" \
    "/api/events/order-delivered" \
    '{
      "orderId":          "TEST-ORD-004",
      "storeId":          "AU-SYD-018",
      "region":           "AUSTRALIA_PACIFIC",
      "channel":          "KIOSK",
      "deliveredAt":      "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'",
      "eventTime":        "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'"
    }'


# ════════════════════════════════════════════════════════════
#  ORDER 5 — Nairobi Online, Packaging station, KES
# ════════════════════════════════════════════════════════════
echo ""
echo -e "${CYAN}  Firing Order 5: Nairobi Online | KES | Packaging${RESET}"

post "1/6  ORDER_PLACED — Nairobi Online" \
    "/api/events/order-placed" \
    '{
      "orderId":         "TEST-ORD-005",
      "storeId":         "KE-NBI-006",
      "storeName":       "GlobalBite Nairobi Westgate",
      "countryCode":     "KEN",
      "city":            "Nairobi",
      "region":          "AFRICA_EAST",
      "channel":         "ONLINE",
      "customerId":      "LOYALTY-AF-8812",
      "customerName":    "Amina Hassan",
      "customerEmail":   "amina.h@safaricom.co.ke",
      "customerPhone":   "+254 722 555 001",
      "deliveryAddress": "Westgate Shopping Mall, Westlands, Nairobi",
      "subtotalAmount":  1450.00,
      "taxAmount":       0.00,
      "discountAmount":  150.00,
      "totalAmount":     1300.00,
      "currencyCode":    "KES",
      "itemCount":       3,
      "itemsJson":       "[{\"sku\":\"GB-BURGER-SGL\",\"qty\":2,\"unit_price\":580.00},{\"sku\":\"GB-SODA-MD\",\"qty\":1,\"unit_price\":290.00}]",
      "eventTime":       "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'"
    }'

post "2/6  PAYMENT_ACCEPTED — M-Pesa" \
    "/api/events/payment-accepted" \
    '{
      "orderId":          "TEST-ORD-005",
      "storeId":          "KE-NBI-006",
      "region":           "AFRICA_EAST",
      "paymentMethod":    "MOBILE_PAY",
      "paymentReference": "MPESA-TEST-254001",
      "totalAmount":      1300.00,
      "currencyCode":     "KES",
      "eventTime":        "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'"
    }'

post "3/6  ORDER_SENT_TO_KITCHEN — Packaging" \
    "/api/events/order-sent-kitchen" \
    '{
      "orderId":          "TEST-ORD-005",
      "kitchenTicketId":  "KT-TEST-005",
      "storeId":          "KE-NBI-006",
      "region":           "AFRICA_EAST",
      "station":          "PACKAGING",
      "itemSku":          "GB-BURGER-SGL",
      "itemName":         "Single Burger",
      "quantity":         2,
      "ticketPrintedAt":  "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'",
      "eventTime":        "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'"
    }'

sleep 2

post "4/6  ITEM_BEING_PREPARED — Packaging" \
    "/api/events/item-prepared" \
    '{
      "orderId":          "TEST-ORD-005",
      "kitchenTicketId":  "KT-TEST-005",
      "storeId":          "KE-NBI-006",
      "region":           "AFRICA_EAST",
      "station":          "PACKAGING",
      "staffId":          "STAFF-NBI-04",
      "itemSku":          "GB-BURGER-SGL",
      "quantity":         2,
      "prepStartedAt":    "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'",
      "eventTime":        "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'"
    }'

sleep 2

post "5/6  ITEM_COOKED — Packaged and ready" \
    "/api/events/item-cooked" \
    '{
      "orderId":          "TEST-ORD-005",
      "kitchenTicketId":  "KT-TEST-005",
      "storeId":          "KE-NBI-006",
      "region":           "AFRICA_EAST",
      "station":          "PACKAGING",
      "staffId":          "STAFF-NBI-04",
      "itemSku":          "GB-BURGER-SGL",
      "quantity":         2,
      "cookStartedAt":    "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'",
      "readyAt":          "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'",
      "eventTime":        "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'"
    }'

post "6/6  ORDER_DELIVERED — Nairobi delivery complete" \
    "/api/events/order-delivered" \
    '{
      "orderId":          "TEST-ORD-005",
      "storeId":          "KE-NBI-006",
      "region":           "AFRICA_EAST",
      "channel":          "ONLINE",
      "deliveredAt":      "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'",
      "eventTime":        "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'"
    }'


# ════════════════════════════════════════════════════════════
#  VERIFICATION QUERIES
# ════════════════════════════════════════════════════════════
echo ""
echo -e "${AMBER}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
echo -e "${BOLD}  Verifying pipeline results via query APIs...${RESET}"
echo ""

echo -e "${CYAN}▶  Dashboard KPIs${RESET}"
curl -s "${BASE_URL}/api/dashboard/metrics" | python3 -m json.tool 2>/dev/null

echo ""
echo -e "${CYAN}▶  Latest Sales Summary records (first 5)${RESET}"
curl -s "${BASE_URL}/api/sales/summary?page=0&size=5" | python3 -m json.tool 2>/dev/null

echo ""
echo -e "${CYAN}▶  Latest Kitchen Events (first 5)${RESET}"
curl -s "${BASE_URL}/api/events/kitchen?page=0&size=5" | python3 -m json.tool 2>/dev/null

echo ""
echo -e "${AMBER}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
echo -e "${GREEN}${BOLD}  ✓  All events fired!${RESET}"
echo ""
echo -e "  Check the UIs to confirm data has flowed through:"
echo -e "  ${CYAN}http://localhost:7081/home${RESET}              Dashboard KPIs"
echo -e "  ${CYAN}http://localhost:7081/sales/summary${RESET}     PII-stripped sales (5 new rows)"
echo -e "  ${CYAN}http://localhost:7081/sales/pii${RESET}         Full PII order events"
echo -e "  ${CYAN}http://localhost:7081/kitchen/events${RESET}    Raw kitchen events"
echo -e "  ${CYAN}http://localhost:7081/kitchen/metrics${RESET}   Aggregated metrics"
echo -e "  ${CYAN}http://localhost:15672${RESET}                  RabbitMQ Management UI"
echo ""