package com.globalbite.controller.api;

import com.globalbite.dto.*;
import com.globalbite.messaging.publisher.EventPublisher;
import com.globalbite.model.event.OrderEvent;
import com.globalbite.model.event.KitchenEvent;
import com.globalbite.model.summary.KitchenMetrics;
import com.globalbite.model.summary.SalesSummary;
import com.globalbite.service.event.DashboardService;
import com.globalbite.service.event.OrderEventService;
import com.globalbite.service.summary.KitchenMetricsAggregatorService;
import com.globalbite.service.summary.SalesSummaryService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api")
public class EventApiController {

    private static final Logger log = LoggerFactory.getLogger(EventApiController.class);

    private final EventPublisher publisher;
    private final OrderEventService orderEventService;
    private final SalesSummaryService salesSummaryService;
    private final KitchenMetricsAggregatorService kitchenMetricsService;
    private final DashboardService dashboardService;

    public EventApiController(EventPublisher publisher, OrderEventService orderEventService, SalesSummaryService salesSummaryService, KitchenMetricsAggregatorService kitchenMetricsService, DashboardService dashboardService) {
        this.publisher = publisher;
        this.orderEventService = orderEventService;
        this.salesSummaryService = salesSummaryService;
        this.kitchenMetricsService = kitchenMetricsService;
        this.dashboardService = dashboardService;
    }


    // ── Event ingestion ──────────────────────────────────────
    @PostMapping("/events/order-placed")
    public ResponseEntity<ApiResponse<String>> publishOrderPlaced(@RequestBody Map<String, Object> payload) {
        log.info("[API] /events/order-placed orderId={}", payload.get("orderId"));
        publisher.publishOrderPlaced(payload);
        return ResponseEntity.accepted().body(
                ApiResponse.ok("queued", "ORDER_PLACED event queued for orderId=" + payload.get("orderId")));
    }

    @PostMapping("/events/payment-accepted")
    public ResponseEntity<ApiResponse<String>> publishPaymentAccepted(@RequestBody Map<String, Object> payload) {
        publisher.publishPaymentAccepted(payload);
        return ResponseEntity.accepted().body(ApiResponse.ok("queued", "PAYMENT_ACCEPTED queued"));
    }

    @PostMapping("/events/order-sent-kitchen")
    public ResponseEntity<ApiResponse<String>> publishOrderSentKitchen(@RequestBody Map<String, Object> payload) {
        publisher.publishOrderSentToKitchen(payload);
        return ResponseEntity.accepted().body(ApiResponse.ok("queued", "ORDER_SENT_KITCHEN queued"));
    }

    @PostMapping("/events/item-prepared")
    public ResponseEntity<ApiResponse<String>> publishItemPrepared(@RequestBody Map<String, Object> payload) {
        publisher.publishItemBeingPrepared(payload);
        return ResponseEntity.accepted().body(ApiResponse.ok("queued", "ITEM_PREPARED queued"));
    }

    @PostMapping("/events/item-cooked")
    public ResponseEntity<ApiResponse<String>> publishItemCooked(@RequestBody Map<String, Object> payload) {
        publisher.publishItemCooked(payload);
        return ResponseEntity.accepted().body(ApiResponse.ok("queued", "ITEM_COOKED queued"));
    }

    @PostMapping("/events/order-delivered")
    public ResponseEntity<ApiResponse<String>> publishOrderDelivered(@RequestBody Map<String, Object> payload) {
        publisher.publishOrderDelivered(payload);
        return ResponseEntity.accepted().body(ApiResponse.ok("queued", "ORDER_DELIVERED queued"));
    }

    // ── Raw event queries ────────────────────────────────────
    @GetMapping("/events/orders")
    public ResponseEntity<ApiResponse<Page<OrderEvent>>> getOrderEvents(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        Page<OrderEvent> data = orderEventService.findAllOrderEvents(
                PageRequest.of(page, size, Sort.by("eventTime").descending()));
        return ResponseEntity.ok(ApiResponse.ok(data, "Order events retrieved"));
    }

    @GetMapping("/events/orders/{orderId}")
    public ResponseEntity<ApiResponse<?>> getOrderEventsByOrderId(@PathVariable String orderId) {
        return ResponseEntity.ok(ApiResponse.ok(
                orderEventService.findByOrderId(orderId), "Events for orderId=" + orderId));
    }

    @PostMapping("/events/orders/search")
    public ResponseEntity<ApiResponse<Page<OrderEvent>>> searchOrderEvents(
            @RequestBody SalesSearchCriteria criteria,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        Page<OrderEvent> result = orderEventService.searchWithPii(criteria,
                PageRequest.of(page, size, Sort.by("eventTime").descending()));
        return ResponseEntity.ok(ApiResponse.ok(result, "Search complete"));
    }

    @GetMapping("/events/kitchen")
    public ResponseEntity<ApiResponse<Page<KitchenEvent>>> getKitchenEvents(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        Page<KitchenEvent> data = orderEventService.findAllKitchenEvents(
                PageRequest.of(page, size, Sort.by("eventTime").descending()));
        return ResponseEntity.ok(ApiResponse.ok(data, "Kitchen events retrieved"));
    }

    // ── Sales summary ────────────────────────────────────────
    @GetMapping("/sales/summary")
    public ResponseEntity<ApiResponse<Page<SalesSummary>>> getSalesSummary(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        Page<SalesSummary> data = salesSummaryService.findAll(
                PageRequest.of(page, size, Sort.by("orderPlacedAt").descending()));
        return ResponseEntity.ok(ApiResponse.ok(data, "Sales summary retrieved"));
    }

    @PostMapping("/sales/summary/search")
    public ResponseEntity<ApiResponse<Page<SalesSummary>>> searchSales(
            @RequestBody SalesSearchCriteria criteria,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        Page<SalesSummary> result = salesSummaryService.search(criteria,
                PageRequest.of(page, size, Sort.by("orderPlacedAt").descending()));
        return ResponseEntity.ok(ApiResponse.ok(result, "Sales search complete"));
    }

    // ── Kitchen metrics ──────────────────────────────────────
    @GetMapping("/kitchen/metrics")
    public ResponseEntity<ApiResponse<Page<KitchenMetrics>>> getKitchenMetrics(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        Page<KitchenMetrics> data = kitchenMetricsService.findAll(
                PageRequest.of(page, size, Sort.by("metricDate").descending()));
        return ResponseEntity.ok(ApiResponse.ok(data, "Kitchen metrics retrieved"));
    }

    @PostMapping("/kitchen/metrics/search")
    public ResponseEntity<ApiResponse<Page<KitchenMetrics>>> searchKitchenMetrics(
            @RequestBody KitchenSearchCriteria criteria,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        Page<KitchenMetrics> result = kitchenMetricsService.search(criteria,
                PageRequest.of(page, size, Sort.by("metricDate").descending()));
        return ResponseEntity.ok(ApiResponse.ok(result, "Kitchen metrics search complete"));
    }

    // ── Dashboard ────────────────────────────────────────────
    @GetMapping("/dashboard/metrics")
    public ResponseEntity<ApiResponse<DashboardMetrics>> getDashboardMetrics() {
        return ResponseEntity.ok(ApiResponse.ok(
                dashboardService.buildDashboardMetrics(), "Dashboard metrics retrieved"));
    }
}