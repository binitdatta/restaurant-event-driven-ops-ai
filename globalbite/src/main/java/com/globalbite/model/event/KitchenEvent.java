package com.globalbite.model.event;

import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.CreationTimestamp;

import java.time.Instant;

/**
 * Kitchen lifecycle event — tracks each step from ticket print to plate delivery.
 * Contains kitchen-station-level data used to derive prep/cook/wait metrics.
 */
@Entity
@Table(name = "gb_kitchen_events", indexes = {
    @Index(name = "idx_ke_order_id",   columnList = "order_id"),
    @Index(name = "idx_ke_store_id",   columnList = "store_id"),
    @Index(name = "idx_ke_event_type", columnList = "event_type"),
    @Index(name = "idx_ke_event_time", columnList = "event_time")
})
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class KitchenEvent {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "order_id", nullable = false, length = 64)
    private String orderId;

    @Column(name = "kitchen_ticket_id", length = 64)
    private String kitchenTicketId;

    @Column(name = "store_id", nullable = false, length = 20)
    private String storeId;

    @Enumerated(EnumType.STRING)
    @Column(name = "region", length = 30)
    private Region region;

    @Enumerated(EnumType.STRING)
    @Column(name = "event_type", nullable = false, length = 40)
    private EventType eventType;

    /** Which station handled this step: GRILL, FRYER, ASSEMBLY, DRINKS, PACKAGING */
    @Column(name = "station", length = 30)
    private String station;

    /** Staff member ID (not a name — no PII here) */
    @Column(name = "staff_id", length = 30)
    private String staffId;

    @Column(name = "item_sku", length = 40)
    private String itemSku;

    @Column(name = "item_name", length = 120)
    private String itemName;

    @Column(name = "quantity")
    private Integer quantity;

    /** Epoch millis when kitchen ticket was printed */
    @Column(name = "ticket_printed_at")
    private Instant ticketPrintedAt;

    /** Epoch millis when prep began */
    @Column(name = "prep_started_at")
    private Instant prepStartedAt;

    /** Epoch millis when cooking began */
    @Column(name = "cook_started_at")
    private Instant cookStartedAt;

    /** Epoch millis when item was marked ready */
    @Column(name = "ready_at")
    private Instant readyAt;

    /** Epoch millis when item was handed off */
    @Column(name = "delivered_at")
    private Instant deliveredAt;

    /** Derived: prep_started_at - ticket_printed_at (seconds) */
    @Column(name = "wait_time_secs")
    private Long waitTimeSecs;

    /** Derived: ready_at - prep_started_at (seconds) */
    @Column(name = "total_prep_secs")
    private Long totalPrepSecs;

    /** Derived: ready_at - cook_started_at (seconds) */
    @Column(name = "cook_time_secs")
    private Long cookTimeSecs;

    @Column(name = "event_time", nullable = false)
    private Instant eventTime;

    @CreationTimestamp
    @Column(name = "received_at", updatable = false)
    private Instant receivedAt;

    @Column(name = "processed", nullable = false)
    private boolean processed = false;
}
