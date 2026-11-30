package com.caresync.service;

import com.caresync.dao.AuditLogDAO;
import com.caresync.dao.MedicineDAO;
import com.caresync.dao.NotificationDAO;
import com.caresync.dao.PrescriptionItemDAO;
import com.caresync.model.AuditLog;
import com.caresync.model.Medicine;
import com.caresync.model.Notification;
import com.caresync.model.PrescriptionItem;
import com.caresync.util.DBConnection;

import java.sql.Connection;
import java.sql.SQLException;
import java.util.List;

public class PharmacyService {

    private final MedicineDAO medicineDAO;
    private final PrescriptionItemDAO prescriptionItemDAO;
    private final NotificationDAO notificationDAO;
    private final AuditLogDAO auditLogDAO;

    public PharmacyService() {
        this.medicineDAO = new MedicineDAO();
        this.prescriptionItemDAO = new PrescriptionItemDAO();
        this.notificationDAO = new NotificationDAO();
        this.auditLogDAO = new AuditLogDAO();
    }

    public List<Medicine> getAllMedicines() {
        return medicineDAO.getAll();
    }

    public List<Medicine> getLowStockMedicines() {
        return medicineDAO.getLowStockMedicines();
    }

    public Medicine getMedicineById(int medicineId) {
        return medicineDAO.getById(medicineId);
    }

    public boolean saveMedicine(Medicine medicine, int pharmacistId, String ipAddress) {
        boolean saved = medicineDAO.save(medicine);
        if (saved) {
            auditLogDAO.log(new AuditLog(pharmacistId, "CREATE_MEDICINE", "MEDICINE", medicine.getMedicineId(),
                    "Added medicine: " + medicine.getName() + " (" + medicine.getStrength() + ")", ipAddress));
        }
        return saved;
    }

    public boolean updateMedicine(Medicine medicine, int pharmacistId, String ipAddress) {
        boolean updated = medicineDAO.update(medicine);
        if (updated) {
            auditLogDAO.log(new AuditLog(pharmacistId, "UPDATE_MEDICINE", "MEDICINE", medicine.getMedicineId(),
                    "Updated medicine: " + medicine.getName(), ipAddress));
        }
        return updated;
    }

    public boolean restockMedicine(int medicineId, int quantity, int pharmacistId, String ipAddress) {
        boolean restocked = medicineDAO.restock(medicineId, quantity);
        if (restocked) {
            auditLogDAO.log(new AuditLog(pharmacistId, "RESTOCK_MEDICINE", "MEDICINE", medicineId,
                    "Restocked +" + quantity + " units", ipAddress));
        }
        return restocked;
    }

    public List<PrescriptionItem> getPendingPrescriptions() {
        return prescriptionItemDAO.getAllPending();
    }

    public List<PrescriptionItem> getPrescriptionsByRecord(int recordId) {
        return prescriptionItemDAO.getByRecordId(recordId);
    }

    public boolean savePrescriptionItem(PrescriptionItem item) {
        return prescriptionItemDAO.save(item);
    }

    /**
     * Atomically dispenses a prescription item:
     * 1. If linked to medicine inventory, verifies and deducts stock
     * 2. Marks item as dispensed with timestamp and pharmacist ID
     * 3. Logs audit event
     */
    public boolean dispensePrescriptionItem(int itemId, int pharmacistId, String ipAddress) {
        PrescriptionItem item = prescriptionItemDAO.getById(itemId);
        if (item == null || item.isDispensed()) {
            return false;
        }

        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            if (item.getMedicineId() != null && item.getMedicineId() > 0) {
                boolean deducted = medicineDAO.deductStock(conn, item.getMedicineId(), item.getQuantity());
                if (!deducted) {
                    conn.rollback();
                    return false; // Insufficient stock
                }
            }

            boolean marked = prescriptionItemDAO.markDispensed(conn, itemId, pharmacistId);
            if (!marked) {
                conn.rollback();
                return false;
            }

            conn.commit();

            auditLogDAO.log(new AuditLog(pharmacistId, "DISPENSE_MEDICINE", "PRESCRIPTION_ITEM", itemId,
                    "Dispensed " + item.getQuantity() + "x " + item.getMedicineName(), ipAddress));
            return true;
        } catch (SQLException e) {
            if (conn != null) {
                try { conn.rollback(); } catch (SQLException ex) { ex.printStackTrace(); }
            }
            e.printStackTrace();
        } finally {
            if (conn != null) {
                try { conn.setAutoCommit(true); conn.close(); } catch (SQLException ex) { ex.printStackTrace(); }
            }
        }
        return false;
    }
}
