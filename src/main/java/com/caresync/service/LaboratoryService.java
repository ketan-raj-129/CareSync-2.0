package com.caresync.service;

import com.caresync.dao.AuditLogDAO;
import com.caresync.dao.LabDAO;
import com.caresync.dao.NotificationDAO;
import com.caresync.model.AuditLog;
import com.caresync.model.LabOrder;
import com.caresync.model.LabTest;
import com.caresync.model.Notification;

import java.util.List;

public class LaboratoryService {

    private final LabDAO labDAO;
    private final NotificationDAO notificationDAO;
    private final AuditLogDAO auditLogDAO;

    public LaboratoryService() {
        this.labDAO = new LabDAO();
        this.notificationDAO = new NotificationDAO();
        this.auditLogDAO = new AuditLogDAO();
    }

    public List<LabTest> getActiveTests() {
        return labDAO.getAllActiveTests();
    }

    public LabTest getTestById(int testId) {
        return labDAO.getTestById(testId);
    }

    public boolean orderTest(LabOrder order, int doctorUserId, String ipAddress) {
        boolean created = labDAO.createOrder(order);
        if (created) {
            auditLogDAO.log(new AuditLog(doctorUserId, "ORDER_LAB_TEST", "LAB_ORDER", order.getOrderId(),
                    "Ordered lab test ID: " + order.getTestId() + " for patient ID: " + order.getPatientId(), ipAddress));
        }
        return created;
    }

    public List<LabOrder> getAllOrders() {
        return labDAO.getAllOrders();
    }

    public List<LabOrder> getPendingOrders() {
        return labDAO.getPendingOrders();
    }

    public List<LabOrder> getOrdersByPatient(int patientId) {
        return labDAO.getOrdersByPatient(patientId);
    }

    public List<LabOrder> getOrdersByDoctor(int doctorId) {
        return labDAO.getOrdersByDoctor(doctorId);
    }

    public LabOrder getOrderById(int orderId) {
        return labDAO.getOrderById(orderId);
    }

    public boolean updateStatus(int orderId, String status, int technicianId, String ipAddress) {
        boolean updated = labDAO.updateStatus(orderId, status);
        if (updated) {
            auditLogDAO.log(new AuditLog(technicianId, "UPDATE_LAB_STATUS", "LAB_ORDER", orderId,
                    "Updated status to " + status, ipAddress));
        }
        return updated;
    }

    public boolean recordResults(int orderId, String resultValue, String remarks, int technicianId, String ipAddress) {
        boolean completed = labDAO.recordResults(orderId, resultValue, remarks, technicianId);
        if (completed) {
            auditLogDAO.log(new AuditLog(technicianId, "COMPLETE_LAB_TEST", "LAB_ORDER", orderId,
                    "Recorded test results: " + resultValue, ipAddress));
        }
        return completed;
    }
}
