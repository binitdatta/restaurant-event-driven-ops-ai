package com.globalbite.model.event;

import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.CreationTimestamp;

import java.math.BigDecimal;
import java.time.Instant;

/**
 * Raw order event record — contains full PII.
 * Only accessible to authorised management staff.
 * Used as the source of truth for the PII-stripped summary tables.
 */
@Entity
@Table(name = "gb_order_events", indexes = {
    @Index(name = "idx_oe_order_id",     columnList = "order_id"),
    @Index(name = "idx_oe_event_type",   columnList = "event_type"),
    @Index(name = "idx_oe_store_id",     columnList = "store_id"),
    @Index(name = "idx_oe_event_time",   columnList = "event_time"),
    @Index(name = "idx_oe_channel",      columnList = "channel"),
    @Index(name = "idx_oe_region",       columnList = "region")
})
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class OrderEvent {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    /** Correlation ID that links all events for one order */
    @Column(name = "order_id", nullable = false, length = 64)
    private String orderId;

    @Column(name = "correlation_id", length = 64)
    private String correlationId;

    @Enumerated(EnumType.STRING)
    @Column(name = "event_type", nullable = false, length = 40)
    private EventType eventType;

    // ── Store / Location ──────────────────────────────────────
    @Column(name = "store_id", nullable = false, length = 20)
    private String storeId;

    @Column(name = "store_name", length = 120)
    private String storeName;

    @Column(name = "country_code", length = 3)
    private String countryCode;

    @Column(name = "city", length = 80)
    private String city;

    @Enumerated(EnumType.STRING)
    @Column(name = "region", length = 30)
    private Region region;

    // ── Channel ───────────────────────────────────────────────
    @Enumerated(EnumType.STRING)
    @Column(name = "channel", length = 30)
    private OrderChannel channel;

    @Column(name = "pos_terminal_id", length = 30)
    private String posTerminalId;

    @Column(name = "kiosk_id", length = 30)
    private String kioskId;

    @Column(name = "partner_order_ref", length = 80)
    private String partnerOrderRef;

    // ── PII Customer Fields ───────────────────────────────────
    @Column(name = "customer_id", length = 64)
    private String customerId;             // hashed in summary

    @Column(name = "customer_name", length = 120)
    private String customerName;           // stripped in summary

    @Column(name = "customer_email", length = 180)
    private String customerEmail;          // stripped in summary

    @Column(name = "customer_phone", length = 30)
    private String customerPhone;          // stripped in summary

    @Column(name = "delivery_address", columnDefinition = "TEXT")
    private String deliveryAddress;        // stripped in summary

    // ── Order Financials ──────────────────────────────────────
    @Column(name = "subtotal_amount", precision = 12, scale = 2)
    private BigDecimal subtotalAmount;

    @Column(name = "tax_amount", precision = 10, scale = 2)
    private BigDecimal taxAmount;

    @Column(name = "discount_amount", precision = 10, scale = 2)
    private BigDecimal discountAmount;

    @Column(name = "total_amount", precision = 12, scale = 2)
    private BigDecimal totalAmount;

    @Column(name = "currency_code", length = 5)
    private String currencyCode;

    @Column(name = "payment_method", length = 30)
    private String paymentMethod;

    @Column(name = "payment_reference", length = 80)
    private String paymentReference;

    // ── Order Content ─────────────────────────────────────────
    @Column(name = "item_count")
    private Integer itemCount;

    @Column(name = "items_json", columnDefinition = "TEXT")
    private String itemsJson;              // JSON array of line items

    // ── Timing ────────────────────────────────────────────────
    @Column(name = "event_time", nullable = false)
    private Instant eventTime;

    @CreationTimestamp
    @Column(name = "received_at", updatable = false)
    private Instant receivedAt;

    // ── Processing ────────────────────────────────────────────
    @Column(name = "processed", nullable = false)
    private boolean processed = false;

    @Column(name = "raw_payload", columnDefinition = "TEXT")
    private String rawPayload;
}
