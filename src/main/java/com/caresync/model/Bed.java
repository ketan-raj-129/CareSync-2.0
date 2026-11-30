package com.caresync.model;

import java.io.Serializable;
import java.math.BigDecimal;

public class Bed implements Serializable {
    private static final long serialVersionUID = 1L;

    private int bedId;
    private int wardId;
    private String wardName;
    private String bedNumber;
    private String status; // AVAILABLE, OCCUPIED, MAINTENANCE, RESERVED
    private BigDecimal dailyRate;

    public Bed() {}

    public int getBedId() { return bedId; }
    public void setBedId(int bedId) { this.bedId = bedId; }

    public int getWardId() { return wardId; }
    public void setWardId(int wardId) { this.wardId = wardId; }

    public String getWardName() { return wardName; }
    public void setWardName(String wardName) { this.wardName = wardName; }

    public String getBedNumber() { return bedNumber; }
    public void setBedNumber(String bedNumber) { this.bedNumber = bedNumber; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public BigDecimal getDailyRate() { return dailyRate; }
    public void setDailyRate(BigDecimal dailyRate) { this.dailyRate = dailyRate; }

    public String getStatusBadgeClass() {
        if ("AVAILABLE".equalsIgnoreCase(status)) return "badge bg-success";
        if ("OCCUPIED".equalsIgnoreCase(status)) return "badge bg-danger";
        if ("RESERVED".equalsIgnoreCase(status)) return "badge bg-warning text-dark";
        return "badge bg-secondary";
    }
}
