package com.caresync.model;

import java.io.Serializable;
import java.math.BigDecimal;
import java.sql.Timestamp;

public class Admission implements Serializable {
    private static final long serialVersionUID = 1L;

    private int admissionId;
    private int patientId;
    private String patientName;
    private String patientPhone;
    private int bedId;
    private String bedNumber;
    private String wardName;
    private int doctorId;
    private String doctorName;
    private Timestamp admissionDate;
    private Timestamp dischargeDate;
    private String reason;
    private String dischargeSummary;
    private String status; // ADMITTED, DISCHARGED, TRANSFERRED
    private BigDecimal totalCost;

    public Admission() {}

    public int getAdmissionId() { return admissionId; }
    public void setAdmissionId(int admissionId) { this.admissionId = admissionId; }

    public int getPatientId() { return patientId; }
    public void setPatientId(int patientId) { this.patientId = patientId; }

    public String getPatientName() { return patientName; }
    public void setPatientName(String patientName) { this.patientName = patientName; }

    public String getPatientPhone() { return patientPhone; }
    public void setPatientPhone(String patientPhone) { this.patientPhone = patientPhone; }

    public int getBedId() { return bedId; }
    public void setBedId(int bedId) { this.bedId = bedId; }

    public String getBedNumber() { return bedNumber; }
    public void setBedNumber(String bedNumber) { this.bedNumber = bedNumber; }

    public String getWardName() { return wardName; }
    public void setWardName(String wardName) { this.wardName = wardName; }

    public int getDoctorId() { return doctorId; }
    public void setDoctorId(int doctorId) { this.doctorId = doctorId; }

    public String getDoctorName() { return doctorName; }
    public void setDoctorName(String doctorName) { this.doctorName = doctorName; }

    public Timestamp getAdmissionDate() { return admissionDate; }
    public void setAdmissionDate(Timestamp admissionDate) { this.admissionDate = admissionDate; }

    public Timestamp getDischargeDate() { return dischargeDate; }
    public void setDischargeDate(Timestamp dischargeDate) { this.dischargeDate = dischargeDate; }

    public String getReason() { return reason; }
    public void setReason(String reason) { this.reason = reason; }

    public String getDischargeSummary() { return dischargeSummary; }
    public void setDischargeSummary(String dischargeSummary) { this.dischargeSummary = dischargeSummary; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public BigDecimal getTotalCost() { return totalCost; }
    public void setTotalCost(BigDecimal totalCost) { this.totalCost = totalCost; }

    public String getStatusBadgeClass() {
        if ("ADMITTED".equalsIgnoreCase(status)) return "badge bg-primary";
        if ("DISCHARGED".equalsIgnoreCase(status)) return "badge bg-success";
        return "badge bg-secondary";
    }
}
