package com.globalbite.config;

import org.springframework.amqp.core.*;
import org.springframework.amqp.rabbit.config.SimpleRabbitListenerContainerFactory;
import org.springframework.amqp.rabbit.connection.ConnectionFactory;
import org.springframework.amqp.rabbit.core.RabbitTemplate;
import org.springframework.amqp.support.converter.Jackson2JsonMessageConverter;
import org.springframework.amqp.support.converter.MessageConverter;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class RabbitMQConfig {

    // ── Exchange names ───────────────────────────────────────
    @Value("${globalbite.rabbitmq.exchange.orders}")   private String ordersExchange;
    @Value("${globalbite.rabbitmq.exchange.kitchen}")  private String kitchenExchange;
    @Value("${globalbite.rabbitmq.exchange.payments}") private String paymentsExchange;

    // ── Queue names ──────────────────────────────────────────
    @Value("${globalbite.rabbitmq.queue.order-placed}")       private String qOrderPlaced;
    @Value("${globalbite.rabbitmq.queue.payment-accepted}")   private String qPaymentAccepted;
    @Value("${globalbite.rabbitmq.queue.order-sent-kitchen}") private String qOrderSentKitchen;
    @Value("${globalbite.rabbitmq.queue.item-prepared}")      private String qItemPrepared;
    @Value("${globalbite.rabbitmq.queue.item-cooked}")        private String qItemCooked;
    @Value("${globalbite.rabbitmq.queue.order-delivered}")    private String qOrderDelivered;
    @Value("${globalbite.rabbitmq.queue.kitchen-metrics}")    private String qKitchenMetrics;

    // ── Routing keys ────────────────────────────────────────
    @Value("${globalbite.rabbitmq.routing-key.order-placed}")       private String rkOrderPlaced;
    @Value("${globalbite.rabbitmq.routing-key.payment-accepted}")   private String rkPaymentAccepted;
    @Value("${globalbite.rabbitmq.routing-key.order-sent-kitchen}") private String rkOrderSentKitchen;
    @Value("${globalbite.rabbitmq.routing-key.item-prepared}")      private String rkItemPrepared;
    @Value("${globalbite.rabbitmq.routing-key.item-cooked}")        private String rkItemCooked;
    @Value("${globalbite.rabbitmq.routing-key.order-delivered}")    private String rkOrderDelivered;
    @Value("${globalbite.rabbitmq.routing-key.kitchen-metrics}")    private String rkKitchenMetrics;

    // ── Topic Exchanges ──────────────────────────────────────
    @Bean TopicExchange ordersTopicExchange()   { return new TopicExchange(ordersExchange, true, false); }
    @Bean TopicExchange kitchenTopicExchange()  { return new TopicExchange(kitchenExchange, true, false); }
    @Bean TopicExchange paymentsTopicExchange() { return new TopicExchange(paymentsExchange, true, false); }

    // ── Queues (durable) ────────────────────────────────────
    @Bean Queue queueOrderPlaced()      { return QueueBuilder.durable(qOrderPlaced).build(); }
    @Bean Queue queuePaymentAccepted()  { return QueueBuilder.durable(qPaymentAccepted).build(); }
    @Bean Queue queueOrderSentKitchen() { return QueueBuilder.durable(qOrderSentKitchen).build(); }
    @Bean Queue queueItemPrepared()     { return QueueBuilder.durable(qItemPrepared).build(); }
    @Bean Queue queueItemCooked()       { return QueueBuilder.durable(qItemCooked).build(); }
    @Bean Queue queueOrderDelivered()   { return QueueBuilder.durable(qOrderDelivered).build(); }
    @Bean Queue queueKitchenMetrics()   { return QueueBuilder.durable(qKitchenMetrics).build(); }

    // ── Bindings ─────────────────────────────────────────────
    @Bean Binding bindOrderPlaced()      { return BindingBuilder.bind(queueOrderPlaced()).to(ordersTopicExchange()).with(rkOrderPlaced); }
    @Bean Binding bindPaymentAccepted()  { return BindingBuilder.bind(queuePaymentAccepted()).to(paymentsTopicExchange()).with(rkPaymentAccepted); }
    @Bean Binding bindOrderSentKitchen() { return BindingBuilder.bind(queueOrderSentKitchen()).to(kitchenTopicExchange()).with(rkOrderSentKitchen); }
    @Bean Binding bindItemPrepared()     { return BindingBuilder.bind(queueItemPrepared()).to(kitchenTopicExchange()).with(rkItemPrepared); }
    @Bean Binding bindItemCooked()       { return BindingBuilder.bind(queueItemCooked()).to(kitchenTopicExchange()).with(rkItemCooked); }
    @Bean Binding bindOrderDelivered()   { return BindingBuilder.bind(queueOrderDelivered()).to(ordersTopicExchange()).with(rkOrderDelivered); }
    @Bean Binding bindKitchenMetrics()   { return BindingBuilder.bind(queueKitchenMetrics()).to(kitchenTopicExchange()).with(rkKitchenMetrics); }

    // ── JSON Message Converter ───────────────────────────────
    @Bean
    public MessageConverter jsonMessageConverter() {
        return new Jackson2JsonMessageConverter();
    }

    @Bean
    public RabbitTemplate rabbitTemplate(ConnectionFactory connectionFactory) {
        RabbitTemplate template = new RabbitTemplate(connectionFactory);
        template.setMessageConverter(jsonMessageConverter());
        return template;
    }

    @Bean
    public SimpleRabbitListenerContainerFactory rabbitListenerContainerFactory(
            ConnectionFactory connectionFactory) {
        SimpleRabbitListenerContainerFactory factory = new SimpleRabbitListenerContainerFactory();
        factory.setConnectionFactory(connectionFactory);
        factory.setMessageConverter(jsonMessageConverter());
        factory.setConcurrentConsumers(3);
        factory.setMaxConcurrentConsumers(10);
        return factory;
    }
}
