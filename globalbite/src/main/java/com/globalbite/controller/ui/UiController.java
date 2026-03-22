package com.globalbite.controller.ui;

import com.globalbite.dto.KitchenSearchCriteria;
import com.globalbite.dto.SalesSearchCriteria;
import com.globalbite.model.event.OrderChannel;
import com.globalbite.model.event.Region;
import com.globalbite.model.summary.KitchenMetrics;
import com.globalbite.model.summary.SalesSummary;
import com.globalbite.service.event.DashboardService;
import com.globalbite.service.event.OrderEventService;
import com.globalbite.service.summary.KitchenMetricsAggregatorService;
import com.globalbite.service.summary.SalesSummaryService;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.*;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.util.Arrays;

@Controller
@RequiredArgsConstructor
public class UiController {

    private final DashboardService dashboardService;
    private final OrderEventService orderEventService;
    private final SalesSummaryService salesSummaryService;
    private final KitchenMetricsAggregatorService kitchenMetricsService;


    // ── Home / Dashboard ──────────────────────────────────────────────────────
    @GetMapping({"/", "/home"})
    public String home(Model model) {
        model.addAttribute("metrics", dashboardService.buildDashboardMetrics());
        model.addAttribute("activePage", "home");
        return "home";
    }

    // ── Sales: PII-stripped summary view ─────────────────────────────────────
    @GetMapping("/sales/summary")
    public String salesSummary(
        @RequestParam(defaultValue = "0") int page,
        @RequestParam(defaultValue = "25") int size,
        @ModelAttribute("criteria") SalesSearchCriteria criteria,
        Model model
    ) {
        Pageable pageable = PageRequest.of(page, size, Sort.by("orderPlacedAt").descending());
        Page<SalesSummary> results;

        if (hasAnyCriteria(criteria)) {
            results = salesSummaryService.search(criteria, pageable);
        } else {
            results = salesSummaryService.findAll(pageable);
        }

        model.addAttribute("results", results);
        model.addAttribute("criteria", criteria);
        model.addAttribute("regions", Region.values());
        model.addAttribute("channels", OrderChannel.values());
        model.addAttribute("activePage", "salesSummary");
        addPaginationAttrs(model, results, page, size);
        return "sales-summary";
    }

    // ── Sales: PII full view (management) ────────────────────────────────────
    @GetMapping("/sales/pii")
    public String salesPii(
        @RequestParam(defaultValue = "0") int page,
        @RequestParam(defaultValue = "25") int size,
        @ModelAttribute("criteria") SalesSearchCriteria criteria,
        Model model
    ) {
        Pageable pageable = PageRequest.of(page, size, Sort.by("eventTime").descending());
        var results = orderEventService.searchWithPii(criteria, pageable);

        model.addAttribute("results", results);
        model.addAttribute("criteria", criteria);
        model.addAttribute("regions", Region.values());
        model.addAttribute("channels", OrderChannel.values());
        model.addAttribute("activePage", "salesPii");
        addPaginationAttrs(model, results, page, size);
        return "sales-pii";
    }

    // ── Kitchen Metrics ───────────────────────────────────────────────────────
    @GetMapping("/kitchen/metrics")
    public String kitchenMetrics(
        @RequestParam(defaultValue = "0") int page,
        @RequestParam(defaultValue = "25") int size,
        @ModelAttribute("criteria") KitchenSearchCriteria criteria,
        Model model
    ) {
        Pageable pageable = PageRequest.of(page, size, Sort.by("metricDate").descending());
        Page<KitchenMetrics> results;

        if (hasKitchenCriteria(criteria)) {
            results = kitchenMetricsService.search(criteria, pageable);
        } else {
            results = kitchenMetricsService.findAll(pageable);
        }

        model.addAttribute("results", results);
        model.addAttribute("criteria", criteria);
        model.addAttribute("regions", Region.values());
        model.addAttribute("stations", Arrays.asList("GRILL", "FRYER", "ASSEMBLY", "DRINKS", "PACKAGING"));
        model.addAttribute("activePage", "kitchenMetrics");
        addPaginationAttrs(model, results, page, size);
        return "kitchen-metrics";
    }

    // ── Kitchen Raw Events ────────────────────────────────────────────────────
    @GetMapping("/kitchen/events")
    public String kitchenEvents(
        @RequestParam(defaultValue = "0") int page,
        @RequestParam(defaultValue = "25") int size,
        Model model
    ) {
        var pageable = PageRequest.of(page, size, Sort.by("eventTime").descending());
        var results  = orderEventService.findAllKitchenEvents(pageable);
        model.addAttribute("results", results);
        model.addAttribute("activePage", "kitchenEvents");
        addPaginationAttrs(model, results, page, size);
        return "kitchen-events";
    }

    // ── helpers ───────────────────────────────────────────────────────────────
    private boolean hasAnyCriteria(SalesSearchCriteria c) {
        return c.getStoreId() != null || c.getRegion() != null || c.getChannel() != null
            || c.getCountryCode() != null || c.getFromDate() != null || c.getToDate() != null
            || c.getOrderStatus() != null || c.getCustomerEmail() != null
            || c.getCustomerPhone() != null;
    }

    private boolean hasKitchenCriteria(KitchenSearchCriteria c) {
        return c.getStoreId() != null || c.getRegion() != null || c.getStation() != null
            || c.getFromDate() != null || c.getToDate() != null;
    }

    private void addPaginationAttrs(Model model, Page<?> page, int currentPage, int size) {
        model.addAttribute("currentPage", currentPage);
        model.addAttribute("totalPages", page.getTotalPages());
        model.addAttribute("totalElements", page.getTotalElements());
        model.addAttribute("pageSize", size);
    }
}
