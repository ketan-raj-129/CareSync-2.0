package com.caresync.service;

import com.caresync.dao.AdmissionDAO;
import com.caresync.dao.AuditLogDAO;
import com.caresync.model.Admission;
import com.caresync.model.AuditLog;
import com.caresync.model.Bed;
import com.caresync.model.InvoiceItem;
import com.caresync.model.Ward;

import java.math.BigDecimal;
import java.sql.Timestamp;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.List;

public class AdmissionService {

    private final AdmissionDAO admissionDAO;
    private final AuditLogDAO auditLogDAO;
    private final BillingService billingService;

    public AdmissionService() {
        this.admissionDAO = new AdmissionDAO();
        this.auditLogDAO = new AuditLogDAO();
        this.billingService = new BillingService();
    }

    public List<Ward> getAllWards() {
        return admissionDAO.getAllWards();
    }

    public List<Bed> getBedsByWard(int wardId) {
        return admissionDAO.getBedsByWard(wardId);
    }

    public List<Bed> getAvailableBeds() {
        return admissionDAO.getAvailableBeds();
    }

    public List<Admission> getActiveAdmissions() {
        return admissionDAO.getActiveAdmissions();
    }

    public List<Admission> getAllAdmissions() {
        return admissionDAO.getAllAdmissions();
    }

    public List<Admission> getAdmissionsByPatient(int patientId) {
        return admissionDAO.getAdmissionsByPatient(patientId);
    }

    public Admission getAdmissionById(int admissionId) {
        return admissionDAO.getAdmissionById(admissionId);
    }

    public boolean admitPatient(int patientId, int bedId, int doctorId, String reason, int staffUserId, String ipAddress) {
        Admission admission = new Admission();
        admission.setPatientId(patientId);
        admission.setBedId(bedId);
        admission.setDoctorId(doctorId);
        admission.setReason(reason);

        boolean admitted = admissionDAO.admitPatient(admission);
        if (admitted) {
            auditLogDAO.log(new AuditLog(staffUserId, "ADMIT_PATIENT", "ADMISSION", admission.getAdmissionId(),
                    "Admitted patient #" + patientId + " to bed #" + bedId, ipAddress));
        }
        return admitted;
    }

    public boolean dischargePatient(int admissionId, String summary, int staffUserId, String ipAddress) {
        Admission admission = admissionDAO.getAdmissionById(admissionId);
        if (admission == null || !"ADMITTED".equalsIgnoreCase(admission.getStatus())) {
            return false;
        }

        // Calculate days stayed (minimum 1 day)
        long days = 1;
        if (admission.getAdmissionDate() != null) {
            long hours = ChronoUnit.HOURS.between(admission.getAdmissionDate().toInstant(), new Timestamp(System.currentTimeMillis()).toInstant());
            days = Math.max(1, (hours + 23) / 24);
        }

        // Daily rate estimation (default 150.00 if ward rate not readily available)
        BigDecimal dailyRate = new BigDecimal("150.00");
        BigDecimal totalCost = dailyRate.multiply(BigDecimal.valueOf(days));

        boolean discharged = admissionDAO.dischargePatient(admissionId, summary, totalCost);
        if (discharged) {
            // Automatically generate room stay billing invoice
            List<InvoiceItem> items = new ArrayList<>();
            items.add(new InvoiceItem(0, "ROOM_CHARGE", "Inpatient Bed Stay (" + admission.getWardName() + " - " + admission.getBedNumber() + ") for " + days + " days", (int) days, dailyRate, totalCost));
            billingService.createInvoice(admission.getPatientId(), null, admissionId, items, staffUserId, ipAddress);

            auditLogDAO.log(new AuditLog(staffUserId, "DISCHARGE_PATIENT", "ADMISSION", admissionId,
                    "Discharged patient #" + admission.getPatientId() + ". Billed for " + days + " days ($" + totalCost + ")", ipAddress));
        }
        return discharged;
    }
}
