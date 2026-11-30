package com.caresync.dao;

import com.caresync.model.LabOrder;
import com.caresync.model.LabTest;
import com.caresync.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class LabDAO {

    public List<LabTest> getAllActiveTests() {
        List<LabTest> list = new ArrayList<>();
        String sql = "SELECT * FROM lab_tests WHERE status = 'ACTIVE' ORDER BY category, test_name";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapTest(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public LabTest getTestById(int testId) {
        String sql = "SELECT * FROM lab_tests WHERE test_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, testId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapTest(rs);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean createOrder(LabOrder order) {
        String sql = "INSERT INTO lab_orders (appointment_id, patient_id, doctor_id, test_id, status, sample_collected) " +
                     "VALUES (?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            if (order.getAppointmentId() != null && order.getAppointmentId() > 0) {
                ps.setInt(1, order.getAppointmentId());
            } else {
                ps.setNull(1, Types.INTEGER);
            }
            ps.setInt(2, order.getPatientId());
            ps.setInt(3, order.getDoctorId());
            ps.setInt(4, order.getTestId());
            ps.setString(5, order.getStatus() != null ? order.getStatus() : "ORDERED");
            ps.setBoolean(6, order.isSampleCollected());

            int affected = ps.executeUpdate();
            if (affected > 0) {
                try (ResultSet rs = ps.getGeneratedKeys()) {
                    if (rs.next()) {
                        order.setOrderId(rs.getInt(1));
                    }
                }
                return true;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public List<LabOrder> getAllOrders() {
        return getOrdersWithFilter("WHERE 1=1 ORDER BY lo.order_id DESC", null);
    }

    public List<LabOrder> getOrdersByPatient(int patientId) {
        return getOrdersWithFilter("WHERE lo.patient_id = ? ORDER BY lo.order_id DESC", patientId);
    }

    public List<LabOrder> getOrdersByDoctor(int doctorId) {
        return getOrdersWithFilter("WHERE lo.doctor_id = ? ORDER BY lo.order_id DESC", doctorId);
    }

    public List<LabOrder> getPendingOrders() {
        return getOrdersWithFilter("WHERE lo.status IN ('ORDERED', 'SAMPLE_COLLECTED', 'IN_PROGRESS') ORDER BY lo.order_id ASC", null);
    }

    public LabOrder getOrderById(int orderId) {
        List<LabOrder> list = getOrdersWithFilter("WHERE lo.order_id = ?", orderId);
        return list.isEmpty() ? null : list.get(0);
    }

    private List<LabOrder> getOrdersWithFilter(String clause, Integer param) {
        List<LabOrder> list = new ArrayList<>();
        String sql = "SELECT lo.*, lt.test_name, lt.test_code, lt.price as test_price, lt.normal_range as ref_range, " +
                     "up.full_name as patient_name, ud.full_name as doctor_name, ut.full_name as tech_name " +
                     "FROM lab_orders lo " +
                     "JOIN lab_tests lt ON lo.test_id = lt.test_id " +
                     "JOIN patients p ON lo.patient_id = p.patient_id " +
                     "JOIN users up ON p.user_id = up.user_id " +
                     "JOIN doctors d ON lo.doctor_id = d.doctor_id " +
                     "JOIN users ud ON d.user_id = ud.user_id " +
                     "LEFT JOIN users ut ON lo.technician_id = ut.user_id " +
                     clause;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            if (param != null) {
                ps.setInt(1, param);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapOrder(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public boolean updateStatus(int orderId, String status) {
        String sql = "UPDATE lab_orders SET status = ?, sample_collected = (CASE WHEN ? IN ('SAMPLE_COLLECTED', 'IN_PROGRESS', 'COMPLETED') THEN TRUE ELSE sample_collected END) WHERE order_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setString(2, status);
            ps.setInt(3, orderId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean recordResults(int orderId, String resultValue, String remarks, int technicianId) {
        String sql = "UPDATE lab_orders SET status = 'COMPLETED', result_value = ?, remarks = ?, " +
                     "technician_id = ?, completed_date = CURRENT_TIMESTAMP WHERE order_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, resultValue);
            ps.setString(2, remarks);
            ps.setInt(3, technicianId);
            ps.setInt(4, orderId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    private LabTest mapTest(ResultSet rs) throws SQLException {
        LabTest t = new LabTest();
        t.setTestId(rs.getInt("test_id"));
        t.setTestName(rs.getString("test_name"));
        t.setTestCode(rs.getString("test_code"));
        t.setCategory(rs.getString("category"));
        t.setDescription(rs.getString("description"));
        t.setPrice(rs.getBigDecimal("price"));
        t.setTurnaroundHours(rs.getInt("turnaround_hours"));
        t.setSampleType(rs.getString("sample_type"));
        t.setNormalRange(rs.getString("normal_range"));
        t.setStatus(rs.getString("status"));
        t.setCreatedAt(rs.getTimestamp("created_at"));
        return t;
    }

    private LabOrder mapOrder(ResultSet rs) throws SQLException {
        LabOrder o = new LabOrder();
        o.setOrderId(rs.getInt("order_id"));
        int apptId = rs.getInt("appointment_id");
        if (!rs.wasNull()) {
            o.setAppointmentId(apptId);
        }
        o.setPatientId(rs.getInt("patient_id"));
        o.setPatientName(rs.getString("patient_name"));
        o.setDoctorId(rs.getInt("doctor_id"));
        o.setDoctorName(rs.getString("doctor_name"));
        o.setTestId(rs.getInt("test_id"));
        o.setTestName(rs.getString("test_name"));
        o.setTestCode(rs.getString("test_code"));
        o.setTestPrice(rs.getBigDecimal("test_price"));
        o.setOrderDate(rs.getTimestamp("order_date"));
        o.setStatus(rs.getString("status"));
        o.setSampleCollected(rs.getBoolean("sample_collected"));
        o.setResultValue(rs.getString("result_value"));
        String normalRange = rs.getString("ref_range");
        o.setNormalRange(normalRange);
        o.setRemarks(rs.getString("remarks"));
        o.setCompletedDate(rs.getTimestamp("completed_date"));
        int techId = rs.getInt("technician_id");
        if (!rs.wasNull()) {
            o.setTechnicianId(techId);
        }
        o.setTechnicianName(rs.getString("tech_name"));
        return o;
    }
}
