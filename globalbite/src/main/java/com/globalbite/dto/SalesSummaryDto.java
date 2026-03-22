package com.globalbite.dto;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDate;

public class SalesSummaryDto {
    private Long id;
    private String orderId;
    private String storeId;
    private String storeName;
    private String countryCode;
    private String city;
    private String region;
    private String channel;
    private String customerHash;
    private String customerTier;
    private BigDecimal totalAmount;
    private String currencyCode;
    private String paymentMethod;
    private Integer itemCount;
    private String itemSkusCsv;
    private LocalDate saleDate;
    private Instant orderPlacedAt;
    private Long fulfilmentSecs;
    private String orderStatus;

    public SalesSummaryDto() {}

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public String getOrderId() { return orderId; }
    public void setOrderId(String orderId) { this.orderId = orderId; }
    public String getStoreId() { return storeId; }
    public void setStoreId(String storeId) { this.storeId = storeId; }
    public String getStoreName() { return storeName; }
    public void setStoreName(String storeName) { this.storeName = storeName; }
    public String getCountryCode() { return countryCode; }
    public void setCountryCode(String countryCode) { this.countryCode = countryCode; }
    public String getCity() { return city; }
    public void setCity(String city) { this.city = city; }
    public String getRegion() { return region; }
    public void setRegion(String region) { this.region = region; }
    public String getChannel() { return channel; }
    public void setChannel(String channel) { this.channel = channel; }
    public String getCustomerHash() { return customerHash; }
    public void setCustomerHash(String customerHash) { this.customerHash = customerHash; }
    public String getCustomerTier() { return customerTier; }
    public void setCustomerTier(String customerTier) { this.customerTier = customerTier; }
    public BigDecimal getTotalAmount() { return totalAmount; }
    public void setTotalAmount(BigDecimal totalAmount) { this.totalAmount = totalAmount; }
    public String getCurrencyCode() { return currencyCode; }
    public void setCurrencyCode(String currencyCode) { this.currencyCode = currencyCode; }
    public String getPaymentMethod() { return paymentMethod; }
    public void setPaymentMethod(String paymentMethod) { this.paymentMethod = paymentMethod; }
    public Integer getItemCount() { return itemCount; }
    public void setItemCount(Integer itemCount) { this.itemCount = itemCount; }
    public String getItemSkusCsv() { return itemSkusCsv; }
    public void setItemSkusCsv(String itemSkusCsv) { this.itemSkusCsv = itemSkusCsv; }
    public LocalDate getSaleDate() { return saleDate; }
    public void setSaleDate(LocalDate saleDate) { this.saleDate = saleDate; }
    public Instant getOrderPlacedAt() { return orderPlacedAt; }
    public void setOrderPlacedAt(Instant orderPlacedAt) { this.orderPlacedAt = orderPlacedAt; }
    public Long getFulfilmentSecs() { return fulfilmentSecs; }
    public void setFulfilmentSecs(Long fulfilmentSecs) { this.fulfilmentSecs = fulfilmentSecs; }
    public String getOrderStatus() { return orderStatus; }
    public void setOrderStatus(String orderStatus) { this.orderStatus = orderStatus; }
}