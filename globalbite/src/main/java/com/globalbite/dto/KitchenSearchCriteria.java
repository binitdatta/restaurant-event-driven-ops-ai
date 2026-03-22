package com.globalbite.dto;

import java.time.LocalDate;

public class KitchenSearchCriteria {
    private String storeId;
    private String region;
    private String station;
    private LocalDate fromDate;
    private LocalDate toDate;
    private Double maxAvgCookSecs;
    private Double minSlaPct;

    public KitchenSearchCriteria() {}

    public String getStoreId() { return storeId; }
    public void setStoreId(String storeId) { this.storeId = storeId; }
    public String getRegion() { return region; }
    public void setRegion(String region) { this.region = region; }
    public String getStation() { return station; }
    public void setStation(String station) { this.station = station; }
    public LocalDate getFromDate() { return fromDate; }
    public void setFromDate(LocalDate fromDate) { this.fromDate = fromDate; }
    public LocalDate getToDate() { return toDate; }
    public void setToDate(LocalDate toDate) { this.toDate = toDate; }
    public Double getMaxAvgCookSecs() { return maxAvgCookSecs; }
    public void setMaxAvgCookSecs(Double maxAvgCookSecs) { this.maxAvgCookSecs = maxAvgCookSecs; }
    public Double getMinSlaPct() { return minSlaPct; }
    public void setMinSlaPct(Double minSlaPct) { this.minSlaPct = minSlaPct; }
}