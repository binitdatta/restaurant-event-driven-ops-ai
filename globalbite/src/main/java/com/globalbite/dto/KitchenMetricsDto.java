package com.globalbite.dto;

import java.time.LocalDate;

public class KitchenMetricsDto {
    private Long id;
    private String storeId;
    private String storeName;
    private String countryCode;
    private String region;
    private LocalDate metricDate;
    private String station;
    private Integer totalOrders;
    private Integer totalItems;
    private Double avgWaitTimeSecs;
    private Double avgPrepTimeSecs;
    private Double avgCookTimeSecs;
    private Double avgTotalFulfilmentSecs;
    private Double p90CookTimeSecs;
    private Double p95FulfilmentSecs;
    private Integer withinSlaCount;
    private Double slaPct;
    private Integer remakesCount;
    private Integer cancelledCount;
    private Integer peakHour;
    private Integer peakHourOrders;

    public KitchenMetricsDto() {}

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public String getStoreId() { return storeId; }
    public void setStoreId(String storeId) { this.storeId = storeId; }
    public String getStoreName() { return storeName; }
    public void setStoreName(String storeName) { this.storeName = storeName; }
    public String getCountryCode() { return countryCode; }
    public void setCountryCode(String countryCode) { this.countryCode = countryCode; }
    public String getRegion() { return region; }
    public void setRegion(String region) { this.region = region; }
    public LocalDate getMetricDate() { return metricDate; }
    public void setMetricDate(LocalDate metricDate) { this.metricDate = metricDate; }
    public String getStation() { return station; }
    public void setStation(String station) { this.station = station; }
    public Integer getTotalOrders() { return totalOrders; }
    public void setTotalOrders(Integer totalOrders) { this.totalOrders = totalOrders; }
    public Integer getTotalItems() { return totalItems; }
    public void setTotalItems(Integer totalItems) { this.totalItems = totalItems; }
    public Double getAvgWaitTimeSecs() { return avgWaitTimeSecs; }
    public void setAvgWaitTimeSecs(Double avgWaitTimeSecs) { this.avgWaitTimeSecs = avgWaitTimeSecs; }
    public Double getAvgPrepTimeSecs() { return avgPrepTimeSecs; }
    public void setAvgPrepTimeSecs(Double avgPrepTimeSecs) { this.avgPrepTimeSecs = avgPrepTimeSecs; }
    public Double getAvgCookTimeSecs() { return avgCookTimeSecs; }
    public void setAvgCookTimeSecs(Double avgCookTimeSecs) { this.avgCookTimeSecs = avgCookTimeSecs; }
    public Double getAvgTotalFulfilmentSecs() { return avgTotalFulfilmentSecs; }
    public void setAvgTotalFulfilmentSecs(Double v) { this.avgTotalFulfilmentSecs = v; }
    public Double getP90CookTimeSecs() { return p90CookTimeSecs; }
    public void setP90CookTimeSecs(Double p90CookTimeSecs) { this.p90CookTimeSecs = p90CookTimeSecs; }
    public Double getP95FulfilmentSecs() { return p95FulfilmentSecs; }
    public void setP95FulfilmentSecs(Double p95FulfilmentSecs) { this.p95FulfilmentSecs = p95FulfilmentSecs; }
    public Integer getWithinSlaCount() { return withinSlaCount; }
    public void setWithinSlaCount(Integer withinSlaCount) { this.withinSlaCount = withinSlaCount; }
    public Double getSlaPct() { return slaPct; }
    public void setSlaPct(Double slaPct) { this.slaPct = slaPct; }
    public Integer getRemakesCount() { return remakesCount; }
    public void setRemakesCount(Integer remakesCount) { this.remakesCount = remakesCount; }
    public Integer getCancelledCount() { return cancelledCount; }
    public void setCancelledCount(Integer cancelledCount) { this.cancelledCount = cancelledCount; }
    public Integer getPeakHour() { return peakHour; }
    public void setPeakHour(Integer peakHour) { this.peakHour = peakHour; }
    public Integer getPeakHourOrders() { return peakHourOrders; }
    public void setPeakHourOrders(Integer peakHourOrders) { this.peakHourOrders = peakHourOrders; }
}