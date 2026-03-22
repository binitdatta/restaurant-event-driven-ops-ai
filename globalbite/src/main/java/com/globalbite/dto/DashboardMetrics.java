package com.globalbite.dto;

public class DashboardMetrics {
    private long totalOrdersToday;
    private long activeStores;
    private long eventsProcessedToday;
    private Double avgFulfilmentSecsToday;
    private Double globalSlaPct;
    private long totalRevenueToday;
    private String topRegionByRevenue;
    private String topChannelByOrders;

    public DashboardMetrics() {}

    public static Builder builder() { return new Builder(); }

    public static class Builder {
        private final DashboardMetrics m = new DashboardMetrics();
        public Builder totalOrdersToday(long v)        { m.totalOrdersToday = v; return this; }
        public Builder activeStores(long v)             { m.activeStores = v; return this; }
        public Builder eventsProcessedToday(long v)     { m.eventsProcessedToday = v; return this; }
        public Builder avgFulfilmentSecsToday(Double v) { m.avgFulfilmentSecsToday = v; return this; }
        public Builder globalSlaPct(Double v)           { m.globalSlaPct = v; return this; }
        public Builder totalRevenueToday(long v)        { m.totalRevenueToday = v; return this; }
        public Builder topRegionByRevenue(String v)     { m.topRegionByRevenue = v; return this; }
        public Builder topChannelByOrders(String v)     { m.topChannelByOrders = v; return this; }
        public DashboardMetrics build()                 { return m; }
    }

    public long getTotalOrdersToday() { return totalOrdersToday; }
    public long getActiveStores() { return activeStores; }
    public long getEventsProcessedToday() { return eventsProcessedToday; }
    public Double getAvgFulfilmentSecsToday() { return avgFulfilmentSecsToday; }
    public Double getGlobalSlaPct() { return globalSlaPct; }
    public long getTotalRevenueToday() { return totalRevenueToday; }
    public String getTopRegionByRevenue() { return topRegionByRevenue; }
    public String getTopChannelByOrders() { return topChannelByOrders; }
}