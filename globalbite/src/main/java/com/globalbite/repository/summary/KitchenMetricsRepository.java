package com.globalbite.repository.summary;

import com.globalbite.model.event.Region;
import com.globalbite.model.summary.KitchenMetrics;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

public interface KitchenMetricsRepository extends JpaRepository<KitchenMetrics, Long> {

    Optional<KitchenMetrics> findByStoreIdAndMetricDateAndStation(
        String storeId, LocalDate metricDate, String station);

    List<KitchenMetrics> findByStoreIdAndMetricDate(String storeId, LocalDate metricDate);
    Page<KitchenMetrics> findByRegion(Region region, Pageable pageable);
    Page<KitchenMetrics> findByMetricDateBetween(LocalDate from, LocalDate to, Pageable pageable);

    @Query("""
        SELECT k FROM KitchenMetrics k
        WHERE (:storeId IS NULL OR k.storeId = :storeId)
          AND (:region IS NULL OR k.region = :region)
          AND (:station IS NULL OR k.station = :station)
          AND (:fromDate IS NULL OR k.metricDate >= :fromDate)
          AND (:toDate IS NULL OR k.metricDate <= :toDate)
          AND (:maxAvgCookSecs IS NULL OR k.avgCookTimeSecs <= :maxAvgCookSecs)
          AND (:minSlaPct IS NULL OR k.slaPct >= :minSlaPct)
        ORDER BY k.metricDate DESC, k.storeId
        """)
    Page<KitchenMetrics> search(
        @Param("storeId") String storeId,
        @Param("region") Region region,
        @Param("station") String station,
        @Param("fromDate") LocalDate fromDate,
        @Param("toDate") LocalDate toDate,
        @Param("maxAvgCookSecs") Double maxAvgCookSecs,
        @Param("minSlaPct") Double minSlaPct,
        Pageable pageable
    );

    @Query("SELECT AVG(k.slaPct) FROM KitchenMetrics k WHERE k.metricDate = :date")
    Double globalSlaPctForDate(@Param("date") LocalDate date);
}
