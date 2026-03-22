package com.globalbite.service.event;

import com.globalbite.dto.DashboardMetrics;
import com.globalbite.model.event.Region;
import com.globalbite.repository.summary.SalesSummaryRepository;
import com.globalbite.repository.summary.KitchenMetricsRepository;
import com.globalbite.service.summary.SalesSummaryService;
import com.globalbite.service.summary.KitchenMetricsAggregatorService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.List;

@Service
@Slf4j
@RequiredArgsConstructor
public class DashboardService {

    private final OrderEventService orderEventService;
    private final SalesSummaryService salesSummaryService;
    private final KitchenMetricsAggregatorService kitchenMetricsService;
    private final SalesSummaryRepository salesSummaryRepo;


    @Transactional(readOnly = true)
    public DashboardMetrics buildDashboardMetrics() {
        long ordersToday  = salesSummaryService.totalOrdersToday();
        long activeStores = orderEventService.activeStoresToday();
        long eventsToday  = orderEventService.totalEventsToday();
        double globalSla  = kitchenMetricsService.globalSlaPctToday() != null
            ? kitchenMetricsService.globalSlaPctToday() : 0.0;

        long revToday = salesSummaryService.totalRevenueToday().longValue();

        // Top region by revenue
        List<Object[]> byRegion = salesSummaryRepo.revenueByRegionForDate(LocalDate.now());
        String topRegion = byRegion.isEmpty() ? "N/A"
            : byRegion.get(0)[0] != null ? byRegion.get(0)[0].toString() : "N/A";

        return DashboardMetrics.builder()
            .totalOrdersToday(ordersToday)
            .activeStores(activeStores)
            .eventsProcessedToday(eventsToday)
            .globalSlaPct(Math.round(globalSla * 10.0) / 10.0)
            .totalRevenueToday(revToday)
            .topRegionByRevenue(topRegion)
            .topChannelByOrders("POS")
            .avgFulfilmentSecsToday(0.0)
            .build();
    }
}
