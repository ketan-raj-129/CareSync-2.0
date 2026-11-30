package com.caresync.service;

import com.caresync.dao.*;
import com.caresync.model.AuditLog;
import com.caresync.model.Department;

import java.math.BigDecimal;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class HospitalAdminService {

    private final DepartmentDAO departmentDAO;
    private final AuditLogDAO auditLogDAO;
    private final BillingDAO billingDAO;
    private final MedicineDAO medicineDAO;
    private final LabDAO labDAO;
    private final AdmissionDAO admissionDAO;
    private final UserDAO userDAO;
    private final AppointmentDAO appointmentDAO;

    public HospitalAdminService() {
        this.departmentDAO = new DepartmentDAO();
        this.auditLogDAO = new AuditLogDAO();
        this.billingDAO = new BillingDAO();
        this.medicineDAO = new MedicineDAO();
        this.labDAO = new LabDAO();
        this.admissionDAO = new AdmissionDAO();
        this.userDAO = new UserDAO();
        this.appointmentDAO = new AppointmentDAO();
    }

    public Map<String, Object> getHospitalStats() {
        Map<String, Object> stats = new HashMap<>();
        stats.put("totalPatients", userDAO.countByRole("PATIENT"));
        stats.put("totalDoctors", userDAO.countByRole("DOCTOR"));
        stats.put("totalStaff", userDAO.countByRole("PHARMACIST") + userDAO.countByRole("LAB_TECHNICIAN") + userDAO.countByRole("RECEPTIONIST"));
        stats.put("totalAppointments", appointmentDAO.count());
        stats.put("totalRevenue", billingDAO.getTotalRevenue());
        stats.put("activeAdmissions", admissionDAO.getActiveAdmissions().size());
        stats.put("lowStockMedicines", medicineDAO.getLowStockMedicines().size());
        stats.put("pendingLabOrders", labDAO.getPendingOrders().size());
        return stats;
    }

    public List<Department> getAllDepartments() {
        return departmentDAO.getAll();
    }

    public Department getDepartmentById(int departmentId) {
        return departmentDAO.getById(departmentId);
    }

    public boolean saveDepartment(Department dept, int adminUserId, String ipAddress) {
        boolean saved = departmentDAO.save(dept);
        if (saved) {
            auditLogDAO.log(new AuditLog(adminUserId, "CREATE_DEPARTMENT", "DEPARTMENT", dept.getDepartmentId(),
                    "Created department: " + dept.getName() + " (" + dept.getCode() + ")", ipAddress));
        }
        return saved;
    }

    public boolean updateDepartment(Department dept, int adminUserId, String ipAddress) {
        boolean updated = departmentDAO.update(dept);
        if (updated) {
            auditLogDAO.log(new AuditLog(adminUserId, "UPDATE_DEPARTMENT", "DEPARTMENT", dept.getDepartmentId(),
                    "Updated department: " + dept.getName(), ipAddress));
        }
        return updated;
    }

    public List<AuditLog> getRecentAuditLogs(int limit) {
        return auditLogDAO.getRecentLogs(limit);
    }
}
