Binits-MacBook-Pro:globalbite binitdatta$ chmod +x fire_events.sh
Binits-MacBook-Pro:globalbite binitdatta$ ./fire_events.sh

╔══════════════════════════════════════════════════════╗
║   GlobalBite Event Pipeline Test                     ║
╚══════════════════════════════════════════════════════╝
Firing Order 1: Chicago POS | USD | Gold customer

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
▶  1/6  ORDER_PLACED — Chicago POS
POST http://localhost:7081/api/events/order-placed
head: illegal line count -- -1
✓  HTTP 202


━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
▶  2/6  PAYMENT_ACCEPTED — Card payment
POST http://localhost:7081/api/events/payment-accepted
head: illegal line count -- -1
✓  HTTP 202


━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
▶  3/6  ORDER_SENT_TO_KITCHEN — Grill station
POST http://localhost:7081/api/events/order-sent-kitchen
head: illegal line count -- -1
✓  HTTP 202


━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
▶  4/6  ITEM_BEING_PREPARED — Cook starts
POST http://localhost:7081/api/events/item-prepared
head: illegal line count -- -1
✓  HTTP 202


━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
▶  5/6  ITEM_COOKED — Item ready (triggers kitchen metrics)
POST http://localhost:7081/api/events/item-cooked
head: illegal line count -- -1
✓  HTTP 202


━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
▶  6/6  ORDER_DELIVERED — Triggers PII strip + sales summary
POST http://localhost:7081/api/events/order-delivered
head: illegal line count -- -1
✓  HTTP 202


Firing Order 2: Dubai Kiosk | AED | Talabat partner

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
▶  1/6  ORDER_PLACED — Dubai Kiosk
POST http://localhost:7081/api/events/order-placed
head: illegal line count -- -1
✓  HTTP 202


━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
▶  2/6  PAYMENT_ACCEPTED — Partner payment
POST http://localhost:7081/api/events/payment-accepted
head: illegal line count -- -1
✓  HTTP 202


━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
▶  3/6  ORDER_SENT_TO_KITCHEN — Fryer station
POST http://localhost:7081/api/events/order-sent-kitchen
head: illegal line count -- -1
✓  HTTP 202


━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
▶  4/6  ITEM_BEING_PREPARED — Fryer
POST http://localhost:7081/api/events/item-prepared
head: illegal line count -- -1
✓  HTTP 202


━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
▶  5/6  ITEM_COOKED — Ready
POST http://localhost:7081/api/events/item-cooked
head: illegal line count -- -1
✓  HTTP 202


━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
▶  6/6  ORDER_DELIVERED — Dubai delivery complete
POST http://localhost:7081/api/events/order-delivered
head: illegal line count -- -1
✓  HTTP 202


Firing Order 3: London Mobile App | GBP | Assembly

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
▶  1/6  ORDER_PLACED — London Mobile App
POST http://localhost:7081/api/events/order-placed
head: illegal line count -- -1
✓  HTTP 202


━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
▶  2/6  PAYMENT_ACCEPTED — Apple Pay
POST http://localhost:7081/api/events/payment-accepted
head: illegal line count -- -1
✓  HTTP 202


━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
▶  3/6  ORDER_SENT_TO_KITCHEN — Assembly station
POST http://localhost:7081/api/events/order-sent-kitchen
head: illegal line count -- -1
✓  HTTP 202


━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
▶  4/6  ITEM_BEING_PREPARED — Assembly
POST http://localhost:7081/api/events/item-prepared
head: illegal line count -- -1
✓  HTTP 202


━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
▶  5/6  ITEM_COOKED — Wrap ready
POST http://localhost:7081/api/events/item-cooked
head: illegal line count -- -1
✓  HTTP 202


━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
▶  6/6  ORDER_DELIVERED — London delivery complete
POST http://localhost:7081/api/events/order-delivered
head: illegal line count -- -1
✓  HTTP 202


Firing Order 4: Sydney Kiosk | AUD | Drinks station

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
▶  1/6  ORDER_PLACED — Sydney Kiosk
POST http://localhost:7081/api/events/order-placed
head: illegal line count -- -1
✓  HTTP 202


━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
▶  2/6  PAYMENT_ACCEPTED — Card
POST http://localhost:7081/api/events/payment-accepted
head: illegal line count -- -1
✓  HTTP 202


━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
▶  3/6  ORDER_SENT_TO_KITCHEN — Drinks station
POST http://localhost:7081/api/events/order-sent-kitchen
head: illegal line count -- -1
✓  HTTP 202


━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
▶  4/6  ITEM_BEING_PREPARED — Drinks
POST http://localhost:7081/api/events/item-prepared
head: illegal line count -- -1
✓  HTTP 202


━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
▶  5/6  ITEM_COOKED — Shake ready
POST http://localhost:7081/api/events/item-cooked
head: illegal line count -- -1
✓  HTTP 202


━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
▶  6/6  ORDER_DELIVERED — Sydney pickup complete
POST http://localhost:7081/api/events/order-delivered
head: illegal line count -- -1
✓  HTTP 202


Firing Order 5: Nairobi Online | KES | Packaging

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
▶  1/6  ORDER_PLACED — Nairobi Online
POST http://localhost:7081/api/events/order-placed
head: illegal line count -- -1
✓  HTTP 202


━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
▶  2/6  PAYMENT_ACCEPTED — M-Pesa
POST http://localhost:7081/api/events/payment-accepted
head: illegal line count -- -1
✓  HTTP 202


━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
▶  3/6  ORDER_SENT_TO_KITCHEN — Packaging
POST http://localhost:7081/api/events/order-sent-kitchen
head: illegal line count -- -1
✓  HTTP 202


━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
▶  4/6  ITEM_BEING_PREPARED — Packaging
POST http://localhost:7081/api/events/item-prepared
head: illegal line count -- -1
✓  HTTP 202


━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
▶  5/6  ITEM_COOKED — Packaged and ready
POST http://localhost:7081/api/events/item-cooked
head: illegal line count -- -1
✓  HTTP 202


━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
▶  6/6  ORDER_DELIVERED — Nairobi delivery complete
POST http://localhost:7081/api/events/order-delivered
head: illegal line count -- -1
✓  HTTP 202


━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Verifying pipeline results via query APIs...

▶  Dashboard KPIs
{
"success": true,
"message": "Dashboard metrics retrieved",
"data": {
"totalOrdersToday": 5,
"activeStores": 5,
"eventsProcessedToday": 20,
"avgFulfilmentSecsToday": 0.0,
"globalSlaPct": 60.0,
"totalRevenueToday": 1381,
"topRegionByRevenue": "AFRICA_EAST",
"topChannelByOrders": "POS"
},
"timestamp": 1774125249603
}

▶  Latest Sales Summary records (first 5)
{
"success": true,
"message": "Sales summary retrieved",
"data": {
"content": [
{
"id": 30,
"orderId": "TEST-ORD-005",
"storeId": "KE-NBI-006",
"storeName": "GlobalBite Nairobi Westgate",
"countryCode": "KEN",
"city": "Nairobi",
"region": "AFRICA_EAST",
"channel": "ONLINE",
"customerHash": "38c6b85e2128d4bcddcfa9724bc835aaedbe8100bab754c0d5c794b8c4180ce8",
"customerTier": "STANDARD",
"subtotalAmount": 1450.0,
"taxAmount": 0.0,
"discountAmount": 150.0,
"totalAmount": 1300.0,
"currencyCode": "KES",
"paymentMethod": "MOBILE_PAY",
"itemCount": 3,
"itemSkusCsv": "GB-BURGER-SGL,2,_58000,GB-SODA-MD,1,_29000",
"saleDate": "2026-03-21",
"orderPlacedAt": "2026-03-21T20:33:57Z",
"orderDeliveredAt": "2026-03-21T20:34:08Z",
"fulfilmentSecs": 11,
"orderStatus": "DELIVERED",
"createdAt": "2026-03-21T20:34:08.363Z",
"updatedAt": "2026-03-21T20:34:08.363Z"
},
{
"id": 29,
"orderId": "TEST-ORD-004",
"storeId": "AU-SYD-018",
"storeName": "GlobalBite Sydney CBD",
"countryCode": "AUS",
"city": "Sydney",
"region": "AUSTRALIA_PACIFIC",
"channel": "KIOSK",
"customerHash": "a286c2a5e1cd7a2f272772df45d5f284d84ab9b774689ab91aa3a782f107b136",
"customerTier": "GUEST",
"subtotalAmount": 8.9,
"taxAmount": 0.81,
"discountAmount": 0.0,
"totalAmount": 9.71,
"currencyCode": "AUD",
"paymentMethod": "CARD",
"itemCount": 2,
"itemSkusCsv": "GB-SHAKE-CHOC,1,_590,GB-SODA-LG,1,_300",
"saleDate": "2026-03-21",
"orderPlacedAt": "2026-03-21T20:33:48Z",
"orderDeliveredAt": "2026-03-21T20:33:56Z",
"fulfilmentSecs": 8,
"orderStatus": "DELIVERED",
"createdAt": "2026-03-21T20:33:56.660Z",
"updatedAt": "2026-03-21T20:33:56.660Z"
},
{
"id": 28,
"orderId": "TEST-ORD-003",
"storeId": "GB-LON-022",
"storeName": "GlobalBite London Oxford Street",
"countryCode": "GBR",
"city": "London",
"region": "EUROPE_WEST",
"channel": "MOBILE_APP",
"customerHash": "bb58a71cd9c33fc126c843e21ca73a3b29349a9e58a484db7d61a6fcc6874855",
"customerTier": "STANDARD",
"subtotalAmount": 14.75,
"taxAmount": 0.0,
"discountAmount": 2.0,
"totalAmount": 12.75,
"currencyCode": "GBP",
"paymentMethod": "MOBILE_PAY",
"itemCount": 2,
"itemSkusCsv": "GB-CHICKEN-WRAP,1,_975,GB-SODA-MD,1,_500",
"saleDate": "2026-03-21",
"orderPlacedAt": "2026-03-21T20:33:36Z",
"orderDeliveredAt": "2026-03-21T20:33:46Z",
"fulfilmentSecs": 10,
"orderStatus": "DELIVERED",
"createdAt": "2026-03-21T20:33:46.981Z",
"updatedAt": "2026-03-21T20:33:46.981Z"
},
{
"id": 27,
"orderId": "TEST-ORD-002",
"storeId": "AE-DXB-029",
"storeName": "GlobalBite Dubai Mall",
"countryCode": "ARE",
"city": "Dubai",
"region": "MIDDLE_EAST_GULF",
"channel": "PARTNER_TALABAT",
"customerHash": "c666e36d3a9b425a7def0cc22f3990bd5ba6957cbc0f0b50094fa5daba9ff62b",
"customerTier": "SILVER",
"subtotalAmount": 44.0,
"taxAmount": 0.0,
"discountAmount": 5.0,
"totalAmount": 39.0,
"currencyCode": "AED",
"paymentMethod": "PARTNER",
"itemCount": 2,
"itemSkusCsv": "GB-BURGER-DBL,2,_1600,GB-FRIES-LG,2,_600",
"saleDate": "2026-03-21",
"orderPlacedAt": "2026-03-21T20:33:23Z",
"orderDeliveredAt": "2026-03-21T20:33:35Z",
"fulfilmentSecs": 12,
"orderStatus": "DELIVERED",
"createdAt": "2026-03-21T20:33:35.342Z",
"updatedAt": "2026-03-21T20:33:35.343Z"
},
{
"id": 26,
"orderId": "TEST-ORD-001",
"storeId": "US-CHI-042",
"storeName": "GlobalBite Chicago River North",
"countryCode": "USA",
"city": "Chicago",
"region": "US_CENTRAL",
"channel": "POS",
"customerHash": "1a92645d7722a36e60aca3c583842baa64188e164361138261e5f33916423f1c",
"customerTier": "GOLD",
"subtotalAmount": 18.48,
"taxAmount": 1.66,
"discountAmount": 0.0,
"totalAmount": 20.14,
"currencyCode": "USD",
"paymentMethod": "CARD",
"itemCount": 3,
"itemSkusCsv": "GB-BURGER-DBL,1,_849,GB-FRIES-LG,1,_400,GB-SODA-LG,1,_299",
"saleDate": "2026-03-21",
"orderPlacedAt": "2026-03-21T20:33:08Z",
"orderDeliveredAt": "2026-03-21T20:33:22Z",
"fulfilmentSecs": 14,
"orderStatus": "DELIVERED",
"createdAt": "2026-03-21T20:33:22.728Z",
"updatedAt": "2026-03-21T20:33:22.728Z"
}
],
"pageable": {
"pageNumber": 0,
"pageSize": 5,
"sort": {
"empty": false,
"sorted": true,
"unsorted": false
},
"offset": 0,
"paged": true,
"unpaged": false
},
"totalPages": 6,
"totalElements": 30,
"last": false,
"size": 5,
"number": 0,
"sort": {
"empty": false,
"sorted": true,
"unsorted": false
},
"numberOfElements": 5,
"first": true,
"empty": false
},
"timestamp": 1774125249801
}

▶  Latest Kitchen Events (first 5)
{
"success": true,
"message": "Kitchen events retrieved",
"data": {
"content": [
{
"id": 26,
"orderId": "TEST-ORD-005",
"kitchenTicketId": "KT-TEST-005",
"storeId": "KE-NBI-006",
"region": "AFRICA_EAST",
"eventType": "ITEM_COOKED",
"station": "PACKAGING",
"staffId": "STAFF-NBI-04",
"itemSku": "GB-BURGER-SGL",
"itemName": "Single Burger",
"quantity": 2,
"ticketPrintedAt": "2026-03-21T20:34:00Z",
"prepStartedAt": "2026-03-21T20:34:03Z",
"cookStartedAt": "2026-03-21T20:34:06Z",
"readyAt": "2026-03-21T20:34:07Z",
"deliveredAt": null,
"waitTimeSecs": 3,
"totalPrepSecs": 4,
"cookTimeSecs": 1,
"eventTime": "2026-03-21T20:34:00Z",
"receivedAt": "2026-03-21T20:34:00.410Z",
"processed": true
},
{
"id": 25,
"orderId": "TEST-ORD-004",
"kitchenTicketId": "KT-TEST-004",
"storeId": "AU-SYD-018",
"region": "AUSTRALIA_PACIFIC",
"eventType": "ITEM_COOKED",
"station": "DRINKS",
"staffId": "STAFF-SYD-02",
"itemSku": "GB-SHAKE-CHOC",
"itemName": "Chocolate Shake",
"quantity": 1,
"ticketPrintedAt": "2026-03-21T20:33:50Z",
"prepStartedAt": "2026-03-21T20:33:53Z",
"cookStartedAt": "2026-03-21T20:33:55Z",
"readyAt": "2026-03-21T20:33:55Z",
"deliveredAt": null,
"waitTimeSecs": 3,
"totalPrepSecs": 2,
"cookTimeSecs": 0,
"eventTime": "2026-03-21T20:33:50Z",
"receivedAt": "2026-03-21T20:33:50.763Z",
"processed": true
},
{
"id": 24,
"orderId": "TEST-ORD-003",
"kitchenTicketId": "KT-TEST-003",
"storeId": "GB-LON-022",
"region": "EUROPE_WEST",
"eventType": "ITEM_COOKED",
"station": "ASSEMBLY",
"staffId": "STAFF-LON-09",
"itemSku": "GB-CHICKEN-WRAP",
"itemName": "Crispy Chicken Wrap",
"quantity": 1,
"ticketPrintedAt": "2026-03-21T20:33:39Z",
"prepStartedAt": "2026-03-21T20:33:42Z",
"cookStartedAt": "2026-03-21T20:33:45Z",
"readyAt": "2026-03-21T20:33:45Z",
"deliveredAt": null,
"waitTimeSecs": 3,
"totalPrepSecs": 3,
"cookTimeSecs": 0,
"eventTime": "2026-03-21T20:33:39Z",
"receivedAt": "2026-03-21T20:33:39.130Z",
"processed": true
},
{
"id": 23,
"orderId": "TEST-ORD-002",
"kitchenTicketId": "KT-TEST-002",
"storeId": "AE-DXB-029",
"region": "MIDDLE_EAST_GULF",
"eventType": "ITEM_COOKED",
"station": "FRYER",
"staffId": "STAFF-DXB-03",
"itemSku": "GB-FRIES-LG",
"itemName": "Large Fries",
"quantity": 2,
"ticketPrintedAt": "2026-03-21T20:33:26Z",
"prepStartedAt": "2026-03-21T20:33:29Z",
"cookStartedAt": "2026-03-21T20:33:33Z",
"readyAt": "2026-03-21T20:33:33Z",
"deliveredAt": null,
"waitTimeSecs": 3,
"totalPrepSecs": 4,
"cookTimeSecs": 0,
"eventTime": "2026-03-21T20:33:26Z",
"receivedAt": "2026-03-21T20:33:26.494Z",
"processed": true
},
{
"id": 22,
"orderId": "TEST-ORD-001",
"kitchenTicketId": "KT-TEST-001",
"storeId": "US-CHI-042",
"region": "US_CENTRAL",
"eventType": "ITEM_COOKED",
"station": "GRILL",
"staffId": "STAFF-CHI-07",
"itemSku": "GB-BURGER-DBL",
"itemName": "Double Burger",
"quantity": 1,
"ticketPrintedAt": "2026-03-21T20:33:12Z",
"prepStartedAt": "2026-03-21T20:33:15Z",
"cookStartedAt": "2026-03-21T20:33:20Z",
"readyAt": "2026-03-21T20:33:20Z",
"deliveredAt": null,
"waitTimeSecs": 3,
"totalPrepSecs": 5,
"cookTimeSecs": 0,
"eventTime": "2026-03-21T20:33:12Z",
"receivedAt": "2026-03-21T20:33:12.777Z",
"processed": true
}
],
"pageable": {
"pageNumber": 0,
"pageSize": 5,
"sort": {
"empty": false,
"sorted": true,
"unsorted": false
},
"offset": 0,
"paged": true,
"unpaged": false
},
"totalPages": 6,
"totalElements": 26,
"last": false,
"size": 5,
"number": 0,
"sort": {
"empty": false,
"sorted": true,
"unsorted": false
},
"numberOfElements": 5,
"first": true,
"empty": false
},
"timestamp": 1774125250178
}

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
✓  All events fired!

Check the UIs to confirm data has flowed through:
http://localhost:7081/home              Dashboard KPIs
http://localhost:7081/sales/summary     PII-stripped sales (5 new rows)
http://localhost:7081/sales/pii         Full PII order events
http://localhost:7081/kitchen/events    Raw kitchen events
http://localhost:7081/kitchen/metrics   Aggregated metrics
http://localhost:15672                  RabbitMQ Management UI

Binits-MacBook-Pro:globalbite binitdatta$ 

