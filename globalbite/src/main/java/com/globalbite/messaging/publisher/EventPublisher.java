package com.globalbite.messaging.publisher;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.amqp.rabbit.core.RabbitTemplate;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

@Service
public class EventPublisher {

    private static final Logger log = LoggerFactory.getLogger(EventPublisher.class);

    private final RabbitTemplate rabbitTemplate;

    @Value("${globalbite.rabbitmq.exchange.orders}")   private String ordersExchange;
    @Value("${globalbite.rabbitmq.exchange.kitchen}")  private String kitchenExchange;
    @Value("${globalbite.rabbitmq.exchange.payments}") private String paymentsExchange;

    @Value("${globalbite.rabbitmq.routing-key.order-placed}")       private String rkOrderPlaced;
    @Value("${globalbite.rabbitmq.routing-key.payment-accepted}")   private String rkPaymentAccepted;
    @Value("${globalbite.rabbitmq.routing-key.order-sent-kitchen}") private String rkOrderSentKitchen;
    @Value("${globalbite.rabbitmq.routing-key.item-prepared}")      private String rkItemPrepared;
    @Value("${globalbite.rabbitmq.routing-key.item-cooked}")        private String rkItemCooked;
    @Value("${globalbite.rabbitmq.routing-key.order-delivered}")    private String rkOrderDelivered;
    @Value("${globalbite.rabbitmq.routing-key.kitchen-metrics}")    private String rkKitchenMetrics;

    public EventPublisher(RabbitTemplate rabbitTemplate) {
        this.rabbitTemplate = rabbitTemplate;
    }

    public void publishOrderPlaced(Object payload)      { publish(ordersExchange,   rkOrderPlaced,       payload, "ORDER_PLACED"); }
    public void publishPaymentAccepted(Object payload)  { publish(paymentsExchange, rkPaymentAccepted,   payload, "PAYMENT_ACCEPTED"); }
    public void publishOrderSentToKitchen(Object payload){ publish(kitchenExchange, rkOrderSentKitchen,  payload, "ORDER_SENT_KITCHEN"); }
    public void publishItemBeingPrepared(Object payload){ publish(kitchenExchange,  rkItemPrepared,      payload, "ITEM_PREPARED"); }
    public void publishItemCooked(Object payload)       { publish(kitchenExchange,  rkItemCooked,        payload, "ITEM_COOKED"); }
    public void publishOrderDelivered(Object payload)   { publish(ordersExchange,   rkOrderDelivered,    payload, "ORDER_DELIVERED"); }
    public void publishKitchenMetrics(Object payload)   { publish(kitchenExchange,  rkKitchenMetrics,    payload, "KITCHEN_METRICS"); }

    private void publish(String exchange, String routingKey, Object payload, String eventLabel) {
        try {
            rabbitTemplate.convertAndSend(exchange, routingKey, payload);
            log.info("[MQ PUBLISH] event={} exchange={} routingKey={}", eventLabel, exchange, routingKey);
        } catch (Exception ex) {
            log.error("[MQ PUBLISH FAIL] event={} error={}", eventLabel, ex.getMessage(), ex);
            throw new RuntimeException("Failed to publish event: " + eventLabel, ex);
        }
    }
}