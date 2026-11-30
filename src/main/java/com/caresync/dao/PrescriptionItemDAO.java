package com.caresync.dao;

import com.caresync.model.PrescriptionItem;
import com.caresync.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class PrescriptionItemDAO {

    public List<PrescriptionItem> getByRecordId(int recordId) {
        List<PrescriptionItem> list = new ArrayList<>();
        String sql = "SELECT pi.*, m.name as med_name, u.full_name as disp_user_name " +
                     "FROM prescription_items pi " +
                     "LEFT JOIN medicines m ON pi.medicine_id = m.medicine_id " +
                     "LEFT JOIN users u ON pi.dispensed_by = u.user_id " +
                     "WHERE pi.record_id = ? ORDER BY pi.item_id ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, recordId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapResultSet(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<PrescriptionItem> getAllPending() {
        List<PrescriptionItem> list = new ArrayList<>();
        String sql = "SELECT pi.*, m.name as med_name, u.full_name as disp_user_name " +
                     "FROM prescription_items pi " +
                     "LEFT JOIN medicines m ON pi.medicine_id = m.medicine_id " +
                     "LEFT JOIN users u ON pi.dispensed_by = u.user_id " +
                     "WHERE pi.dispensed = FALSE ORDER BY pi.item_id DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapResultSet(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public boolean save(PrescriptionItem item) {
        String sql = "INSERT INTO prescription_items (record_id, medicine_id, medicine_name, dosage, frequency, duration, instructions, quantity, dispensed) " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, item.getRecordId());
            if (item.getMedicineId() != null && item.getMedicineId() > 0) {
                ps.setInt(2, item.getMedicineId());
            } else {
                ps.setNull(2, Types.INTEGER);
            }
            ps.setString(3, item.getMedicineName() != null ? item.getMedicineName() : "Prescribed Medication");
            ps.setString(4, item.getDosage());
            ps.setString(5, item.getFrequency());
            ps.setString(6, item.getDuration());
            ps.setString(7, item.getInstructions());
            ps.setInt(8, item.getQuantity() > 0 ? item.getQuantity() : 1);
            ps.setBoolean(9, item.isDispensed());

            int affected = ps.executeUpdate();
            if (affected > 0) {
                try (ResultSet rs = ps.getGeneratedKeys()) {
                    if (rs.next()) {
                        item.setItemId(rs.getInt(1));
                    }
                }
                return true;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean markDispensed(Connection conn, int itemId, int dispensedBy) throws SQLException {
        String sql = "UPDATE prescription_items SET dispensed = TRUE, dispensed_at = CURRENT_TIMESTAMP, dispensed_by = ? WHERE item_id = ?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, dispensedBy);
            ps.setInt(2, itemId);
            return ps.executeUpdate() > 0;
        }
    }

    public PrescriptionItem getById(int itemId) {
        String sql = "SELECT pi.*, m.name as med_name, u.full_name as disp_user_name " +
                     "FROM prescription_items pi " +
                     "LEFT JOIN medicines m ON pi.medicine_id = m.medicine_id " +
                     "LEFT JOIN users u ON pi.dispensed_by = u.user_id " +
                     "WHERE pi.item_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, itemId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapResultSet(rs);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    private PrescriptionItem mapResultSet(ResultSet rs) throws SQLException {
        PrescriptionItem pi = new PrescriptionItem();
        pi.setItemId(rs.getInt("item_id"));
        pi.setRecordId(rs.getInt("record_id"));
        int medId = rs.getInt("medicine_id");
        if (!rs.wasNull()) {
            pi.setMedicineId(medId);
        }
        String medName = rs.getString("medicine_name");
        if (medName == null || medName.isEmpty()) {
            medName = rs.getString("med_name");
        }
        pi.setMedicineName(medName);
        pi.setDosage(rs.getString("dosage"));
        pi.setFrequency(rs.getString("frequency"));
        pi.setDuration(rs.getString("duration"));
        pi.setInstructions(rs.getString("instructions"));
        pi.setQuantity(rs.getInt("quantity"));
        pi.setDispensed(rs.getBoolean("dispensed"));
        pi.setDispensedAt(rs.getTimestamp("dispensed_at"));
        int dispBy = rs.getInt("dispensed_by");
        if (!rs.wasNull()) {
            pi.setDispensedBy(dispBy);
        }
        pi.setDispensedByName(rs.getString("disp_user_name"));
        return pi;
    }
}
