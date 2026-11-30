package com.caresync.dao;

import com.caresync.model.Medicine;
import com.caresync.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class MedicineDAO {

    public List<Medicine> getAll() {
        List<Medicine> list = new ArrayList<>();
        String sql = "SELECT * FROM medicines ORDER BY name ASC";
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

    public List<Medicine> getLowStockMedicines() {
        List<Medicine> list = new ArrayList<>();
        String sql = "SELECT * FROM medicines WHERE stock_quantity <= reorder_level ORDER BY stock_quantity ASC";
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

    public Medicine getById(int medicineId) {
        String sql = "SELECT * FROM medicines WHERE medicine_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, medicineId);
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

    public boolean save(Medicine med) {
        String sql = "INSERT INTO medicines (name, generic_name, category, dosage_form, form, strength, manufacturer, " +
                     "unit_price, stock_quantity, reorder_level, expiry_date, status) " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, med.getName());
            ps.setString(2, med.getGenericName());
            ps.setString(3, med.getCategory());
            ps.setString(4, med.getForm() != null ? med.getForm() : "Tablet");
            ps.setString(5, med.getForm());
            ps.setString(6, med.getStrength());
            ps.setString(7, med.getManufacturer());
            ps.setBigDecimal(8, med.getUnitPrice());
            ps.setInt(9, med.getStockQuantity());
            ps.setInt(10, med.getReorderLevel());
            ps.setDate(11, med.getExpiryDate());
            ps.setString(12, med.getStatus() != null ? med.getStatus() : "ACTIVE");

            int affected = ps.executeUpdate();
            if (affected > 0) {
                try (ResultSet generatedKeys = ps.getGeneratedKeys()) {
                    if (generatedKeys.next()) {
                        med.setMedicineId(generatedKeys.getInt(1));
                    }
                }
                return true;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean update(Medicine med) {
        String sql = "UPDATE medicines SET name = ?, generic_name = ?, category = ?, form = ?, strength = ?, " +
                     "manufacturer = ?, unit_price = ?, stock_quantity = ?, reorder_level = ?, expiry_date = ?, status = ? " +
                     "WHERE medicine_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, med.getName());
            ps.setString(2, med.getGenericName());
            ps.setString(3, med.getCategory());
            ps.setString(4, med.getForm());
            ps.setString(5, med.getStrength());
            ps.setString(6, med.getManufacturer());
            ps.setBigDecimal(7, med.getUnitPrice());
            ps.setInt(8, med.getStockQuantity());
            ps.setInt(9, med.getReorderLevel());
            ps.setDate(10, med.getExpiryDate());
            ps.setString(11, med.getStatus());
            ps.setInt(12, med.getMedicineId());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean deductStock(Connection conn, int medicineId, int quantity) throws SQLException {
        String sql = "UPDATE medicines SET stock_quantity = stock_quantity - ?, " +
                     "status = CASE WHEN (stock_quantity - ?) <= 0 THEN 'OUT_OF_STOCK' " +
                     "WHEN (stock_quantity - ?) <= reorder_level THEN 'LOW_STOCK' ELSE 'ACTIVE' END " +
                     "WHERE medicine_id = ? AND stock_quantity >= ?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, quantity);
            ps.setInt(2, quantity);
            ps.setInt(3, quantity);
            ps.setInt(4, medicineId);
            ps.setInt(5, quantity);
            return ps.executeUpdate() > 0;
        }
    }

    public boolean restock(int medicineId, int quantity) {
        String sql = "UPDATE medicines SET stock_quantity = stock_quantity + ?, " +
                     "status = CASE WHEN (stock_quantity + ?) > reorder_level THEN 'ACTIVE' ELSE 'LOW_STOCK' END " +
                     "WHERE medicine_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, quantity);
            ps.setInt(2, quantity);
            ps.setInt(3, medicineId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    private Medicine mapResultSet(ResultSet rs) throws SQLException {
        Medicine m = new Medicine();
        m.setMedicineId(rs.getInt("medicine_id"));
        m.setName(rs.getString("name"));
        String gen = rs.getString("generic_name");
        m.setGenericName(gen != null && !gen.isEmpty() ? gen : rs.getString("name"));
        m.setCategory(rs.getString("category"));
        String form = rs.getString("form");
        m.setForm(form != null && !form.isEmpty() ? form : rs.getString("dosage_form"));
        m.setStrength(rs.getString("strength"));
        m.setManufacturer(rs.getString("manufacturer"));
        m.setUnitPrice(rs.getBigDecimal("unit_price"));
        m.setStockQuantity(rs.getInt("stock_quantity"));
        m.setReorderLevel(rs.getInt("reorder_level"));
        m.setExpiryDate(rs.getDate("expiry_date"));
        m.setStatus(rs.getString("status"));
        m.setCreatedAt(rs.getTimestamp("created_at"));
        return m;
    }
}
