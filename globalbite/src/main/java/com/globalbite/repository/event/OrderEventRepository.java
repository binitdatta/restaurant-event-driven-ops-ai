package com.globalbite.repository.event;

import com.globalbite.model.event.EventType;
import com.globalbite.model.event.OrderChannel;
import com.globalbite.model.event.OrderEvent;
import com.globalbite.model.event.Region;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.List;
import java.util.Optional;

public interface OrderEventRepository extends JpaRepository<OrderEvent, Long> {

    Optional<OrderEvent> findByOrderIdAndEventType(String orderId, EventType eventType);
    List<OrderEvent> findByOrderId(String orderId);
    List<OrderEvent> findByProcessedFalse();

    Page<OrderEvent> findByStoreId(String storeId, Pageable pageable);
    Page<OrderEvent> findByRegion(Region region, Pageable pageable);
    Page<OrderEvent> findByChannel(OrderChannel channel, Pageable pageable);
    Page<OrderEvent> findByEventType(EventType eventType, Pageable pageable);

    // PII search — restricted endpoint
    Page<OrderEvent> findByCustomerEmailContainingIgnoreCase(String email, Pageable pageable);
    Page<OrderEvent> findByCustomerPhoneContaining(String phone, Pageable pageable);
    Page<OrderEvent> findByCustomerIdContaining(String customerId, Pageable pageable);

    @Query("""
        SELECT o FROM OrderEvent o
        WHERE (:storeId IS NULL OR o.storeId = :storeId)
          AND (:region IS NULL OR o.region = :region)
          AND (:channel IS NULL OR o.channel = :channel)
          AND (:countryCode IS NULL OR o.countryCode = :countryCode)
          AND (:eventType IS NULL OR o.eventType = :eventType)
          AND (:fromTime IS NULL OR o.eventTime >= :fromTime)
          AND (:toTime IS NULL OR o.eventTime <= :toTime)
          AND (:minAmount IS NULL OR o.totalAmount >= :minAmount)
          AND (:maxAmount IS NULL OR o.totalAmount <= :maxAmount)
          AND (:customerEmail IS NULL OR LOWER(o.customerEmail) LIKE LOWER(CONCAT('%', :customerEmail, '%')))
          AND (:customerPhone IS NULL OR o.customerPhone LIKE CONCAT('%', :customerPhone, '%'))
        ORDER BY o.eventTime DESC
        """)
    Page<OrderEvent> searchPii(
        @Param("storeId") String storeId,
        @Param("region") Region region,
        @Param("channel") OrderChannel channel,
        @Param("countryCode") String countryCode,
        @Param("eventType") EventType eventType,
        @Param("fromTime") Instant fromTime,
        @Param("toTime") Instant toTime,
        @Param("minAmount") BigDecimal minAmount,
        @Param("maxAmount") BigDecimal maxAmount,
        @Param("customerEmail") String customerEmail,
        @Param("customerPhone") String customerPhone,
        Pageable pageable
    );

    @Query("SELECT COUNT(o) FROM OrderEvent o WHERE o.eventTime >= :since")
    long countSince(@Param("since") Instant since);

    @Query("SELECT COUNT(DISTINCT o.storeId) FROM OrderEvent o WHERE o.eventTime >= :since")
    long countActiveStoresSince(@Param("since") Instant since);
}
