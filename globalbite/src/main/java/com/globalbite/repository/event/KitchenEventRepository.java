package com.globalbite.repository.event;

import com.globalbite.model.event.KitchenEvent;
import com.globalbite.model.event.Region;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.Instant;
import java.util.List;
import java.util.Optional;

public interface KitchenEventRepository extends JpaRepository<KitchenEvent, Long> {

    List<KitchenEvent> findByOrderId(String orderId);
    List<KitchenEvent> findByProcessedFalse();
    Optional<KitchenEvent> findByOrderIdAndStation(String orderId, String station);
    Page<KitchenEvent> findByStoreId(String storeId, Pageable pageable);
    Page<KitchenEvent> findByRegion(Region region, Pageable pageable);

    @Query("SELECT k FROM KitchenEvent k WHERE k.storeId = :storeId AND k.eventTime BETWEEN :from AND :to ORDER BY k.eventTime DESC")
    List<KitchenEvent> findByStoreAndTimeRange(@Param("storeId") String storeId,
                                               @Param("from") Instant from,
                                               @Param("to") Instant to);

    @Query("SELECT COUNT(k) FROM KitchenEvent k WHERE k.eventTime >= :since")
    long countSince(@Param("since") Instant since);
}
