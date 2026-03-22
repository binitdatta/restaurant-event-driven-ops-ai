package com.globalbite.service.event;

import com.globalbite.dto.SalesSearchCriteria;
import com.globalbite.model.event.*;
import com.globalbite.repository.event.KitchenEventRepository;
import com.globalbite.repository.event.OrderEventRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneOffset;
import java.util.List;
import java.util.Optional;

/**
 * Service for accessing raw order and kitchen event data.
 * Methods that return PII fields are annotated for role-enforcement at the controller layer.
 */
@Service
@Slf4j
@RequiredArgsConstructor
public class OrderEventService {

    private final OrderEventRepository orderEventRepo;
    private final KitchenEventRepository kitchenEventRepo;


    // ── Order Events (PII) ───────────────────────────────────────────────────
    @Transactional(readOnly = true)
    public Page<OrderEvent> findAllOrderEvents(Pageable pageable) {
        return orderEventRepo.findAll(pageable);
    }

    @Transactional(readOnly = true)
    public Optional<OrderEvent> findById(Long id) {
        return orderEventRepo.findById(id);
    }

    @Transactional(readOnly = true)
    public List<OrderEvent> findByOrderId(String orderId) {
        return orderEventRepo.findByOrderId(orderId);
    }

    /** Full PII search — restricted to management role */
    @Transactional(readOnly = true)
    public Page<OrderEvent> searchWithPii(SalesSearchCriteria c, Pageable pageable) {
        Region region     = c.getRegion()  != null ? Region.valueOf(c.getRegion())            : null;
        OrderChannel chan  = c.getChannel() != null ? OrderChannel.valueOf(c.getChannel())     : null;
        EventType evType  = null;

        Instant from = c.getFromDate() != null
            ? c.getFromDate().atStartOfDay(ZoneOffset.UTC).toInstant() : null;
        Instant to   = c.getToDate()   != null
            ? c.getToDate().plusDays(1).atStartOfDay(ZoneOffset.UTC).toInstant() : null;

        return orderEventRepo.searchPii(
            c.getStoreId(), region, chan, c.getCountryCode(), evType,
            from, to, c.getMinAmount(), c.getMaxAmount(),
            c.getCustomerEmail(), c.getCustomerPhone(), pageable
        );
    }

    // ── Kitchen Events ───────────────────────────────────────────────────────
    @Transactional(readOnly = true)
    public Page<KitchenEvent> findAllKitchenEvents(Pageable pageable) {
        return kitchenEventRepo.findAll(pageable);
    }

    @Transactional(readOnly = true)
    public List<KitchenEvent> findKitchenEventsByOrderId(String orderId) {
        return kitchenEventRepo.findByOrderId(orderId);
    }

    // ── KPIs ──────────────────────────────────────────────────────────────────
    public long totalEventsToday() {
        Instant since = LocalDate.now().atStartOfDay(ZoneOffset.UTC).toInstant();
        return orderEventRepo.countSince(since) + kitchenEventRepo.countSince(since);
    }

    public long activeStoresToday() {
        Instant since = LocalDate.now().atStartOfDay(ZoneOffset.UTC).toInstant();
        return orderEventRepo.countActiveStoresSince(since);
    }
}
