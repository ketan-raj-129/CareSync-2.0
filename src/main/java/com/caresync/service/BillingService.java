package com.caresync.service;

import com.caresync.dao.AuditLogDAO;
import com.caresync.dao.BillingDAO;
import com.caresync.model.AuditLog;
import com.caresync.model.Invoice;
import com.caresync.model.InvoiceItem;
import com.caresync.model.Payment;

import java.math.BigDecimal;
import java.sql.Date;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

public class BillingService {

    private final BillingDAO billingDAO;
    private final AuditLogDAO auditLogDAO;

    public BillingService() {
        this.billingDAO = new BillingDAO();
        this.auditLogDAO = new AuditLogDAO();
    }

    public List<Invoice> getAllInvoices() {
        return billingDAO.getAllInvoices();
    }

    public List<Invoice> getInvoicesByPatient(int patientId) {
        return billingDAO.getInvoicesByPatient(patientId);
    }

    public Invoice getInvoiceById(int invoiceId) {
        return billingDAO.getInvoiceById(invoiceId);
    }

    public BigDecimal getTotalRevenue() {
        return billingDAO.getTotalRevenue();
    }

    public Invoice createInvoice(int patientId, Integer appointmentId, Integer admissionId, List<InvoiceItem> items, int creatorUserId, String ipAddress) {
        BigDecimal total = BigDecimal.ZERO;
        for (InvoiceItem item : items) {
            if (item.getTotalPrice() != null) {
                total = total.add(item.getTotalPrice());
            } else if (item.getUnitPrice() != null) {
                BigDecimal lineTotal = item.getUnitPrice().multiply(BigDecimal.valueOf(item.getQuantity()));
                item.setTotalPrice(lineTotal);
                total = total.add(lineTotal);
            }
        }

        String invNum = "INV-" + LocalDate.now().getYear() + "-" + UUID.randomUUID().toString().substring(0, 6).toUpperCase();
        Invoice invoice = new Invoice();
        invoice.setInvoiceNumber(invNum);
        invoice.setPatientId(patientId);
        invoice.setAppointmentId(appointmentId);
        invoice.setAdmissionId(admissionId);
        invoice.setTotalAmount(total);
        invoice.setPaidAmount(BigDecimal.ZERO);
        invoice.setBalance(total);
        invoice.setStatus("PENDING");
        invoice.setDueDate(Date.valueOf(LocalDate.now().plusDays(15)));

        boolean created = billingDAO.createInvoice(invoice);
        if (created) {
            for (InvoiceItem item : items) {
                item.setInvoiceId(invoice.getInvoiceId());
                billingDAO.addInvoiceItem(item);
            }
            auditLogDAO.log(new AuditLog(creatorUserId, "CREATE_INVOICE", "INVOICE", invoice.getInvoiceId(),
                    "Created invoice " + invNum + " for $" + total, ipAddress));
            return billingDAO.getInvoiceById(invoice.getInvoiceId());
        }
        return null;
    }

    public boolean recordPayment(int invoiceId, BigDecimal amount, String method, String ref, String notes, int receivedBy, String ipAddress) {
        Payment payment = new Payment();
        payment.setInvoiceId(invoiceId);
        payment.setAmount(amount);
        payment.setPaymentMethod(method);
        payment.setTransactionRef(ref);
        payment.setNotes(notes);
        payment.setReceivedBy(receivedBy);

        boolean recorded = billingDAO.recordPayment(payment);
        if (recorded) {
            auditLogDAO.log(new AuditLog(receivedBy, "RECORD_PAYMENT", "PAYMENT", payment.getPaymentId(),
                    "Received $" + amount + " via " + method + " for Invoice #" + invoiceId, ipAddress));
        }
        return recorded;
    }
}
