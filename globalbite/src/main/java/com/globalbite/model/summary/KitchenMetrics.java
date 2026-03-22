package com.globalbite.model.summary;

import com.globalbite.model.event.Region;
import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;

import java.time.Instant;
import java.time.LocalDate;

/**
 * Per-store, per-day kitchen performance metrics.
 * Aggregated from KitchenEvent records by the KitchenMetricsAggregatorService.
 * Contains no PII — safe for operations dashboards and line-manager views.
 */
@Entity
@Table(name = "gb_kitchen_metrics", indexes = {
    @Index(name = "idx_km_store_date",  columnList = "store_id, metric_date"),
    @Index(name = "idx_km_region",      columnList = "region"),
    @Index(name = "idx_km_metric_date", columnList = "metric_date")
},
uniqueConstraints = @UniqueConstraint(
    name = "uq_km_store_date_station",
    columnNames = {"store_id", "metric_date", "station"}
))
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class KitchenMetrics {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "store_id", nullable = false, length = 20)
    private String storeId;

    @Column(name = "store_name", length = 120)
    private String storeName;

    @Column(name = "country_code", length = 3)
    private String countryCode;

    @Enumerated(EnumType.STRING)
    @Column(name = "region", length = 30)
    private Region region;

    @Column(name = "metric_date", nullable = false)
    private LocalDate metricDate;

    /** Kitchen station: GRILL, FRYER, ASSEMBLY, DRINKS, PACKAGING */
    @Column(name = "station", length = 30)
    private String station;

    // ── Volume ────────────────────────────────────────────────
    @Column(name = "total_orders")
    private Integer totalOrders;

    @Column(name = "total_items")
    private Integer totalItems;

    // ── Timing averages (all in seconds) ─────────────────────
    @Column(name = "avg_wait_time_secs")
    private Double avgWaitTimeSecs;

    @Column(name = "avg_prep_time_secs")
    private Double avgPrepTimeSecs;

    @Column(name = "avg_cook_time_secs")
    private Double avgCookTimeSecs;

    @Column(name = "avg_total_fulfilment_secs")
    private Double avgTotalFulfilmentSecs;

    /** 90th percentile cook time */
    @Column(name = "p90_cook_time_secs")
    private Double p90CookTimeSecs;

    /** 95th percentile total fulfilment time */
    @Column(name = "p95_fulfilment_secs")
    private Double p95FulfilmentSecs;

    // ── SLA Metrics ───────────────────────────────────────────
    /** Orders delivered within 5-minute SLA */
    @Column(name = "within_sla_count")
    private Integer withinSlaCount;

    /** Percentage of orders within SLA */
    @Column(name = "sla_pct")
    private Double slaPct;

    // ── Quality ───────────────────────────────────────────────
    @Column(name = "remakes_count")
    private Integer remakesCount;

    @Column(name = "cancelled_count")
    private Integer cancelledCount;

    // ── Throughput ────────────────────────────────────────────
    /** Peak hour (0–23) */
    @Column(name = "peak_hour")
    private Integer peakHour;

    @Column(name = "peak_hour_orders")
    private Integer peakHourOrders;

    @CreationTimestamp
    @Column(name = "created_at", updatable = false)
    private Instant createdAt;

    @UpdateTimestamp
    @Column(name = "updated_at")
    private Instant updatedAt;
}
