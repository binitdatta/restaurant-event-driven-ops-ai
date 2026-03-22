package com.globalbite.messaging.consumer;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.globalbite.model.event.*;
import com.globalbite.repository.event.KitchenEventRepository;
import com.globalbite.repository.event.OrderEventRepository;
import com.globalbite.service.summary.SalesSummaryService;
import com.globalbite.service.summary.KitchenMetricsAggregatorService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.amqp.rabbit.annotation.RabbitListener;
import org.springframework.messaging.handler.annotation.Payload;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.Map;

/**
 * RabbitMQ consumers — one listener method per queue.
 * Each consumer: parses the message → persists to raw event table → triggers summarisation.
 */
@Component
@Slf4j
@RequiredArgsConstructor
public class OrderEventConsumer {


    private final OrderEventRepository orderEventRepo;
    private final KitchenEventRepository kitchenEventRepo;
    private final SalesSummaryService salesSummaryService;
    private final KitchenMetricsAggregatorService kitchenMetricsService;
    private final ObjectMapper objectMapper;


    // ── 1. ORDER PLACED ──────────────────────────────────────────────────────
    @RabbitListener(queues = "${globalbite.rabbitmq.queue.order-placed}")
    @Transactional
    public void onOrderPlaced(@Payload Map<String, Object> payload) {
        log.info("[CONSUMER] ORDER_PLACED orderId={}", payload.get("orderId"));
        try {
            OrderEvent event = OrderEvent.builder()
                .orderId(str(payload, "orderId"))
                .correlationId(str(payload, "correlationId"))
                .eventType(EventType.ORDER_PLACED)
                .storeId(str(payload, "storeId"))
                .storeName(str(payload, "storeName"))
                .countryCode(str(payload, "countryCode"))
                .city(str(payload, "city"))
                .region(enumVal(payload, "region", Region.class))
                .channel(enumVal(payload, "channel", OrderChannel.class))
                .posTerminalId(str(payload, "posTerminalId"))
                .kioskId(str(payload, "kioskId"))
                .partnerOrderRef(str(payload, "partnerOrderRef"))
                .customerId(str(payload, "customerId"))
                .customerName(str(payload, "customerName"))
                .customerEmail(str(payload, "customerEmail"))
                .customerPhone(str(payload, "customerPhone"))
                .deliveryAddress(str(payload, "deliveryAddress"))
                .subtotalAmount(decimal(payload, "subtotalAmount"))
                .taxAmount(decimal(payload, "taxAmount"))
                .discountAmount(decimal(payload, "discountAmount"))
                .totalAmount(decimal(payload, "totalAmount"))
                .currencyCode(str(payload, "currencyCode"))
                .itemCount(intVal(payload, "itemCount"))
                .itemsJson(str(payload, "itemsJson"))
                .eventTime(instant(payload, "eventTime"))
                .rawPayload(objectMapper.writeValueAsString(payload))
                .processed(false)
                .build();

            orderEventRepo.save(event);
            log.info("[CONSUMER] ORDER_PLACED persisted id={} orderId={}", event.getId(), event.getOrderId());
        } catch (Exception e) {
            log.error("[CONSUMER] ORDER_PLACED failed: {}", e.getMessage(), e);
        }
    }

    // ── 2. PAYMENT ACCEPTED ──────────────────────────────────────────────────
    @RabbitListener(queues = "${globalbite.rabbitmq.queue.payment-accepted}")
    @Transactional
    public void onPaymentAccepted(@Payload Map<String, Object> payload) {
        log.info("[CONSUMER] PAYMENT_ACCEPTED orderId={}", payload.get("orderId"));
        try {
            // Find the matching ORDER_PLACED event and update payment fields
            orderEventRepo.findByOrderIdAndEventType(str(payload,"orderId"), EventType.ORDER_PLACED)
                .ifPresent(existing -> {
                    existing.setPaymentMethod(str(payload, "paymentMethod"));
                    existing.setPaymentReference(str(payload, "paymentReference"));
                    orderEventRepo.save(existing);
                });

            // Also store a discrete PAYMENT_ACCEPTED event row
            OrderEvent payEvent = OrderEvent.builder()
                .orderId(str(payload, "orderId"))
                .correlationId(str(payload, "correlationId"))
                .eventType(EventType.PAYMENT_ACCEPTED)
                .storeId(str(payload, "storeId"))
                .region(enumVal(payload, "region", Region.class))
                .paymentMethod(str(payload, "paymentMethod"))
                .paymentReference(str(payload, "paymentReference"))
                .totalAmount(decimal(payload, "totalAmount"))
                .currencyCode(str(payload, "currencyCode"))
                .eventTime(instant(payload, "eventTime"))
                .processed(false)
                .build();
            orderEventRepo.save(payEvent);
        } catch (Exception e) {
            log.error("[CONSUMER] PAYMENT_ACCEPTED failed: {}", e.getMessage(), e);
        }
    }

    // ── 3. ORDER SENT TO KITCHEN ─────────────────────────────────────────────
    @RabbitListener(queues = "${globalbite.rabbitmq.queue.order-sent-kitchen}")
    @Transactional
    public void onOrderSentToKitchen(@Payload Map<String, Object> payload) {
        log.info("[CONSUMER] ORDER_SENT_KITCHEN orderId={}", payload.get("orderId"));
        try {
            KitchenEvent ke = KitchenEvent.builder()
                .orderId(str(payload, "orderId"))
                .kitchenTicketId(str(payload, "kitchenTicketId"))
                .storeId(str(payload, "storeId"))
                .region(enumVal(payload, "region", Region.class))
                .eventType(EventType.ORDER_SENT_TO_KITCHEN)
                .station(str(payload, "station"))
                .itemSku(str(payload, "itemSku"))
                .itemName(str(payload, "itemName"))
                .quantity(intVal(payload, "quantity"))
                .ticketPrintedAt(instant(payload, "ticketPrintedAt"))
                .eventTime(instant(payload, "eventTime"))
                .processed(false)
                .build();
            kitchenEventRepo.save(ke);
        } catch (Exception e) {
            log.error("[CONSUMER] ORDER_SENT_KITCHEN failed: {}", e.getMessage(), e);
        }
    }

    // ── 4. ITEM BEING PREPARED ───────────────────────────────────────────────
    @RabbitListener(queues = "${globalbite.rabbitmq.queue.item-prepared}")
    @Transactional
    public void onItemBeingPrepared(@Payload Map<String, Object> payload) {
        log.info("[CONSUMER] ITEM_PREPARED orderId={}", payload.get("orderId"));
        try {
            kitchenEventRepo.findByOrderIdAndStation(str(payload,"orderId"), str(payload,"station"))
                .ifPresentOrElse(existing -> {
                    existing.setEventType(EventType.ITEM_BEING_PREPARED);
                    existing.setPrepStartedAt(instant(payload, "prepStartedAt"));
                    existing.setStaffId(str(payload, "staffId"));
                    // calculate wait time
                    if (existing.getTicketPrintedAt() != null && existing.getPrepStartedAt() != null) {
                        existing.setWaitTimeSecs(
                            existing.getPrepStartedAt().getEpochSecond() - existing.getTicketPrintedAt().getEpochSecond());
                    }
                    kitchenEventRepo.save(existing);
                }, () -> {
                    KitchenEvent ke = KitchenEvent.builder()
                        .orderId(str(payload, "orderId"))
                        .kitchenTicketId(str(payload, "kitchenTicketId"))
                        .storeId(str(payload, "storeId"))
                        .region(enumVal(payload, "region", Region.class))
                        .eventType(EventType.ITEM_BEING_PREPARED)
                        .station(str(payload, "station"))
                        .staffId(str(payload, "staffId"))
                        .itemSku(str(payload, "itemSku"))
                        .quantity(intVal(payload, "quantity"))
                        .prepStartedAt(instant(payload, "prepStartedAt"))
                        .eventTime(instant(payload, "eventTime"))
                        .processed(false)
                        .build();
                    kitchenEventRepo.save(ke);
                });
        } catch (Exception e) {
            log.error("[CONSUMER] ITEM_PREPARED failed: {}", e.getMessage(), e);
        }
    }

    // ── 5. ITEM COOKED ───────────────────────────────────────────────────────
    @RabbitListener(queues = "${globalbite.rabbitmq.queue.item-cooked}")
    @Transactional
    public void onItemCooked(@Payload Map<String, Object> payload) {
        log.info("[CONSUMER] ITEM_COOKED orderId={}", payload.get("orderId"));
        try {
            kitchenEventRepo.findByOrderIdAndStation(str(payload,"orderId"), str(payload,"station"))
                .ifPresent(existing -> {
                    existing.setEventType(EventType.ITEM_COOKED);
                    existing.setCookStartedAt(instant(payload, "cookStartedAt"));
                    existing.setReadyAt(instant(payload, "readyAt"));
                    // compute cook time
                    if (existing.getCookStartedAt() != null && existing.getReadyAt() != null) {
                        existing.setCookTimeSecs(
                            existing.getReadyAt().getEpochSecond() - existing.getCookStartedAt().getEpochSecond());
                    }
                    // compute total prep time
                    if (existing.getPrepStartedAt() != null && existing.getReadyAt() != null) {
                        existing.setTotalPrepSecs(
                            existing.getReadyAt().getEpochSecond() - existing.getPrepStartedAt().getEpochSecond());
                    }
                    existing.setProcessed(true);
                    kitchenEventRepo.save(existing);
                    // Trigger async metrics aggregation for the store+date
                    kitchenMetricsService.aggregateAsync(existing.getStoreId(),
                        existing.getReadyAt() != null ? existing.getReadyAt() : Instant.now());
                });
        } catch (Exception e) {
            log.error("[CONSUMER] ITEM_COOKED failed: {}", e.getMessage(), e);
        }
    }

    // ── 6. ORDER DELIVERED ───────────────────────────────────────────────────
    @RabbitListener(queues = "${globalbite.rabbitmq.queue.order-delivered}")
    @Transactional
    public void onOrderDelivered(@Payload Map<String, Object> payload) {
        log.info("[CONSUMER] ORDER_DELIVERED orderId={}", payload.get("orderId"));
        try {
            OrderEvent deliveryEvent = OrderEvent.builder()
                .orderId(str(payload, "orderId"))
                .correlationId(str(payload, "correlationId"))
                .eventType(EventType.ORDER_DELIVERED)
                .storeId(str(payload, "storeId"))
                .region(enumVal(payload, "region", Region.class))
                .channel(enumVal(payload, "channel", OrderChannel.class))
                .partnerOrderRef(str(payload, "partnerOrderRef"))
                .eventTime(instant(payload, "eventTime"))
                .processed(true)
                .build();
            orderEventRepo.save(deliveryEvent);

            // Trigger PII-stripped summary creation
            salesSummaryService.buildSummaryForOrder(str(payload, "orderId"),
                instant(payload, "deliveredAt"));
        } catch (Exception e) {
            log.error("[CONSUMER] ORDER_DELIVERED failed: {}", e.getMessage(), e);
        }
    }

    // ── helpers ──────────────────────────────────────────────────────────────
    private String str(Map<String, Object> m, String key) {
        Object v = m.get(key);
        return v == null ? null : v.toString();
    }

    private Integer intVal(Map<String, Object> m, String key) {
        Object v = m.get(key);
        if (v == null) return null;
        if (v instanceof Number n) return n.intValue();
        try { return Integer.parseInt(v.toString()); } catch (Exception e) { return null; }
    }

    private BigDecimal decimal(Map<String, Object> m, String key) {
        Object v = m.get(key);
        if (v == null) return null;
        try { return new BigDecimal(v.toString()); } catch (Exception e) { return null; }
    }

    private Instant instant(Map<String, Object> m, String key) {
        Object v = m.get(key);
        if (v == null) return null;
        try { return Instant.parse(v.toString()); } catch (Exception e) { return Instant.now(); }
    }

    private <E extends Enum<E>> E enumVal(Map<String, Object> m, String key, Class<E> type) {
        Object v = m.get(key);
        if (v == null) return null;
        try { return Enum.valueOf(type, v.toString()); } catch (Exception e) { return null; }
    }
}
