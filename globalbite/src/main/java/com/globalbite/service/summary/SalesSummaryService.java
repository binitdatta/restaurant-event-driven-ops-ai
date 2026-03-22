package com.globalbite.service.summary;

import com.globalbite.dto.KitchenSearchCriteria;
import com.globalbite.dto.SalesSearchCriteria;
import com.globalbite.dto.SalesSummaryDto;
import com.globalbite.model.event.EventType;
import com.globalbite.model.event.OrderEvent;
import com.globalbite.model.event.Region;
import com.globalbite.model.event.OrderChannel;
import com.globalbite.model.summary.SalesSummary;
import com.globalbite.repository.event.OrderEventRepository;
import com.globalbite.repository.summary.SalesSummaryRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneOffset;
import java.util.HexFormat;
import java.util.Optional;

/**
 * Builds PII-stripped {@link SalesSummary} records from raw {@link OrderEvent} data.
 *
 * PII fields removed:  customerName, customerEmail, customerPhone, deliveryAddress.
 * PII fields hashed:   customerId → customerHash (SHA-256, one-way).
 */
@Service
@Slf4j
@RequiredArgsConstructor
public class SalesSummaryService {

    private final OrderEventRepository orderEventRepo;
    private final SalesSummaryRepository salesSummaryRepo;


    // ── Build / Upsert summary from raw event data ───────────────────────────
    @Transactional
    public void buildSummaryForOrder(String orderId, Instant deliveredAt) {
        // Skip if already summarised
        if (salesSummaryRepo.findByOrderId(orderId).isPresent()) {
            log.debug("[SUMMARY] Already exists for orderId={}", orderId);
            return;
        }

        // Load the ORDER_PLACED event (has the full order data incl PII)
        Optional<OrderEvent> placedOpt = orderEventRepo
            .findByOrderIdAndEventType(orderId, EventType.ORDER_PLACED);

        if (placedOpt.isEmpty()) {
            log.warn("[SUMMARY] No ORDER_PLACED event found for orderId={}", orderId);
            return;
        }

        OrderEvent placed = placedOpt.get();

        // Load the PAYMENT_ACCEPTED event to get payment method
        Optional<OrderEvent> paymentOpt = orderEventRepo
            .findByOrderIdAndEventType(orderId, EventType.PAYMENT_ACCEPTED);

        String paymentMethod = paymentOpt.map(OrderEvent::getPaymentMethod)
            .orElse(placed.getPaymentMethod());

        // Compute fulfilment time
        Long fulfilmentSecs = null;
        if (placed.getEventTime() != null && deliveredAt != null) {
            fulfilmentSecs = deliveredAt.getEpochSecond() - placed.getEventTime().getEpochSecond();
        }

        SalesSummary summary = SalesSummary.builder()
            .orderId(orderId)
            .storeId(placed.getStoreId())
            .storeName(placed.getStoreName())
            .countryCode(placed.getCountryCode())
            .city(placed.getCity())
            .region(placed.getRegion())
            .channel(placed.getChannel())
            // PII stripped — only hash retained
            .customerHash(hashCustomerId(placed.getCustomerId()))
            .customerTier(deriveCustomerTier(placed.getCustomerId()))
            // Financials
            .subtotalAmount(placed.getSubtotalAmount())
            .taxAmount(placed.getTaxAmount())
            .discountAmount(placed.getDiscountAmount())
            .totalAmount(placed.getTotalAmount())
            .currencyCode(placed.getCurrencyCode())
            .paymentMethod(paymentMethod)
            // Items
            .itemCount(placed.getItemCount())
            .itemSkusCsv(extractSkusCsv(placed.getItemsJson()))
            // Timing
            .saleDate(placed.getEventTime() != null
                ? placed.getEventTime().atZone(ZoneOffset.UTC).toLocalDate()
                : LocalDate.now())
            .orderPlacedAt(placed.getEventTime())
            .orderDeliveredAt(deliveredAt)
            .fulfilmentSecs(fulfilmentSecs)
            .orderStatus("DELIVERED")
            .build();

        salesSummaryRepo.save(summary);
        log.info("[SUMMARY] Created for orderId={} store={}", orderId, placed.getStoreId());

        // Mark the source event as processed
        placed.setProcessed(true);
        orderEventRepo.save(placed);
    }

    // ── Queries ───────────────────────────────────────────────────────────────
    @Transactional(readOnly = true)
    public Page<SalesSummary> search(SalesSearchCriteria c, Pageable pageable) {
        Region region = c.getRegion() != null ? Region.valueOf(c.getRegion()) : null;
        OrderChannel channel = c.getChannel() != null ? OrderChannel.valueOf(c.getChannel()) : null;
        return salesSummaryRepo.search(
            c.getStoreId(), region, channel, c.getCountryCode(),
            c.getFromDate(), c.getToDate(), c.getOrderStatus(),
            c.getPaymentMethod(), c.getMinAmount(), c.getMaxAmount(), pageable
        );
    }

    @Transactional(readOnly = true)
    public Page<SalesSummary> findAll(Pageable pageable) {
        return salesSummaryRepo.findAll(pageable);
    }

    @Transactional(readOnly = true)
    public Optional<SalesSummary> findByOrderId(String orderId) {
        return salesSummaryRepo.findByOrderId(orderId);
    }

    // ── Today's KPIs ──────────────────────────────────────────────────────────
    public BigDecimal totalRevenueToday() {
        return salesSummaryRepo.sumTotalByDate(LocalDate.now());
    }

    public long totalOrdersToday() {
        return salesSummaryRepo.countByDate(LocalDate.now());
    }

    // ── PII helpers ───────────────────────────────────────────────────────────
    private String hashCustomerId(String customerId) {
        if (customerId == null || customerId.isBlank()) return "GUEST";
        try {
            MessageDigest digest = MessageDigest.getInstance("SHA-256");
            byte[] hash = digest.digest(customerId.getBytes(StandardCharsets.UTF_8));
            return HexFormat.of().formatHex(hash);
        } catch (Exception e) {
            return "HASH_ERROR";
        }
    }

    private String deriveCustomerTier(String customerId) {
        if (customerId == null || customerId.isBlank()) return "GUEST";
        // In a real system this would be a loyalty-service lookup.
        // Here we deterministically assign from hash for demo purposes.
        int code = Math.abs(customerId.hashCode() % 4);
        return switch (code) {
            case 0 -> "GOLD";
            case 1 -> "SILVER";
            case 2 -> "STANDARD";
            default -> "GUEST";
        };
    }

    private String extractSkusCsv(String itemsJson) {
        if (itemsJson == null || itemsJson.isBlank()) return "";
        // Simple extraction — in production use ObjectMapper to parse the JSON array
        return itemsJson.replaceAll("(?i)\"sku\"\\s*:\\s*\"([^\"]+)\"", "$1")
            .replaceAll("[^A-Z0-9,_-]", "")
            .replaceAll(",+", ",")
            .replaceAll("^,|,$", "");
    }
}
