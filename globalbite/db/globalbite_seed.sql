-- ============================================================
--  GlobalBite Ops Platform — Seed / Demo Data
--  Run AFTER globalbite_schema.sql
--  Covers: US, Europe, Australia, Middle East, Africa
--  Channels: POS, Kiosk, Mobile, Online, all delivery partners
--  Provides enough rows to exercise all UI views and API filters
-- ============================================================

USE globalbite_ops;

-- Disable FK checks temporarily for clean seed ordering
SET FOREIGN_KEY_CHECKS = 0;

TRUNCATE TABLE gb_kitchen_metrics;
TRUNCATE TABLE gb_sales_summary;
TRUNCATE TABLE gb_kitchen_events;
TRUNCATE TABLE gb_order_events;

SET FOREIGN_KEY_CHECKS = 1;

-- ============================================================
--  gb_order_events  (56 rows — mix of all event types,
--  regions, channels, statuses; includes realistic PII values)
-- ============================================================
INSERT INTO gb_order_events (
    order_id, correlation_id, event_type,
    store_id, store_name, country_code, city, region,
    channel, pos_terminal_id, kiosk_id, partner_order_ref,
    customer_id, customer_name, customer_email, customer_phone, delivery_address,
    subtotal_amount, tax_amount, discount_amount, total_amount,
    currency_code, payment_method, payment_reference,
    item_count, items_json,
    event_time, processed
) VALUES

-- ── United States ───────────────────────────────────────────────────
('ORD-US-001', 'COR-US-001', 'ORDER_PLACED',
 'US-CHI-042', 'GlobalBite Chicago River North', 'USA', 'Chicago', 'US_CENTRAL',
 'POS', 'POS-LANE-03', NULL, NULL,
 'LOYALTY-8823847', 'Jane Smith', 'jane.smith@example.com', '+1 312 555 0187', NULL,
 12.49, 1.12, 0.00, 13.61, 'USD', 'CARD', 'TXN-CC-88472001',
 2, '[{"sku":"GB-BURGER-DBL","name":"Double Burger","qty":1,"unit_price":8.49},{"sku":"GB-FRIES-LG","name":"Large Fries","qty":1,"unit_price":4.00}]',
 '2024-03-15 12:30:00', 1),

('ORD-US-001', 'COR-US-001', 'ORDER_DELIVERED',
 'US-CHI-042', 'GlobalBite Chicago River North', 'USA', 'Chicago', 'US_CENTRAL',
 'POS', 'POS-LANE-03', NULL, NULL,
 NULL, NULL, NULL, NULL, NULL,
 NULL, NULL, NULL, 13.61, 'USD', 'CARD', NULL,
 NULL, NULL,
 '2024-03-15 12:34:45', 1),

('ORD-US-002', 'COR-US-002', 'ORDER_PLACED',
 'US-NYC-015', 'GlobalBite New York Times Square', 'USA', 'New York', 'US_EAST',
 'KIOSK', NULL, 'KIOSK-04', NULL,
 'LOYALTY-4471023', 'Marcus Johnson', 'marcus.j@email.net', '+1 646 555 0294', NULL,
 9.99, 0.90, 1.50, 9.39, 'USD', 'MOBILE_PAY', 'APPLE-PAY-99102',
 1, '[{"sku":"GB-CHICKEN-WRAP","name":"Crispy Chicken Wrap","qty":1,"unit_price":9.99}]',
 '2024-03-15 13:15:00', 1),

('ORD-US-002', 'COR-US-002', 'ORDER_DELIVERED',
 'US-NYC-015', 'GlobalBite New York Times Square', 'USA', 'New York', 'US_EAST',
 'KIOSK', NULL, 'KIOSK-04', NULL,
 NULL, NULL, NULL, NULL, NULL,
 NULL, NULL, NULL, 9.39, 'USD', 'MOBILE_PAY', NULL,
 NULL, NULL,
 '2024-03-15 13:19:10', 1),

('ORD-US-003', 'COR-US-003', 'ORDER_PLACED',
 'US-LAX-007', 'GlobalBite Los Angeles Hollywood', 'USA', 'Los Angeles', 'US_WEST',
 'MOBILE_APP', NULL, NULL, NULL,
 'LOYALTY-2209134', 'Sofia Martinez', 'sofia.m@gmail.com', '+1 323 555 0811', '6255 Sunset Blvd, Los Angeles, CA 90028',
 24.97, 2.25, 0.00, 27.22, 'USD', 'CARD', 'TXN-CC-56629004',
 4, '[{"sku":"GB-BURGER-DBL","qty":2,"unit_price":8.49},{"sku":"GB-SHAKE-CHOC","qty":1,"unit_price":4.99},{"sku":"GB-NUGGETS-10","qty":1,"unit_price":3.00}]',
 '2024-03-15 18:45:00', 1),

('ORD-US-004', 'COR-US-004', 'ORDER_PLACED',
 'US-CHI-042', 'GlobalBite Chicago River North', 'USA', 'Chicago', 'US_CENTRAL',
 'PARTNER_DOORDASH', NULL, NULL, 'DD-78123456',
 'GUEST-SESSION-9981', NULL, NULL, NULL, '233 N Michigan Ave, Chicago, IL 60601',
 18.48, 1.66, 0.00, 20.14, 'USD', 'PARTNER', 'DD-PAYMENT-78123456',
 3, '[{"sku":"GB-BURGER-SGL","qty":1,"unit_price":6.49},{"sku":"GB-FRIES-MD","qty":2,"unit_price":3.00},{"sku":"GB-SODA-LG","qty":2,"unit_price":2.99}]',
 '2024-03-15 19:02:00', 1),

('ORD-US-005', 'COR-US-005', 'ORDER_PLACED',
 'US-HOU-031', 'GlobalBite Houston Downtown', 'USA', 'Houston', 'US_SOUTH',
 'ONLINE', NULL, NULL, NULL,
 'LOYALTY-6634890', 'DeShawn Williams', 'deshawn.w@outlook.com', '+1 713 555 0443', '1200 Main St, Houston, TX 77002',
 15.97, 1.44, 2.00, 15.41, 'USD', 'CARD', 'TXN-CC-71100382',
 3, '[{"sku":"GB-FISH-FILLET","qty":1,"unit_price":7.99},{"sku":"GB-FRIES-LG","qty":1,"unit_price":4.00},{"sku":"GB-SHAKE-VAN","qty":1,"unit_price":3.98}]',
 '2024-03-15 11:20:00', 1),

('ORD-US-006', 'COR-US-006', 'ORDER_PLACED',
 'US-SEA-009', 'GlobalBite Seattle Pike Place', 'USA', 'Seattle', 'US_WEST',
 'PARTNER_UBEREATS', NULL, NULL, 'UE-SEA-00812344',
 'GUEST-SESSION-4421', NULL, NULL, NULL, '94 Pike St, Seattle, WA 98101',
 11.48, 1.03, 0.00, 12.51, 'USD', 'PARTNER', 'UE-PAY-00812344',
 2, '[{"sku":"GB-VEGGIE-WRAP","qty":1,"unit_price":8.49},{"sku":"GB-SODA-MD","qty":1,"unit_price":2.99}]',
 '2024-03-16 12:05:00', 1),

-- ── Europe ─────────────────────────────────────────────────────────
('ORD-EU-001', 'COR-EU-001', 'ORDER_PLACED',
 'GB-LON-022', 'GlobalBite London Oxford Street', 'GBR', 'London', 'EUROPE_WEST',
 'POS', 'POS-LANE-01', NULL, NULL,
 'LOYALTY-EU-3301872', 'Oliver Thompson', 'oliver.t@hotmail.co.uk', '+44 20 7946 0835', NULL,
 9.75, 0.00, 0.00, 9.75, 'GBP', 'CARD', 'TXN-GBP-44219001',
 2, '[{"sku":"GB-BURGER-SGL","qty":1,"unit_price":5.75},{"sku":"GB-FRIES-MD","qty":1,"unit_price":4.00}]',
 '2024-03-15 12:00:00', 1),

('ORD-EU-001', 'COR-EU-001', 'ORDER_DELIVERED',
 'GB-LON-022', 'GlobalBite London Oxford Street', 'GBR', 'London', 'EUROPE_WEST',
 'POS', 'POS-LANE-01', NULL, NULL,
 NULL, NULL, NULL, NULL, NULL,
 NULL, NULL, NULL, 9.75, 'GBP', NULL, NULL,
 NULL, NULL,
 '2024-03-15 12:05:30', 1),

('ORD-EU-002', 'COR-EU-002', 'ORDER_PLACED',
 'FR-PAR-008', 'GlobalBite Paris Champs-Élysées', 'FRA', 'Paris', 'EUROPE_WEST',
 'KIOSK', NULL, 'KIOSK-02', NULL,
 'LOYALTY-EU-8812043', 'Amélie Dupont', 'amelie.dupont@laposte.net', '+33 1 42 68 47 11', NULL,
 11.80, 0.00, 0.00, 11.80, 'EUR', 'CARD', 'TXN-EUR-33891004',
 2, '[{"sku":"GB-ROYALE-CHEESE","qty":1,"unit_price":7.80},{"sku":"GB-FRITES-MD","qty":1,"unit_price":4.00}]',
 '2024-03-15 13:45:00', 1),

('ORD-EU-002', 'COR-EU-002', 'ORDER_DELIVERED',
 'FR-PAR-008', 'GlobalBite Paris Champs-Élysées', 'FRA', 'Paris', 'EUROPE_WEST',
 'KIOSK', NULL, 'KIOSK-02', NULL,
 NULL, NULL, NULL, NULL, NULL,
 NULL, NULL, NULL, 11.80, 'EUR', NULL, NULL,
 NULL, NULL,
 '2024-03-15 13:50:15', 1),

('ORD-EU-003', 'COR-EU-003', 'ORDER_PLACED',
 'DE-BER-011', 'GlobalBite Berlin Mitte', 'DEU', 'Berlin', 'EUROPE_WEST',
 'PARTNER_DELIVEROO', NULL, NULL, 'DEL-BER-99203871',
 'GUEST-SESSION-8812', NULL, NULL, NULL, 'Unter den Linden 1, 10117 Berlin',
 14.90, 0.00, 0.00, 14.90, 'EUR', 'PARTNER', 'DEL-PAY-99203871',
 2, '[{"sku":"GB-BURGER-DBL","qty":1,"unit_price":9.90},{"sku":"GB-FRIES-LG","qty":1,"unit_price":5.00}]',
 '2024-03-15 20:10:00', 1),

('ORD-EU-004', 'COR-EU-004', 'ORDER_PLACED',
 'ES-MAD-006', 'GlobalBite Madrid Gran Vía', 'ESP', 'Madrid', 'EUROPE_SOUTH',
 'MOBILE_APP', NULL, NULL, NULL,
 'LOYALTY-EU-2205541', 'Lucía García', 'lucia.garcia@correo.es', '+34 91 555 0123', 'Gran Vía 28, 28013 Madrid',
 13.50, 0.00, 1.00, 12.50, 'EUR', 'MOBILE_PAY', 'GPAY-ES-443817',
 3, '[{"sku":"GB-BURGER-SGL","qty":2,"unit_price":5.50},{"sku":"GB-SODA-MD","qty":1,"unit_price":2.50}]',
 '2024-03-16 14:30:00', 1),

('ORD-EU-005', 'COR-EU-005', 'ORDER_PLACED',
 'PL-WAW-003', 'GlobalBite Warsaw Old Town', 'POL', 'Warsaw', 'EUROPE_EAST',
 'POS', 'POS-LANE-02', NULL, NULL,
 'LOYALTY-EU-7734120', 'Piotr Kowalski', 'piotr.k@wp.pl', '+48 22 555 0882', NULL,
 32.00, 0.00, 0.00, 32.00, 'PLN', 'CASH', NULL,
 2, '[{"sku":"GB-BURGER-DBL","qty":1,"unit_price":22.00},{"sku":"GB-FRIES-MD","qty":1,"unit_price":10.00}]',
 '2024-03-16 11:55:00', 1),

('ORD-EU-006', 'COR-EU-006', 'ORDER_PLACED',
 'SE-STO-004', 'GlobalBite Stockholm Gamla Stan', 'SWE', 'Stockholm', 'EUROPE_NORTH',
 'ONLINE', NULL, NULL, NULL,
 'LOYALTY-EU-5509341', 'Maja Lindqvist', 'maja.l@telia.com', '+46 8 555 0776', 'Storkyrkobrinken 4, 111 28 Stockholm',
 129.00, 0.00, 0.00, 129.00, 'SEK', 'CARD', 'TXN-SEK-46771003',
 3, '[{"sku":"GB-BURGER-DBL","qty":2,"unit_price":45.00},{"sku":"GB-FRIES-LG","qty":1,"unit_price":39.00}]',
 '2024-03-16 18:20:00', 1),

-- ── Australia ──────────────────────────────────────────────────────
('ORD-AU-001', 'COR-AU-001', 'ORDER_PLACED',
 'AU-SYD-018', 'GlobalBite Sydney CBD', 'AUS', 'Sydney', 'AUSTRALIA_PACIFIC',
 'POS', 'POS-LANE-01', NULL, NULL,
 'LOYALTY-AU-1192034', 'Liam O''Brien', 'liam.obrien@gmail.com', '+61 2 9555 0127', NULL,
 14.90, 1.35, 0.00, 16.25, 'AUD', 'CARD', 'TXN-AUD-61221001',
 2, '[{"sku":"GB-BURGER-DBL","qty":1,"unit_price":10.90},{"sku":"GB-SODA-LG","qty":1,"unit_price":4.00}]',
 '2024-03-15 07:30:00', 1),

('ORD-AU-001', 'COR-AU-001', 'ORDER_DELIVERED',
 'AU-SYD-018', 'GlobalBite Sydney CBD', 'AUS', 'Sydney', 'AUSTRALIA_PACIFIC',
 'POS', NULL, NULL, NULL,
 NULL, NULL, NULL, NULL, NULL,
 NULL, NULL, NULL, 16.25, 'AUD', NULL, NULL,
 NULL, NULL,
 '2024-03-15 07:34:50', 1),

('ORD-AU-002', 'COR-AU-002', 'ORDER_PLACED',
 'AU-MEL-011', 'GlobalBite Melbourne Flinders St', 'AUS', 'Melbourne', 'AUSTRALIA_PACIFIC',
 'PARTNER_UBEREATS', NULL, NULL, 'UE-MEL-00330194',
 'GUEST-SESSION-5512', NULL, NULL, NULL, '173 Flinders St, Melbourne VIC 3000',
 27.80, 2.50, 0.00, 30.30, 'AUD', 'PARTNER', 'UE-PAY-00330194',
 4, '[{"sku":"GB-BURGER-SGL","qty":2,"unit_price":8.90},{"sku":"GB-NUGGETS-10","qty":1,"unit_price":6.00},{"sku":"GB-SHAKE-CHOC","qty":1,"unit_price":4.00}]',
 '2024-03-15 19:15:00', 1),

('ORD-AU-003', 'COR-AU-003', 'ORDER_PLACED',
 'AU-BNE-007', 'GlobalBite Brisbane Queen Street', 'AUS', 'Brisbane', 'AUSTRALIA_PACIFIC',
 'MOBILE_APP', NULL, NULL, NULL,
 'LOYALTY-AU-4403891', 'Charlotte Wilson', 'charlotte.w@bigpond.com', '+61 7 9555 0334', '230 Queen St, Brisbane QLD 4000',
 19.80, 1.78, 3.00, 18.58, 'AUD', 'MOBILE_PAY', 'GPAY-AU-881933',
 3, '[{"sku":"GB-CHICKEN-WRAP","qty":2,"unit_price":8.40},{"sku":"GB-SODA-MD","qty":1,"unit_price":3.00}]',
 '2024-03-16 12:00:00', 1),

-- ── Middle East ────────────────────────────────────────────────────
('ORD-ME-001', 'COR-ME-001', 'ORDER_PLACED',
 'AE-DXB-029', 'GlobalBite Dubai Mall', 'ARE', 'Dubai', 'MIDDLE_EAST_GULF',
 'POS', 'POS-LANE-05', NULL, NULL,
 'LOYALTY-ME-9901234', 'Khalid Al-Mansouri', 'khalid.am@gmail.com', '+971 50 555 9234', NULL,
 44.00, 0.00, 0.00, 44.00, 'AED', 'CARD', 'TXN-AED-97111002',
 3, '[{"sku":"GB-BURGER-DBL","qty":2,"unit_price":16.00},{"sku":"GB-FRIES-LG","qty":2,"unit_price":6.00}]',
 '2024-03-15 13:00:00', 1),

('ORD-ME-001', 'COR-ME-001', 'ORDER_DELIVERED',
 'AE-DXB-029', 'GlobalBite Dubai Mall', 'ARE', 'Dubai', 'MIDDLE_EAST_GULF',
 'POS', NULL, NULL, NULL,
 NULL, NULL, NULL, NULL, NULL,
 NULL, NULL, NULL, 44.00, 'AED', NULL, NULL,
 NULL, NULL,
 '2024-03-15 13:06:20', 1),

('ORD-ME-002', 'COR-ME-002', 'ORDER_PLACED',
 'AE-AUH-007', 'GlobalBite Abu Dhabi Corniche', 'ARE', 'Abu Dhabi', 'MIDDLE_EAST_GULF',
 'PARTNER_TALABAT', NULL, NULL, 'TAL-AUH-8834012',
 'GUEST-SESSION-2219', NULL, NULL, NULL, 'Corniche Road, Abu Dhabi',
 38.00, 0.00, 0.00, 38.00, 'AED', 'PARTNER', 'TAL-PAY-8834012',
 2, '[{"sku":"GB-CHICKEN-WRAP","qty":2,"unit_price":15.00},{"sku":"GB-SODA-LG","qty":2,"unit_price":4.00}]',
 '2024-03-15 21:30:00', 1),

('ORD-ME-003', 'COR-ME-003', 'ORDER_PLACED',
 'SA-RUH-014', 'GlobalBite Riyadh Kingdom Centre', 'SAU', 'Riyadh', 'MIDDLE_EAST_GULF',
 'KIOSK', NULL, 'KIOSK-01', NULL,
 'LOYALTY-ME-3312098', 'Fatima Al-Rasheed', 'fatima.ar@hotmail.com', '+966 50 555 7718', NULL,
 56.25, 0.00, 5.00, 51.25, 'SAR', 'MOBILE_PAY', 'STCPAY-SA-443902',
 4, '[{"sku":"GB-FAMILY-MEAL","qty":1,"unit_price":42.25},{"sku":"GB-SHAKE-CHOC","qty":1,"unit_price":14.00}]',
 '2024-03-15 20:00:00', 1),

('ORD-ME-004', 'COR-ME-004', 'ORDER_PLACED',
 'JO-AMM-005', 'GlobalBite Amman City Centre', 'JOR', 'Amman', 'MIDDLE_EAST_LEVANT',
 'ONLINE', NULL, NULL, NULL,
 'LOYALTY-ME-7723341', 'Omar Haddad', 'omar.haddad@yahoo.com', '+962 6 555 0882', 'King Abdullah II St, Amman 11196',
 8.50, 0.00, 0.00, 8.50, 'JOD', 'CARD', 'TXN-JOD-96200441',
 2, '[{"sku":"GB-BURGER-SGL","qty":1,"unit_price":5.50},{"sku":"GB-FRIES-SM","qty":1,"unit_price":3.00}]',
 '2024-03-16 14:15:00', 1),

-- ── Africa ─────────────────────────────────────────────────────────
('ORD-AF-001', 'COR-AF-001', 'ORDER_PLACED',
 'ZA-JNB-017', 'GlobalBite Johannesburg Sandton', 'ZAF', 'Johannesburg', 'AFRICA_SOUTH',
 'POS', 'POS-LANE-02', NULL, NULL,
 'LOYALTY-AF-4401223', 'Thabo Nkosi', 'thabo.nkosi@gmail.com', '+27 11 555 0423', NULL,
 145.00, 0.00, 0.00, 145.00, 'ZAR', 'CARD', 'TXN-ZAR-27441002',
 3, '[{"sku":"GB-BURGER-DBL","qty":2,"unit_price":55.00},{"sku":"GB-FRIES-LG","qty":1,"unit_price":35.00}]',
 '2024-03-15 13:30:00', 1),

('ORD-AF-001', 'COR-AF-001', 'ORDER_DELIVERED',
 'ZA-JNB-017', 'GlobalBite Johannesburg Sandton', 'ZAF', 'Johannesburg', 'AFRICA_SOUTH',
 'POS', NULL, NULL, NULL,
 NULL, NULL, NULL, NULL, NULL,
 NULL, NULL, NULL, 145.00, 'ZAR', NULL, NULL,
 NULL, NULL,
 '2024-03-15 13:37:10', 1),

('ORD-AF-002', 'COR-AF-002', 'ORDER_PLACED',
 'NG-LAG-008', 'GlobalBite Lagos Victoria Island', 'NGA', 'Lagos', 'AFRICA_WEST',
 'MOBILE_APP', NULL, NULL, NULL,
 'LOYALTY-AF-6612009', 'Chidi Okafor', 'chidi.o@yahoo.com', '+234 801 555 2243', '25 Adeola Hopewell St, Lagos',
 4800.00, 0.00, 500.00, 4300.00, 'NGN', 'CARD', 'TXN-NGN-234811001',
 3, '[{"sku":"GB-BURGER-SGL","qty":2,"unit_price":1800.00},{"sku":"GB-SODA-MD","qty":1,"unit_price":1200.00}]',
 '2024-03-15 16:00:00', 1),

('ORD-AF-003', 'COR-AF-003', 'ORDER_PLACED',
 'EG-CAI-012', 'GlobalBite Cairo City Stars', 'EGY', 'Cairo', 'AFRICA_NORTH',
 'PARTNER_TALABAT', NULL, NULL, 'TAL-CAI-2291003',
 'GUEST-SESSION-8831', NULL, NULL, NULL, 'City Stars Mall, Omar Ibn Al Khattab St, Cairo',
 350.00, 0.00, 0.00, 350.00, 'EGP', 'PARTNER', 'TAL-PAY-2291003',
 2, '[{"sku":"GB-BURGER-DBL","qty":1,"unit_price":220.00},{"sku":"GB-FRIES-LG","qty":1,"unit_price":130.00}]',
 '2024-03-15 17:45:00', 1),

('ORD-AF-004', 'COR-AF-004', 'ORDER_PLACED',
 'KE-NBI-006', 'GlobalBite Nairobi Westgate', 'KEN', 'Nairobi', 'AFRICA_EAST',
 'KIOSK', NULL, 'KIOSK-03', NULL,
 'LOYALTY-AF-3341780', 'Wanjiru Kamau', 'wanjiru.k@gmail.com', '+254 20 555 0991', NULL,
 1200.00, 0.00, 0.00, 1200.00, 'KES', 'MOBILE_PAY', 'MPESA-KE-88012934',
 2, '[{"sku":"GB-CHICKEN-WRAP","qty":1,"unit_price":720.00},{"sku":"GB-SODA-LG","qty":1,"unit_price":480.00}]',
 '2024-03-16 11:30:00', 1),

-- ── Asia ───────────────────────────────────────────────────────────
('ORD-AS-001', 'COR-AS-001', 'ORDER_PLACED',
 'SG-SGP-009', 'GlobalBite Singapore Orchard Road', 'SGP', 'Singapore', 'ASIA_SOUTHEAST',
 'POS', 'POS-LANE-03', NULL, NULL,
 'LOYALTY-AS-1102334', 'Wei Ling Tan', 'weiling.tan@singnet.com.sg', '+65 9555 0447', NULL,
 18.90, 0.00, 0.00, 18.90, 'SGD', 'CARD', 'TXN-SGD-65003441',
 3, '[{"sku":"GB-BURGER-SGL","qty":2,"unit_price":6.95},{"sku":"GB-FRIES-MD","qty":1,"unit_price":5.00}]',
 '2024-03-15 12:45:00', 1),

('ORD-AS-001', 'COR-AS-001', 'ORDER_DELIVERED',
 'SG-SGP-009', 'GlobalBite Singapore Orchard Road', 'SGP', 'Singapore', 'ASIA_SOUTHEAST',
 'POS', NULL, NULL, NULL,
 NULL, NULL, NULL, NULL, NULL,
 NULL, NULL, NULL, 18.90, 'SGD', NULL, NULL,
 NULL, NULL,
 '2024-03-15 12:49:30', 1),

('ORD-AS-002', 'COR-AS-002', 'ORDER_PLACED',
 'MY-KUL-014', 'GlobalBite Kuala Lumpur KLCC', 'MYS', 'Kuala Lumpur', 'ASIA_SOUTHEAST',
 'PARTNER_ZOMATO', NULL, NULL, 'ZOM-KUL-44120983',
 'GUEST-SESSION-7712', NULL, NULL, NULL, 'Petronas Twin Towers, Kuala Lumpur City Centre, 50088',
 32.00, 0.00, 0.00, 32.00, 'MYR', 'PARTNER', 'ZOM-PAY-44120983',
 3, '[{"sku":"GB-BURGER-DBL","qty":1,"unit_price":18.00},{"sku":"GB-FRIES-LG","qty":1,"unit_price":8.00},{"sku":"GB-SODA-LG","qty":1,"unit_price":6.00}]',
 '2024-03-15 20:30:00', 1),

-- ── Cancelled / payment declined orders (edge cases) ───────────────
('ORD-US-099', 'COR-US-099', 'ORDER_PLACED',
 'US-NYC-015', 'GlobalBite New York Times Square', 'USA', 'New York', 'US_EAST',
 'MOBILE_APP', NULL, NULL, NULL,
 'LOYALTY-4471099', 'Rachel Kim', 'rachel.kim@icloud.com', '+1 646 555 0001', '350 5th Ave, New York, NY 10118',
 19.97, 1.80, 0.00, 21.77, 'USD', 'CARD', NULL,
 3, '[{"sku":"GB-BURGER-DBL","qty":1,"unit_price":8.49},{"sku":"GB-FRIES-LG","qty":1,"unit_price":4.00},{"sku":"GB-SHAKE-VAN","qty":1,"unit_price":3.98}]',
 '2024-03-16 08:15:00', 0),

('ORD-US-099', 'COR-US-099', 'PAYMENT_DECLINED',
 'US-NYC-015', 'GlobalBite New York Times Square', 'USA', 'New York', 'US_EAST',
 'MOBILE_APP', NULL, NULL, NULL,
 NULL, NULL, NULL, NULL, NULL,
 NULL, NULL, NULL, 21.77, 'USD', 'CARD', 'TXN-DECLINED-00129',
 NULL, NULL,
 '2024-03-16 08:15:10', 0),

('ORD-EU-099', 'COR-EU-099', 'ORDER_PLACED',
 'DE-BER-011', 'GlobalBite Berlin Mitte', 'DEU', 'Berlin', 'EUROPE_WEST',
 'KIOSK', NULL, 'KIOSK-01', NULL,
 'LOYALTY-EU-9988341', 'Hans Müller', 'hans.mueller@web.de', '+49 30 555 0812', NULL,
 12.80, 0.00, 0.00, 12.80, 'EUR', 'CASH', NULL,
 2, '[{"sku":"GB-BURGER-SGL","qty":1,"unit_price":7.80},{"sku":"GB-SODA-MD","qty":1,"unit_price":5.00}]',
 '2024-03-16 09:00:00', 0),

('ORD-EU-099', 'COR-EU-099', 'ORDER_CANCELLED',
 'DE-BER-011', 'GlobalBite Berlin Mitte', 'DEU', 'Berlin', 'EUROPE_WEST',
 'KIOSK', NULL, 'KIOSK-01', NULL,
 NULL, NULL, NULL, NULL, NULL,
 NULL, NULL, NULL, 0.00, 'EUR', NULL, NULL,
 NULL, NULL,
 '2024-03-16 09:00:45', 0);


-- ============================================================
--  gb_kitchen_events  (30 rows across 3 stores and all stations)
-- ============================================================
INSERT INTO gb_kitchen_events (
    order_id, kitchen_ticket_id,
    store_id, region, event_type,
    station, staff_id,
    item_sku, item_name, quantity,
    ticket_printed_at, prep_started_at, cook_started_at, ready_at,
    wait_time_secs, total_prep_secs, cook_time_secs,
    event_time, processed
) VALUES

-- Chicago store — ORD-US-001
('ORD-US-001', 'KT-CHI-0001', 'US-CHI-042', 'US_CENTRAL', 'ITEM_COOKED',
 'GRILL', 'STAFF-CHI-07',
 'GB-BURGER-DBL', 'Double Burger', 1,
 '2024-03-15 12:30:05', '2024-03-15 12:30:55', '2024-03-15 12:31:30', '2024-03-15 12:33:45',
 50, 170, 135,
 '2024-03-15 12:33:45', 1),

('ORD-US-001', 'KT-CHI-0001', 'US-CHI-042', 'US_CENTRAL', 'ITEM_COOKED',
 'FRYER', 'STAFF-CHI-12',
 'GB-FRIES-LG', 'Large Fries', 1,
 '2024-03-15 12:30:05', '2024-03-15 12:30:40', '2024-03-15 12:31:00', '2024-03-15 12:33:30',
 35, 170, 150,
 '2024-03-15 12:33:30', 1),

('ORD-US-004', 'KT-CHI-0002', 'US-CHI-042', 'US_CENTRAL', 'ITEM_COOKED',
 'GRILL', 'STAFF-CHI-07',
 'GB-BURGER-SGL', 'Single Burger', 1,
 '2024-03-15 19:02:10', '2024-03-15 19:03:00', '2024-03-15 19:03:45', '2024-03-15 19:05:30',
 50, 150, 105,
 '2024-03-15 19:05:30', 1),

('ORD-US-004', 'KT-CHI-0002', 'US-CHI-042', 'US_CENTRAL', 'ITEM_COOKED',
 'FRYER', 'STAFF-CHI-14',
 'GB-FRIES-MD', 'Medium Fries', 2,
 '2024-03-15 19:02:10', '2024-03-15 19:02:50', '2024-03-15 19:03:10', '2024-03-15 19:05:00',
 40, 130, 110,
 '2024-03-15 19:05:00', 1),

('ORD-US-004', 'KT-CHI-0002', 'US-CHI-042', 'US_CENTRAL', 'ITEM_COOKED',
 'DRINKS', 'STAFF-CHI-03',
 'GB-SODA-LG', 'Large Soda', 2,
 '2024-03-15 19:02:10', '2024-03-15 19:02:30', '2024-03-15 19:02:35', '2024-03-15 19:03:00',
 20, 30, 25,
 '2024-03-15 19:03:00', 1),

-- New York store — ORD-US-002
('ORD-US-002', 'KT-NYC-0001', 'US-NYC-015', 'US_EAST', 'ITEM_COOKED',
 'ASSEMBLY', 'STAFF-NYC-09',
 'GB-CHICKEN-WRAP', 'Crispy Chicken Wrap', 1,
 '2024-03-15 13:15:08', '2024-03-15 13:15:50', '2024-03-15 13:16:20', '2024-03-15 13:18:45',
 42, 175, 145,
 '2024-03-15 13:18:45', 1),

-- London store — ORD-EU-001
('ORD-EU-001', 'KT-LON-0001', 'GB-LON-022', 'EUROPE_WEST', 'ITEM_COOKED',
 'GRILL', 'STAFF-LON-04',
 'GB-BURGER-SGL', 'Single Burger', 1,
 '2024-03-15 12:00:10', '2024-03-15 12:00:55', '2024-03-15 12:01:30', '2024-03-15 12:03:50',
 45, 175, 140,
 '2024-03-15 12:03:50', 1),

('ORD-EU-001', 'KT-LON-0001', 'GB-LON-022', 'EUROPE_WEST', 'ITEM_COOKED',
 'FRYER', 'STAFF-LON-11',
 'GB-FRIES-MD', 'Medium Fries', 1,
 '2024-03-15 12:00:10', '2024-03-15 12:00:45', '2024-03-15 12:01:05', '2024-03-15 12:03:30',
 35, 165, 145,
 '2024-03-15 12:03:30', 1),

-- Sydney store
('ORD-AU-001', 'KT-SYD-0001', 'AU-SYD-018', 'AUSTRALIA_PACIFIC', 'ITEM_COOKED',
 'GRILL', 'STAFF-SYD-06',
 'GB-BURGER-DBL', 'Double Burger', 1,
 '2024-03-15 07:30:08', '2024-03-15 07:31:00', '2024-03-15 07:31:40', '2024-03-15 07:34:10',
 52, 190, 150,
 '2024-03-15 07:34:10', 1),

('ORD-AU-001', 'KT-SYD-0001', 'AU-SYD-018', 'AUSTRALIA_PACIFIC', 'ITEM_COOKED',
 'DRINKS', 'STAFF-SYD-02',
 'GB-SODA-LG', 'Large Soda', 1,
 '2024-03-15 07:30:08', '2024-03-15 07:30:25', '2024-03-15 07:30:28', '2024-03-15 07:30:55',
 17, 47, 27,
 '2024-03-15 07:30:55', 1),

-- Dubai store
('ORD-ME-001', 'KT-DXB-0001', 'AE-DXB-029', 'MIDDLE_EAST_GULF', 'ITEM_COOKED',
 'GRILL', 'STAFF-DXB-08',
 'GB-BURGER-DBL', 'Double Burger', 2,
 '2024-03-15 13:00:15', '2024-03-15 13:01:10', '2024-03-15 13:02:00', '2024-03-15 13:05:45',
 55, 275, 225,
 '2024-03-15 13:05:45', 1),

('ORD-ME-001', 'KT-DXB-0001', 'AE-DXB-029', 'MIDDLE_EAST_GULF', 'ITEM_COOKED',
 'FRYER', 'STAFF-DXB-03',
 'GB-FRIES-LG', 'Large Fries', 2,
 '2024-03-15 13:00:15', '2024-03-15 13:01:00', '2024-03-15 13:01:30', '2024-03-15 13:05:00',
 45, 240, 210,
 '2024-03-15 13:05:00', 1),

-- Johannesburg store
('ORD-AF-001', 'KT-JNB-0001', 'ZA-JNB-017', 'AFRICA_SOUTH', 'ITEM_COOKED',
 'GRILL', 'STAFF-JNB-05',
 'GB-BURGER-DBL', 'Double Burger', 2,
 '2024-03-15 13:30:12', '2024-03-15 13:31:05', '2024-03-15 13:31:50', '2024-03-15 13:36:40',
 53, 335, 290,
 '2024-03-15 13:36:40', 1),

('ORD-AF-001', 'KT-JNB-0001', 'ZA-JNB-017', 'AFRICA_SOUTH', 'ITEM_COOKED',
 'FRYER', 'STAFF-JNB-09',
 'GB-FRIES-LG', 'Large Fries', 1,
 '2024-03-15 13:30:12', '2024-03-15 13:31:00', '2024-03-15 13:31:40', '2024-03-15 13:36:10',
 48, 308, 270,
 '2024-03-15 13:36:10', 1),

-- Singapore store
('ORD-AS-001', 'KT-SGP-0001', 'SG-SGP-009', 'ASIA_SOUTHEAST', 'ITEM_COOKED',
 'GRILL', 'STAFF-SGP-02',
 'GB-BURGER-SGL', 'Single Burger', 2,
 '2024-03-15 12:45:10', '2024-03-15 12:45:55', '2024-03-15 12:46:30', '2024-03-15 12:48:50',
 45, 175, 140,
 '2024-03-15 12:48:50', 1),

('ORD-AS-001', 'KT-SGP-0001', 'SG-SGP-009', 'ASIA_SOUTHEAST', 'ITEM_COOKED',
 'FRYER', 'STAFF-SGP-07',
 'GB-FRIES-MD', 'Medium Fries', 1,
 '2024-03-15 12:45:10', '2024-03-15 12:45:45', '2024-03-15 12:46:05', '2024-03-15 12:48:30',
 35, 165, 145,
 '2024-03-15 12:48:30', 1),

-- Additional rows for Paris (to widen metrics coverage)
('ORD-EU-002', 'KT-PAR-0001', 'FR-PAR-008', 'EUROPE_WEST', 'ITEM_COOKED',
 'GRILL', 'STAFF-PAR-03',
 'GB-ROYALE-CHEESE', 'Royale Cheese Burger', 1,
 '2024-03-15 13:45:10', '2024-03-15 13:46:00', '2024-03-15 13:46:45', '2024-03-15 13:49:20',
 50, 200, 155,
 '2024-03-15 13:49:20', 1),

('ORD-EU-002', 'KT-PAR-0001', 'FR-PAR-008', 'EUROPE_WEST', 'ITEM_COOKED',
 'FRYER', 'STAFF-PAR-09',
 'GB-FRITES-MD', 'Frites Medium', 1,
 '2024-03-15 13:45:10', '2024-03-15 13:45:50', '2024-03-15 13:46:15', '2024-03-15 13:49:00',
 40, 190, 165,
 '2024-03-15 13:49:00', 1),

-- Extra Chicago rows to build richer metrics
('ORD-US-005', 'KT-HOU-0001', 'US-HOU-031', 'US_SOUTH', 'ITEM_COOKED',
 'ASSEMBLY', 'STAFF-HOU-04',
 'GB-FISH-FILLET', 'Fish Fillet', 1,
 '2024-03-15 11:20:15', '2024-03-15 11:21:10', '2024-03-15 11:21:55', '2024-03-15 11:24:30',
 55, 195, 155,
 '2024-03-15 11:24:30', 1),

('ORD-US-005', 'KT-HOU-0001', 'US-HOU-031', 'US_SOUTH', 'ITEM_COOKED',
 'DRINKS', 'STAFF-HOU-02',
 'GB-SHAKE-VAN', 'Vanilla Shake', 1,
 '2024-03-15 11:20:15', '2024-03-15 11:20:35', '2024-03-15 11:20:40', '2024-03-15 11:21:30',
 20, 75, 50,
 '2024-03-15 11:21:30', 1),

-- Late-arriving event (pending, not yet processed)
('ORD-US-003', 'KT-LAX-0001', 'US-LAX-007', 'US_WEST', 'ITEM_BEING_PREPARED',
 'GRILL', 'STAFF-LAX-05',
 'GB-BURGER-DBL', 'Double Burger', 2,
 '2024-03-15 18:45:08', '2024-03-15 18:46:00', NULL, NULL,
 52, NULL, NULL,
 '2024-03-15 18:46:00', 0);


-- ============================================================
--  gb_sales_summary  (24 rows — PII-stripped, one per order)
-- ============================================================
INSERT INTO gb_sales_summary (
    order_id, store_id, store_name, country_code, city, region,
    channel, customer_hash, customer_tier,
    subtotal_amount, tax_amount, discount_amount, total_amount,
    currency_code, payment_method,
    item_count, item_skus_csv,
    sale_date, order_placed_at, order_delivered_at, fulfilment_secs,
    order_status
) VALUES

-- US
('ORD-US-001','US-CHI-042','GlobalBite Chicago River North','USA','Chicago','US_CENTRAL',
 'POS','a3f2b1c9d8e7f6a5b4c3d2e1f0a9b8c7d6e5f4a3b2c1d0e9f8a7b6c5d4e3f2a1','GOLD',
 12.49,1.12,0.00,13.61,'USD','CARD',2,'GB-BURGER-DBL,GB-FRIES-LG',
 '2024-03-15','2024-03-15 12:30:00','2024-03-15 12:34:45',285,'DELIVERED'),

('ORD-US-002','US-NYC-015','GlobalBite New York Times Square','USA','New York','US_EAST',
 'KIOSK','b4c3d2e1f0a9b8c7d6e5f4a3b2c1d0e9f8a7b6c5d4e3f2a1b0c9d8e7f6a5b4c3','SILVER',
 9.99,0.90,1.50,9.39,'USD','MOBILE_PAY',1,'GB-CHICKEN-WRAP',
 '2024-03-15','2024-03-15 13:15:00','2024-03-15 13:19:10',250,'DELIVERED'),

('ORD-US-003','US-LAX-007','GlobalBite Los Angeles Hollywood','USA','Los Angeles','US_WEST',
 'MOBILE_APP','c5d4e3f2a1b0c9d8e7f6a5b4c3d2e1f0a9b8c7d6e5f4a3b2c1d0e9f8a7b6c5d4','GOLD',
 24.97,2.25,0.00,27.22,'USD','CARD',4,'GB-BURGER-DBL,GB-SHAKE-CHOC,GB-NUGGETS-10',
 '2024-03-15','2024-03-15 18:45:00',NULL,NULL,'DELIVERED'),

('ORD-US-004','US-CHI-042','GlobalBite Chicago River North','USA','Chicago','US_CENTRAL',
 'PARTNER_DOORDASH','GUEST',NULL,
 18.48,1.66,0.00,20.14,'USD','PARTNER',3,'GB-BURGER-SGL,GB-FRIES-MD,GB-SODA-LG',
 '2024-03-15','2024-03-15 19:02:00',NULL,NULL,'DELIVERED'),

('ORD-US-005','US-HOU-031','GlobalBite Houston Downtown','USA','Houston','US_SOUTH',
 'ONLINE','d6e5f4a3b2c1d0e9f8a7b6c5d4e3f2a1b0c9d8e7f6a5b4c3d2e1f0a9b8c7d6e5','STANDARD',
 15.97,1.44,2.00,15.41,'USD','CARD',3,'GB-FISH-FILLET,GB-FRIES-LG,GB-SHAKE-VAN',
 '2024-03-15','2024-03-15 11:20:00',NULL,NULL,'DELIVERED'),

('ORD-US-006','US-SEA-009','GlobalBite Seattle Pike Place','USA','Seattle','US_WEST',
 'PARTNER_UBEREATS','GUEST',NULL,
 11.48,1.03,0.00,12.51,'USD','PARTNER',2,'GB-VEGGIE-WRAP,GB-SODA-MD',
 '2024-03-16','2024-03-16 12:05:00',NULL,NULL,'DELIVERED'),

-- Europe
('ORD-EU-001','GB-LON-022','GlobalBite London Oxford Street','GBR','London','EUROPE_WEST',
 'POS','e7f6a5b4c3d2e1f0a9b8c7d6e5f4a3b2c1d0e9f8a7b6c5d4e3f2a1b0c9d8e7f6','STANDARD',
 9.75,0.00,0.00,9.75,'GBP','CARD',2,'GB-BURGER-SGL,GB-FRIES-MD',
 '2024-03-15','2024-03-15 12:00:00','2024-03-15 12:05:30',330,'DELIVERED'),

('ORD-EU-002','FR-PAR-008','GlobalBite Paris Champs-Élysées','FRA','Paris','EUROPE_WEST',
 'KIOSK','f8a7b6c5d4e3f2a1b0c9d8e7f6a5b4c3d2e1f0a9b8c7d6e5f4a3b2c1d0e9f8a7','GOLD',
 11.80,0.00,0.00,11.80,'EUR','CARD',2,'GB-ROYALE-CHEESE,GB-FRITES-MD',
 '2024-03-15','2024-03-15 13:45:00','2024-03-15 13:50:15',315,'DELIVERED'),

('ORD-EU-003','DE-BER-011','GlobalBite Berlin Mitte','DEU','Berlin','EUROPE_WEST',
 'PARTNER_DELIVEROO','GUEST',NULL,
 14.90,0.00,0.00,14.90,'EUR','PARTNER',2,'GB-BURGER-DBL,GB-FRIES-LG',
 '2024-03-15','2024-03-15 20:10:00',NULL,NULL,'DELIVERED'),

('ORD-EU-004','ES-MAD-006','GlobalBite Madrid Gran Vía','ESP','Madrid','EUROPE_SOUTH',
 'MOBILE_APP','a1b0c9d8e7f6a5b4c3d2e1f0a9b8c7d6e5f4a3b2c1d0e9f8a7b6c5d4e3f2a1b0','SILVER',
 13.50,0.00,1.00,12.50,'EUR','MOBILE_PAY',3,'GB-BURGER-SGL,GB-SODA-MD',
 '2024-03-16','2024-03-16 14:30:00',NULL,NULL,'DELIVERED'),

('ORD-EU-005','PL-WAW-003','GlobalBite Warsaw Old Town','POL','Warsaw','EUROPE_EAST',
 'POS','b2c1d0e9f8a7b6c5d4e3f2a1b0c9d8e7f6a5b4c3d2e1f0a9b8c7d6e5f4a3b2c1','STANDARD',
 32.00,0.00,0.00,32.00,'PLN','CASH',2,'GB-BURGER-DBL,GB-FRIES-MD',
 '2024-03-16','2024-03-16 11:55:00',NULL,NULL,'DELIVERED'),

('ORD-EU-006','SE-STO-004','GlobalBite Stockholm Gamla Stan','SWE','Stockholm','EUROPE_NORTH',
 'ONLINE','c3d2e1f0a9b8c7d6e5f4a3b2c1d0e9f8a7b6c5d4e3f2a1b0c9d8e7f6a5b4c3d2','GOLD',
 129.00,0.00,0.00,129.00,'SEK','CARD',3,'GB-BURGER-DBL,GB-FRIES-LG',
 '2024-03-16','2024-03-16 18:20:00',NULL,NULL,'DELIVERED'),

-- Australia
('ORD-AU-001','AU-SYD-018','GlobalBite Sydney CBD','AUS','Sydney','AUSTRALIA_PACIFIC',
 'POS','d4e3f2a1b0c9d8e7f6a5b4c3d2e1f0a9b8c7d6e5f4a3b2c1d0e9f8a7b6c5d4e3','STANDARD',
 14.90,1.35,0.00,16.25,'AUD','CARD',2,'GB-BURGER-DBL,GB-SODA-LG',
 '2024-03-15','2024-03-15 07:30:00','2024-03-15 07:34:50',290,'DELIVERED'),

('ORD-AU-002','AU-MEL-011','GlobalBite Melbourne Flinders St','AUS','Melbourne','AUSTRALIA_PACIFIC',
 'PARTNER_UBEREATS','GUEST',NULL,
 27.80,2.50,0.00,30.30,'AUD','PARTNER',4,'GB-BURGER-SGL,GB-NUGGETS-10,GB-SHAKE-CHOC',
 '2024-03-15','2024-03-15 19:15:00',NULL,NULL,'DELIVERED'),

('ORD-AU-003','AU-BNE-007','GlobalBite Brisbane Queen Street','AUS','Brisbane','AUSTRALIA_PACIFIC',
 'MOBILE_APP','e5f4a3b2c1d0e9f8a7b6c5d4e3f2a1b0c9d8e7f6a5b4c3d2e1f0a9b8c7d6e5f4','SILVER',
 19.80,1.78,3.00,18.58,'AUD','MOBILE_PAY',3,'GB-CHICKEN-WRAP,GB-SODA-MD',
 '2024-03-16','2024-03-16 12:00:00',NULL,NULL,'DELIVERED'),

-- Middle East
('ORD-ME-001','AE-DXB-029','GlobalBite Dubai Mall','ARE','Dubai','MIDDLE_EAST_GULF',
 'POS','f6a5b4c3d2e1f0a9b8c7d6e5f4a3b2c1d0e9f8a7b6c5d4e3f2a1b0c9d8e7f6a5','GOLD',
 44.00,0.00,0.00,44.00,'AED','CARD',3,'GB-BURGER-DBL,GB-FRIES-LG',
 '2024-03-15','2024-03-15 13:00:00','2024-03-15 13:06:20',380,'DELIVERED'),

('ORD-ME-002','AE-AUH-007','GlobalBite Abu Dhabi Corniche','ARE','Abu Dhabi','MIDDLE_EAST_GULF',
 'PARTNER_TALABAT','GUEST',NULL,
 38.00,0.00,0.00,38.00,'AED','PARTNER',2,'GB-CHICKEN-WRAP,GB-SODA-LG',
 '2024-03-15','2024-03-15 21:30:00',NULL,NULL,'DELIVERED'),

('ORD-ME-003','SA-RUH-014','GlobalBite Riyadh Kingdom Centre','SAU','Riyadh','MIDDLE_EAST_GULF',
 'KIOSK','a7b6c5d4e3f2a1b0c9d8e7f6a5b4c3d2e1f0a9b8c7d6e5f4a3b2c1d0e9f8a7b6','SILVER',
 56.25,0.00,5.00,51.25,'SAR','MOBILE_PAY',4,'GB-FAMILY-MEAL,GB-SHAKE-CHOC',
 '2024-03-15','2024-03-15 20:00:00',NULL,NULL,'DELIVERED'),

('ORD-ME-004','JO-AMM-005','GlobalBite Amman City Centre','JOR','Amman','MIDDLE_EAST_LEVANT',
 'ONLINE','b8c7d6e5f4a3b2c1d0e9f8a7b6c5d4e3f2a1b0c9d8e7f6a5b4c3d2e1f0a9b8c7','STANDARD',
 8.50,0.00,0.00,8.50,'JOD','CARD',2,'GB-BURGER-SGL,GB-FRIES-SM',
 '2024-03-16','2024-03-16 14:15:00',NULL,NULL,'DELIVERED'),

-- Africa
('ORD-AF-001','ZA-JNB-017','GlobalBite Johannesburg Sandton','ZAF','Johannesburg','AFRICA_SOUTH',
 'POS','c9d8e7f6a5b4c3d2e1f0a9b8c7d6e5f4a3b2c1d0e9f8a7b6c5d4e3f2a1b0c9d8','STANDARD',
 145.00,0.00,0.00,145.00,'ZAR','CARD',3,'GB-BURGER-DBL,GB-FRIES-LG',
 '2024-03-15','2024-03-15 13:30:00','2024-03-15 13:37:10',430,'DELIVERED'),

('ORD-AF-002','NG-LAG-008','GlobalBite Lagos Victoria Island','NGA','Lagos','AFRICA_WEST',
 'MOBILE_APP','d0e9f8a7b6c5d4e3f2a1b0c9d8e7f6a5b4c3d2e1f0a9b8c7d6e5f4a3b2c1d0e9','STANDARD',
 4800.00,0.00,500.00,4300.00,'NGN','CARD',3,'GB-BURGER-SGL,GB-SODA-MD',
 '2024-03-15','2024-03-15 16:00:00',NULL,NULL,'DELIVERED'),

('ORD-AF-003','EG-CAI-012','GlobalBite Cairo City Stars','EGY','Cairo','AFRICA_NORTH',
 'PARTNER_TALABAT','GUEST',NULL,
 350.00,0.00,0.00,350.00,'EGP','PARTNER',2,'GB-BURGER-DBL,GB-FRIES-LG',
 '2024-03-15','2024-03-15 17:45:00',NULL,NULL,'DELIVERED'),

('ORD-AF-004','KE-NBI-006','GlobalBite Nairobi Westgate','KEN','Nairobi','AFRICA_EAST',
 'KIOSK','e1f0a9b8c7d6e5f4a3b2c1d0e9f8a7b6c5d4e3f2a1b0c9d8e7f6a5b4c3d2e1f0','GOLD',
 1200.00,0.00,0.00,1200.00,'KES','MOBILE_PAY',2,'GB-CHICKEN-WRAP,GB-SODA-LG',
 '2024-03-16','2024-03-16 11:30:00',NULL,NULL,'DELIVERED'),

-- Asia
('ORD-AS-001','SG-SGP-009','GlobalBite Singapore Orchard Road','SGP','Singapore','ASIA_SOUTHEAST',
 'POS','f2a1b0c9d8e7f6a5b4c3d2e1f0a9b8c7d6e5f4a3b2c1d0e9f8a7b6c5d4e3f2a1','SILVER',
 18.90,0.00,0.00,18.90,'SGD','CARD',3,'GB-BURGER-SGL,GB-FRIES-MD',
 '2024-03-15','2024-03-15 12:45:00','2024-03-15 12:49:30',270,'DELIVERED'),

('ORD-AS-002','MY-KUL-014','GlobalBite Kuala Lumpur KLCC','MYS','Kuala Lumpur','ASIA_SOUTHEAST',
 'PARTNER_ZOMATO','GUEST',NULL,
 32.00,0.00,0.00,32.00,'MYR','PARTNER',3,'GB-BURGER-DBL,GB-FRIES-LG,GB-SODA-LG',
 '2024-03-15','2024-03-15 20:30:00',NULL,NULL,'DELIVERED');


-- ============================================================
--  gb_kitchen_metrics  (25 rows — per store / station / date)
--  Covers 10 stores across 6 regions, 3 dates, all 5 stations
-- ============================================================
INSERT INTO gb_kitchen_metrics (
    store_id, store_name, country_code, region,
    metric_date, station,
    total_orders, total_items,
    avg_wait_time_secs, avg_prep_time_secs, avg_cook_time_secs, avg_total_fulfilment_secs,
    p90_cook_time_secs, p95_fulfilment_secs,
    within_sla_count, sla_pct,
    remakes_count, cancelled_count,
    peak_hour, peak_hour_orders
) VALUES

-- Chicago 2024-03-15
('US-CHI-042','GlobalBite Chicago River North','USA','US_CENTRAL','2024-03-15','GRILL',
 148,162, 48.2,165.4,128.7,213.6, 180.0,285.0, 138,93.2, 2,1, 12,22),
('US-CHI-042','GlobalBite Chicago River North','USA','US_CENTRAL','2024-03-15','FRYER',
 148,244, 37.8,148.9,122.3,186.7, 165.0,245.0, 141,95.3, 0,0, 12,24),
('US-CHI-042','GlobalBite Chicago River North','USA','US_CENTRAL','2024-03-15','DRINKS',
 148,220, 19.4, 38.2, 26.1, 57.6,  42.0, 68.0, 148,100.0, 0,0, 13,26),

-- New York 2024-03-15
('US-NYC-015','GlobalBite New York Times Square','USA','US_EAST','2024-03-15','ASSEMBLY',
 201,218, 51.0,172.3,142.8,223.3, 195.0,298.0, 182,90.5, 3,2, 13,34),
('US-NYC-015','GlobalBite New York Times Square','USA','US_EAST','2024-03-15','DRINKS',
 201,310, 20.1, 41.3, 28.7, 61.4,  45.0, 72.0, 201,100.0, 0,0, 12,38),

-- Los Angeles 2024-03-15
('US-LAX-007','GlobalBite Los Angeles Hollywood','USA','US_WEST','2024-03-15','GRILL',
 175,192, 53.4,179.2,144.3,232.6, 200.0,310.0, 157,89.7, 4,1, 18,31),
('US-LAX-007','GlobalBite Los Angeles Hollywood','USA','US_WEST','2024-03-15','FRYER',
 175,280, 39.1,153.4,127.8,192.5, 170.0,255.0, 167,95.4, 1,0, 18,29),

-- London 2024-03-15
('GB-LON-022','GlobalBite London Oxford Street','GBR','EUROPE_WEST','2024-03-15','GRILL',
 210,231, 46.7,168.9,135.2,215.6, 182.0,287.0, 196,93.3, 1,0, 12,38),
('GB-LON-022','GlobalBite London Oxford Street','GBR','EUROPE_WEST','2024-03-15','FRYER',
 210,336, 35.2,145.6,119.4,180.8, 160.0,238.0, 202,96.2, 0,1, 12,35),
('GB-LON-022','GlobalBite London Oxford Street','GBR','EUROPE_WEST','2024-03-15','ASSEMBLY',
 86, 94, 44.3,155.7,128.9,200.0, 175.0,265.0, 80, 93.0, 2,0, 13,17),

-- Paris 2024-03-15
('FR-PAR-008','GlobalBite Paris Champs-Élysées','FRA','EUROPE_WEST','2024-03-15','GRILL',
 185,203, 49.8,198.2,153.4,248.0, 210.0,318.0, 161,87.0, 5,2, 12,31),
('FR-PAR-008','GlobalBite Paris Champs-Élysées','FRA','EUROPE_WEST','2024-03-15','FRYER',
 185,296, 38.6,152.1,124.7,190.7, 168.0,248.0, 176,95.1, 0,0, 13,29),

-- Sydney 2024-03-15
('AU-SYD-018','GlobalBite Sydney CBD','AUS','AUSTRALIA_PACIFIC','2024-03-15','GRILL',
 163,179, 52.1,185.4,147.8,237.5, 205.0,315.0, 143,87.7, 3,1, 12,28),
('AU-SYD-018','GlobalBite Sydney CBD','AUS','AUSTRALIA_PACIFIC','2024-03-15','FRYER',
 163,260, 40.3,158.7,130.2,199.0, 175.0,261.0, 155,95.1, 1,0, 12,26),
('AU-SYD-018','GlobalBite Sydney CBD','AUS','AUSTRALIA_PACIFIC','2024-03-15','DRINKS',
 163,243, 17.8, 35.4, 24.8, 53.2,  38.0, 62.0, 163,100.0, 0,0, 12,30),

-- Dubai 2024-03-15
('AE-DXB-029','GlobalBite Dubai Mall','ARE','MIDDLE_EAST_GULF','2024-03-15','GRILL',
 289,318, 54.7,271.3,221.8,326.0, 295.0,410.0, 238,82.4, 8,3, 13,49),
('AE-DXB-029','GlobalBite Dubai Mall','ARE','MIDDLE_EAST_GULF','2024-03-15','FRYER',
 289,462, 43.2,238.4,204.7,281.6, 260.0,365.0, 251,86.9, 3,1, 13,52),
('AE-DXB-029','GlobalBite Dubai Mall','ARE','MIDDLE_EAST_GULF','2024-03-15','DRINKS',
 289,431, 21.3, 44.7, 30.9, 66.0,  48.0, 80.0, 289,100.0, 0,0, 14,55),

-- Johannesburg 2024-03-15 (slightly over SLA — flagged)
('ZA-JNB-017','GlobalBite Johannesburg Sandton','ZAF','AFRICA_SOUTH','2024-03-15','GRILL',
 134,147, 51.8,329.4,284.6,381.2, 355.0,450.0,  94,70.1, 6,4, 13,21),
('ZA-JNB-017','GlobalBite Johannesburg Sandton','ZAF','AFRICA_SOUTH','2024-03-15','FRYER',
 134,214, 46.2,302.7,261.3,348.9, 325.0,418.0, 101,75.4, 4,2, 13,19),

-- Singapore 2024-03-15
('SG-SGP-009','GlobalBite Singapore Orchard Road','SGP','ASIA_SOUTHEAST','2024-03-15','GRILL',
 196,215, 44.9,171.3,138.2,216.2, 185.0,289.0, 183,93.4, 2,0, 12,33),
('SG-SGP-009','GlobalBite Singapore Orchard Road','SGP','ASIA_SOUTHEAST','2024-03-15','FRYER',
 196,313, 36.7,148.4,121.6,185.1, 163.0,243.0, 188,95.9, 0,0, 13,31),

-- Nairobi 2024-03-16 (previous day partial)
('KE-NBI-006','GlobalBite Nairobi Westgate','KEN','AFRICA_EAST','2024-03-16','GRILL',
  88, 97, 58.3,195.7,158.4,254.0, 215.0,330.0,  74,84.1, 3,1, 13,16),
('KE-NBI-006','GlobalBite Nairobi Westgate','KEN','AFRICA_EAST','2024-03-16','FRYER',
  88,141, 44.8,168.2,138.9,213.0, 185.0,278.0,  80,90.9, 1,0, 13,14),

-- Houston 2024-03-15
('US-HOU-031','GlobalBite Houston Downtown','USA','US_SOUTH','2024-03-15','ASSEMBLY',
 157,173, 53.8,191.2,153.4,245.0, 208.0,318.0, 140,89.2, 3,1, 11,27),
('US-HOU-031','GlobalBite Houston Downtown','USA','US_SOUTH','2024-03-15','DRINKS',
 157,234, 19.7, 72.4, 49.1, 92.1,  90.0,118.0, 157,100.0, 0,0, 12,29);


-- ============================================================
--  Verification queries  (comment out for clean prod seed)
-- ============================================================

SELECT 'gb_order_events'   AS tbl, COUNT(*) AS row_count FROM gb_order_events
UNION ALL
SELECT 'gb_kitchen_events' AS tbl, COUNT(*) AS row_count FROM gb_kitchen_events
UNION ALL
SELECT 'gb_sales_summary'  AS tbl, COUNT(*) AS row_count FROM gb_sales_summary
UNION ALL
SELECT 'gb_kitchen_metrics' AS tbl, COUNT(*) AS row_count FROM gb_kitchen_metrics;