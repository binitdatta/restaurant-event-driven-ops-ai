package com.globalbite.service.summary;

import com.globalbite.model.event.KitchenEvent;
import com.globalbite.model.event.Region;
import com.globalbite.model.summary.KitchenMetrics;
import com.globalbite.repository.event.KitchenEventRepository;
import com.globalbite.repository.summary.KitchenMetricsRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.scheduling.annotation.Async;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.globalbite.dto.KitchenSearchCriteria;

import java.time.*;
import java.util.*;
import java.util.stream.Collectors;

/**
 * Aggregates raw {@link KitchenEvent} records into per-store, per-station,
 * per-day {@link KitchenMetrics} rows.
 *
 * Two trigger paths:
 *   1. {@link #aggregateAsync} — called immediately after ITEM_COOKED event processing.
 *   2. {@link #nightly} — scheduled full recompute at 02:00 UTC to catch any gaps.
 */
@Service
@Slf4j
@RequiredArgsConstructor
public class KitchenMetricsAggregatorService {

    private final KitchenEventRepository kitchenEventRepo;
    private final KitchenMetricsRepository kitchenMetricsRepo;


    // ── Async trigger from consumer ───────────────────────────────────────────
    @Async
    public void aggregateAsync(String storeId, Instant eventInstant) {
        LocalDate date = eventInstant.atZone(ZoneOffset.UTC).toLocalDate();
        log.debug("[KITCHEN METRICS] Async aggregation storeId={} date={}", storeId, date);
        aggregateForStoreDate(storeId, date);
    }

    // ── Nightly full recompute ────────────────────────────────────────────────
    @Scheduled(cron = "0 0 2 * * *", zone = "UTC")
    @Transactional
    public void nightly() {
        LocalDate yesterday = LocalDate.now(ZoneOffset.UTC).minusDays(1);
        log.info("[KITCHEN METRICS] Nightly recompute for date={}", yesterday);

        Instant from = yesterday.atStartOfDay(ZoneOffset.UTC).toInstant();
        Instant to   = yesterday.plusDays(1).atStartOfDay(ZoneOffset.UTC).toInstant();

        List<KitchenEvent> events = kitchenEventRepo.findAll().stream()
            .filter(e -> e.getEventTime() != null
                && !e.getEventTime().isBefore(from)
                &&  e.getEventTime().isBefore(to))
            .toList();

        Map<String, List<KitchenEvent>> byStore = events.stream()
            .collect(Collectors.groupingBy(KitchenEvent::getStoreId));

        byStore.forEach((store, evts) -> aggregateForStoreDate(store, yesterday));
        log.info("[KITCHEN METRICS] Nightly complete — {} stores processed", byStore.size());
    }

    // ── Core aggregation logic ────────────────────────────────────────────────
    @Transactional
    public void aggregateForStoreDate(String storeId, LocalDate date) {
        Instant from = date.atStartOfDay(ZoneOffset.UTC).toInstant();
        Instant to   = date.plusDays(1).atStartOfDay(ZoneOffset.UTC).toInstant();

        List<KitchenEvent> events = kitchenEventRepo
            .findByStoreAndTimeRange(storeId, from, to);

        if (events.isEmpty()) return;

        // Group by station
        Map<String, List<KitchenEvent>> byStation = events.stream()
            .collect(Collectors.groupingBy(
                e -> e.getStation() != null ? e.getStation() : "UNKNOWN"));

        Region region = events.stream().map(KitchenEvent::getRegion)
            .filter(Objects::nonNull).findFirst().orElse(null);

        byStation.forEach((station, stationEvents) -> {
            List<Long> cookTimes = stationEvents.stream()
                .map(KitchenEvent::getCookTimeSecs)
                .filter(Objects::nonNull).sorted().toList();

            List<Long> prepTimes = stationEvents.stream()
                .map(KitchenEvent::getTotalPrepSecs)
                .filter(Objects::nonNull).toList();

            List<Long> waitTimes = stationEvents.stream()
                .map(KitchenEvent::getWaitTimeSecs)
                .filter(Objects::nonNull).toList();

            double avgCook  = cookTimes.isEmpty()  ? 0 : cookTimes.stream().mapToLong(l->l).average().orElse(0);
            double avgPrep  = prepTimes.isEmpty()  ? 0 : prepTimes.stream().mapToLong(l->l).average().orElse(0);
            double avgWait  = waitTimes.isEmpty()  ? 0 : waitTimes.stream().mapToLong(l->l).average().orElse(0);
            double p90Cook  = percentile(cookTimes, 90);
            double p95Prep  = percentile(prepTimes, 95);

            // SLA: < 300 seconds (5 minutes) total prep
            long withinSla = prepTimes.stream().filter(t -> t <= 300).count();
            double slaPct  = prepTimes.isEmpty() ? 0
                : (withinSla * 100.0) / prepTimes.size();

            // Peak hour
            Map<Integer, Long> ordersByHour = stationEvents.stream()
                .filter(e -> e.getEventTime() != null)
                .collect(Collectors.groupingBy(
                    e -> e.getEventTime().atZone(ZoneOffset.UTC).getHour(),
                    Collectors.counting()));
            int peakHour = ordersByHour.entrySet().stream()
                .max(Map.Entry.comparingByValue())
                .map(Map.Entry::getKey).orElse(0);
            int peakCount = (int)(long) ordersByHour.getOrDefault(peakHour, 0L);

            KitchenMetrics metrics = kitchenMetricsRepo
                .findByStoreIdAndMetricDateAndStation(storeId, date, station)
                .orElse(KitchenMetrics.builder().storeId(storeId).metricDate(date).station(station).build());

            metrics.setRegion(region);
            metrics.setTotalOrders(stationEvents.size());
            metrics.setTotalItems(stationEvents.stream()
                .mapToInt(e -> e.getQuantity() != null ? e.getQuantity() : 0).sum());
            metrics.setAvgWaitTimeSecs(round(avgWait));
            metrics.setAvgPrepTimeSecs(round(avgPrep));
            metrics.setAvgCookTimeSecs(round(avgCook));
            metrics.setAvgTotalFulfilmentSecs(round(avgPrep + avgWait));
            metrics.setP90CookTimeSecs(round(p90Cook));
            metrics.setP95FulfilmentSecs(round(p95Prep));
            metrics.setWithinSlaCount((int) withinSla);
            metrics.setSlaPct(round(slaPct));
            metrics.setPeakHour(peakHour);
            metrics.setPeakHourOrders(peakCount);

            kitchenMetricsRepo.save(metrics);
        });
    }

    // ── Queries ───────────────────────────────────────────────────────────────
    @Transactional(readOnly = true)
    public Page<KitchenMetrics> search(KitchenSearchCriteria c, Pageable pageable) {
        Region region = c.getRegion() != null ? Region.valueOf(c.getRegion()) : null;
        return kitchenMetricsRepo.search(
            c.getStoreId(), region, c.getStation(),
            c.getFromDate(), c.getToDate(),
            c.getMaxAvgCookSecs(), c.getMinSlaPct(), pageable
        );
    }

    @Transactional(readOnly = true)
    public Page<KitchenMetrics> findAll(Pageable pageable) {
        return kitchenMetricsRepo.findAll(pageable);
    }

    public Double globalSlaPctToday() {
        return kitchenMetricsRepo.globalSlaPctForDate(LocalDate.now());
    }

    // ── Math helpers ──────────────────────────────────────────────────────────
    private double percentile(List<Long> sorted, int pct) {
        if (sorted.isEmpty()) return 0;
        int idx = (int) Math.ceil(pct / 100.0 * sorted.size()) - 1;
        return sorted.get(Math.max(0, Math.min(idx, sorted.size() - 1)));
    }

    private double round(double v) {
        return Math.round(v * 100.0) / 100.0;
    }
}
