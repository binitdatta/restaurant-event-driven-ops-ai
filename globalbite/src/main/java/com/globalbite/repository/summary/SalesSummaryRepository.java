package com.globalbite.repository.summary;

import com.globalbite.model.event.OrderChannel;
import com.globalbite.model.event.Region;
import com.globalbite.model.summary.SalesSummary;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.Optional;

public interface SalesSummaryRepository extends JpaRepository<SalesSummary, Long> {

    Optional<SalesSummary> findByOrderId(String orderId);
    Page<SalesSummary> findByStoreId(String storeId, Pageable pageable);
    Page<SalesSummary> findBySaleDateBetween(LocalDate from, LocalDate to, Pageable pageable);
    Page<SalesSummary> findByRegion(Region region, Pageable pageable);
    Page<SalesSummary> findByChannel(OrderChannel channel, Pageable pageable);
    Page<SalesSummary> findByCountryCode(String countryCode, Pageable pageable);

    @Query("""
        SELECT s FROM SalesSummary s
        WHERE (:storeId IS NULL OR s.storeId = :storeId)
          AND (:region IS NULL OR s.region = :region)
          AND (:channel IS NULL OR s.channel = :channel)
          AND (:countryCode IS NULL OR s.countryCode = :countryCode)
          AND (:fromDate IS NULL OR s.saleDate >= :fromDate)
          AND (:toDate IS NULL OR s.saleDate <= :toDate)
          AND (:orderStatus IS NULL OR s.orderStatus = :orderStatus)
          AND (:paymentMethod IS NULL OR s.paymentMethod = :paymentMethod)
          AND (:minAmount IS NULL OR s.totalAmount >= :minAmount)
          AND (:maxAmount IS NULL OR s.totalAmount <= :maxAmount)
        ORDER BY s.orderPlacedAt DESC
        """)
    Page<SalesSummary> search(
        @Param("storeId") String storeId,
        @Param("region") Region region,
        @Param("channel") OrderChannel channel,
        @Param("countryCode") String countryCode,
        @Param("fromDate") LocalDate fromDate,
        @Param("toDate") LocalDate toDate,
        @Param("orderStatus") String orderStatus,
        @Param("paymentMethod") String paymentMethod,
        @Param("minAmount") BigDecimal minAmount,
        @Param("maxAmount") BigDecimal maxAmount,
        Pageable pageable
    );

    @Query("SELECT COALESCE(SUM(s.totalAmount), 0) FROM SalesSummary s WHERE s.saleDate = :date")
    BigDecimal sumTotalByDate(@Param("date") LocalDate date);

    @Query("SELECT COUNT(s) FROM SalesSummary s WHERE s.saleDate = :date")
    long countByDate(@Param("date") LocalDate date);

    @Query("""
        SELECT s.region, SUM(s.totalAmount) as rev FROM SalesSummary s
        WHERE s.saleDate = :date GROUP BY s.region ORDER BY rev DESC
        """)
    java.util.List<Object[]> revenueByRegionForDate(@Param("date") LocalDate date);
}
