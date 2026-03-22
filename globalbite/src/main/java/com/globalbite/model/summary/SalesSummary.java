package com.globalbite.model.summary;

import com.globalbite.model.event.OrderChannel;
import com.globalbite.model.event.Region;
import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDate;

/**
 * PII-stripped sales summary record.
 * One row per order — customer identity removed, customer_hash retained for
 * deduplication and loyalty analysis without exposing personal data.
 * Safe for broader internal distribution and analytics.
 */
@Entity
@Table(name = "gb_sales_summary", indexes = {
    @Index(name = "idx_ss_order_id",    columnList = "order_id"),
    @Index(name = "idx_ss_store_id",    columnList = "store_id"),
    @Index(name = "idx_ss_sale_date",   columnList = "sale_date"),
    @Index(name = "idx_ss_region",      columnList = "region"),
    @Index(name = "idx_ss_channel",     columnList = "channel"),
    @Index(name = "idx_ss_country",     columnList = "country_code")
})
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class SalesSummary {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "order_id", nullable = false, unique = true, length = 64)
    private String orderId;

    // ── Store ─────────────────────────────────────────────────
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

    // ── Customer (anonymised) ─────────────────────────────────
    /** SHA-256 hash of customer_id — no raw PII */
    @Column(name = "customer_hash", length = 64)
    private String customerHash;

    @Column(name = "customer_tier", length = 20)
    private String customerTier;  // GOLD, SILVER, STANDARD, GUEST

    // ── Financials ────────────────────────────────────────────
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

    // ── Items ─────────────────────────────────────────────────
    @Column(name = "item_count")
    private Integer itemCount;

    /** Sanitised item summary — no personalisation data */
    @Column(name = "item_skus_csv", length = 500)
    private String itemSkusCsv;

    // ── Timing ────────────────────────────────────────────────
    @Column(name = "sale_date", nullable = false)
    private LocalDate saleDate;

    @Column(name = "order_placed_at")
    private Instant orderPlacedAt;

    @Column(name = "order_delivered_at")
    private Instant orderDeliveredAt;

    /** Total fulfilment time in seconds */
    @Column(name = "fulfilment_secs")
    private Long fulfilmentSecs;

    // ── Metadata ──────────────────────────────────────────────
    @Column(name = "order_status", length = 30)
    private String orderStatus;  // DELIVERED, CANCELLED, REFUNDED

    @CreationTimestamp
    @Column(name = "created_at", updatable = false)
    private Instant createdAt;

    @UpdateTimestamp
    @Column(name = "updated_at")
    private Instant updatedAt;
}
