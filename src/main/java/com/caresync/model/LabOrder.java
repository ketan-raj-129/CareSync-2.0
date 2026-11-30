package com.caresync.model;

import java.io.Serializable;
import java.math.BigDecimal;
import java.sql.Timestamp;

public class LabOrder implements Serializable {
    private static final long serialVersionUID = 1L;

    private int orderId;
    private Integer appointmentId;
    private int patientId;
    private String patientName;
    private int doctorId;
    private String doctorName;
    private int testId;
    private String testName;
    private String testCode;
    private BigDecimal testPrice;
    private Timestamp orderDate;
    private String status; // ORDERED, SAMPLE_COLLECTED, IN_PROGRESS, COMPLETED, CANCELLED
    private boolean sampleCollected;
    private String resultValue;
    private String normalRange;
    private String remarks;
    private Timestamp completedDate;
    private Integer technicianId;
    private String technicianName;

    public LabOrder() {}

    public int getOrderId() { return orderId; }
    public void setOrderId(int orderId) { this.orderId = orderId; }

    public Integer getAppointmentId() { return appointmentId; }
    public void setAppointmentId(Integer appointmentId) { this.appointmentId = appointmentId; }

    public int getPatientId() { return patientId; }
    public void setPatientId(int patientId) { this.patientId = patientId; }

    public String getPatientName() { return patientName; }
    public void setPatientName(String patientName) { this.patientName = patientName; }

    public int getDoctorId() { return doctorId; }
    public void setDoctorId(int doctorId) { this.doctorId = doctorId; }

    public String getDoctorName() { return doctorName; }
    public void setDoctorName(String doctorName) { this.doctorName = doctorName; }

    public int getTestId() { return testId; }
    public void setTestId(int testId) { this.testId = testId; }

    public String getTestName() { return testName; }
    public void setTestName(String testName) { this.testName = testName; }

    public String getTestCode() { return testCode; }
    public void setTestCode(String testCode) { this.testCode = testCode; }

    public BigDecimal getTestPrice() { return testPrice; }
    public void setTestPrice(BigDecimal testPrice) { this.testPrice = testPrice; }

    public Timestamp getOrderDate() { return orderDate; }
    public void setOrderDate(Timestamp orderDate) { this.orderDate = orderDate; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public boolean isSampleCollected() { return sampleCollected; }
    public void setSampleCollected(boolean sampleCollected) { this.sampleCollected = sampleCollected; }

    public String getResultValue() { return resultValue; }
    public void setResultValue(String resultValue) { this.resultValue = resultValue; }

    public String getNormalRange() { return normalRange; }
    public void setNormalRange(String normalRange) { this.normalRange = normalRange; }

    public String getRemarks() { return remarks; }
    public void setRemarks(String remarks) { this.remarks = remarks; }

    public Timestamp getCompletedDate() { return completedDate; }
    public void setCompletedDate(Timestamp completedDate) { this.completedDate = completedDate; }

    public Integer getTechnicianId() { return technicianId; }
    public void setTechnicianId(Integer technicianId) { this.technicianId = technicianId; }

    public String getTechnicianName() { return technicianName; }
    public void setTechnicianName(String technicianName) { this.technicianName = technicianName; }

    public String getStatusBadgeClass() {
        if ("COMPLETED".equalsIgnoreCase(status)) return "badge bg-success";
        if ("IN_PROGRESS".equalsIgnoreCase(status)) return "badge bg-info text-dark";
        if ("SAMPLE_COLLECTED".equalsIgnoreCase(status)) return "badge bg-primary";
        if ("CANCELLED".equalsIgnoreCase(status)) return "badge bg-danger";
        return "badge bg-warning text-dark";
    }
}
