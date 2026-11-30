package com.caresync.dao;

import com.caresync.model.Admission;
import com.caresync.model.Bed;
import com.caresync.model.Ward;
import com.caresync.util.DBConnection;

import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class AdmissionDAO {

    public List<Ward> getAllWards() {
        List<Ward> list = new ArrayList<>();
        String sql = "SELECT w.*, d.name as dept_name, " +
                     "(SELECT COUNT(*) FROM beds b WHERE b.ward_id = w.ward_id AND b.status = 'AVAILABLE') as avail_beds " +
                     "FROM wards w " +
                     "LEFT JOIN departments d ON w.department_id = d.department_id " +
                     "ORDER BY w.floor_number, w.name";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Ward w = new Ward();
                w.setWardId(rs.getInt("ward_id"));
                w.setName(rs.getString("name"));
                w.setWardType(rs.getString("ward_type"));
                int deptId = rs.getInt("department_id");
                if (!rs.wasNull()) w.setDepartmentId(deptId);
                w.setDepartmentName(rs.getString("dept_name"));
                w.setTotalBeds(rs.getInt("total_beds"));
                w.setDailyRate(rs.getBigDecimal("daily_rate"));
                w.setFloorNumber(rs.getInt("floor_number"));
                w.setStatus(rs.getString("status"));
                w.setAvailableBeds(rs.getInt("avail_beds"));
                list.add(w);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Bed> getBedsByWard(int wardId) {
        List<Bed> list = new ArrayList<>();
        String sql = "SELECT b.*, w.name as ward_name, w.daily_rate " +
                     "FROM beds b " +
                     "JOIN wards w ON b.ward_id = w.ward_id " +
                     "WHERE b.ward_id = ? ORDER BY b.bed_number ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, wardId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Bed b = new Bed();
                    b.setBedId(rs.getInt("bed_id"));
                    b.setWardId(rs.getInt("ward_id"));
                    b.setWardName(rs.getString("ward_name"));
                    b.setBedNumber(rs.getString("bed_number"));
                    b.setStatus(rs.getString("status"));
                    b.setDailyRate(rs.getBigDecimal("daily_rate"));
                    list.add(b);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Bed> getAvailableBeds() {
        List<Bed> list = new ArrayList<>();
        String sql = "SELECT b.*, w.name as ward_name, w.daily_rate " +
                     "FROM beds b " +
                     "JOIN wards w ON b.ward_id = w.ward_id " +
                     "WHERE b.status = 'AVAILABLE' ORDER BY w.name, b.bed_number ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Bed b = new Bed();
                b.setBedId(rs.getInt("bed_id"));
                b.setWardId(rs.getInt("ward_id"));
                b.setWardName(rs.getString("ward_name"));
                b.setBedNumber(rs.getString("bed_number"));
                b.setStatus(rs.getString("status"));
                b.setDailyRate(rs.getBigDecimal("daily_rate"));
                list.add(b);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public boolean admitPatient(Admission admission) {
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            // Check if bed is available
            String checkBed = "SELECT status FROM beds WHERE bed_id = ? FOR UPDATE";
            try (PreparedStatement ps = conn.prepareStatement(checkBed)) {
                ps.setInt(1, admission.getBedId());
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        String st = rs.getString("status");
                        if (!"AVAILABLE".equalsIgnoreCase(st)) {
                            conn.rollback();
                            return false;
                        }
                    } else {
                        conn.rollback();
                        return false;
                    }
                }
            }

            // Insert admission
            String sql = "INSERT INTO admissions (patient_id, doctor_id, bed_id, admitting_doctor_id, reason, status) " +
                         "VALUES (?, ?, ?, ?, ?, 'ADMITTED')";
            try (PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
                ps.setInt(1, admission.getPatientId());
                ps.setInt(2, admission.getDoctorId());
                ps.setInt(3, admission.getBedId());
                ps.setInt(4, admission.getDoctorId());
                ps.setString(5, admission.getReason());
                ps.executeUpdate();
                try (ResultSet rs = ps.getGeneratedKeys()) {
                    if (rs.next()) {
                        admission.setAdmissionId(rs.getInt(1));
                    }
                }
            }

            // Set bed status to OCCUPIED
            String updateBed = "UPDATE beds SET status = 'OCCUPIED' WHERE bed_id = ?";
            try (PreparedStatement ps = conn.prepareStatement(updateBed)) {
                ps.setInt(1, admission.getBedId());
                ps.executeUpdate();
            }

            conn.commit();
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

    public boolean dischargePatient(int admissionId, String summary, BigDecimal totalCost) {
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            int bedId = 0;
            String getBed = "SELECT bed_id FROM admissions WHERE admission_id = ?";
            try (PreparedStatement ps = conn.prepareStatement(getBed)) {
                ps.setInt(1, admissionId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        bedId = rs.getInt("bed_id");
                    }
                }
            }

            if (bedId == 0) {
                conn.rollback();
                return false;
            }

            // Update admission
            String updateAdm = "UPDATE admissions SET status = 'DISCHARGED', discharge_date = CURRENT_TIMESTAMP, " +
                               "discharge_summary = ?, total_cost = ? WHERE admission_id = ?";
            try (PreparedStatement ps = conn.prepareStatement(updateAdm)) {
                ps.setString(1, summary);
                ps.setBigDecimal(2, totalCost != null ? totalCost : BigDecimal.ZERO);
                ps.setInt(3, admissionId);
                ps.executeUpdate();
            }

            // Mark bed available
            String updateBed = "UPDATE beds SET status = 'AVAILABLE' WHERE bed_id = ?";
            try (PreparedStatement ps = conn.prepareStatement(updateBed)) {
                ps.setInt(1, bedId);
                ps.executeUpdate();
            }

            conn.commit();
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

    public List<Admission> getActiveAdmissions() {
        return getAdmissionsWithFilter("WHERE a.status = 'ADMITTED' ORDER BY a.admission_date DESC", null);
    }

    public List<Admission> getAllAdmissions() {
        return getAdmissionsWithFilter("ORDER BY a.admission_id DESC", null);
    }

    public List<Admission> getAdmissionsByPatient(int patientId) {
        return getAdmissionsWithFilter("WHERE a.patient_id = ? ORDER BY a.admission_id DESC", patientId);
    }

    public Admission getAdmissionById(int admissionId) {
        List<Admission> list = getAdmissionsWithFilter("WHERE a.admission_id = ?", admissionId);
        return list.isEmpty() ? null : list.get(0);
    }

    private List<Admission> getAdmissionsWithFilter(String clause, Integer param) {
        List<Admission> list = new ArrayList<>();
        String sql = "SELECT a.*, up.full_name as patient_name, up.phone as patient_phone, " +
                     "b.bed_number, w.name as ward_name, ud.full_name as doctor_name " +
                     "FROM admissions a " +
                     "JOIN patients p ON a.patient_id = p.patient_id " +
                     "JOIN users up ON p.user_id = up.user_id " +
                     "JOIN beds b ON a.bed_id = b.bed_id " +
                     "JOIN wards w ON b.ward_id = w.ward_id " +
                     "JOIN doctors d ON a.admitting_doctor_id = d.doctor_id " +
                     "JOIN users ud ON d.user_id = ud.user_id " +
                     clause;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            if (param != null) {
                ps.setInt(1, param);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Admission a = new Admission();
                    a.setAdmissionId(rs.getInt("admission_id"));
                    a.setPatientId(rs.getInt("patient_id"));
                    a.setPatientName(rs.getString("patient_name"));
                    a.setPatientPhone(rs.getString("patient_phone"));
                    a.setBedId(rs.getInt("bed_id"));
                    a.setBedNumber(rs.getString("bed_number"));
                    a.setWardName(rs.getString("ward_name"));
                    a.setDoctorId(rs.getInt("admitting_doctor_id"));
                    a.setDoctorName(rs.getString("doctor_name"));
                    a.setAdmissionDate(rs.getTimestamp("admission_date"));
                    a.setDischargeDate(rs.getTimestamp("discharge_date"));
                    a.setReason(rs.getString("reason"));
                    a.setDischargeSummary(rs.getString("discharge_summary"));
                    a.setStatus(rs.getString("status"));
                    a.setTotalCost(rs.getBigDecimal("total_cost"));
                    list.add(a);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }
}
