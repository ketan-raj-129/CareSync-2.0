package com.caresync.dao;

import com.caresync.model.MedicalRecord;
import com.caresync.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * MedicalRecordDAO handles patient medical histories, diagnoses, and prescriptions.
 * Demonstrates GenericDAO implementation and SQL error handling.
 */
public class MedicalRecordDAO implements GenericDAO<MedicalRecord> {

    @Override
    public MedicalRecord getById(int recordId) {
        String sql = "SELECT m.*, uDoc.full_name AS doctor_name, d.specialization AS doctor_specialization, " +
                     "uPat.full_name AS patient_name, a.appointment_date " +
                     "FROM medical_records m " +
                     "JOIN doctors d ON m.doctor_id = d.doctor_id " +
                     "JOIN users uDoc ON d.user_id = uDoc.user_id " +
                     "JOIN patients p ON m.patient_id = p.patient_id " +
                     "JOIN users uPat ON p.user_id = uPat.user_id " +
                     "LEFT JOIN appointments a ON m.appointment_id = a.appointment_id " +
                     "WHERE m.record_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, recordId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToRecord(rs);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    @Override
    public List<MedicalRecord> getAll() {
        List<MedicalRecord> list = new ArrayList<>();
        String sql = "SELECT m.*, uDoc.full_name AS doctor_name, d.specialization AS doctor_specialization, " +
                     "uPat.full_name AS patient_name, a.appointment_date " +
                     "FROM medical_records m " +
                     "JOIN doctors d ON m.doctor_id = d.doctor_id " +
                     "JOIN users uDoc ON d.user_id = uDoc.user_id " +
                     "JOIN patients p ON m.patient_id = p.patient_id " +
                     "JOIN users uPat ON p.user_id = uPat.user_id " +
                     "LEFT JOIN appointments a ON m.appointment_id = a.appointment_id " +
                     "ORDER BY m.created_at DESC";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                list.add(mapResultSetToRecord(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<MedicalRecord> getByPatientId(int patientId) {
        List<MedicalRecord> list = new ArrayList<>();
        String sql = "SELECT m.*, uDoc.full_name AS doctor_name, d.specialization AS doctor_specialization, " +
                     "uPat.full_name AS patient_name, a.appointment_date " +
                     "FROM medical_records m " +
                     "JOIN doctors d ON m.doctor_id = d.doctor_id " +
                     "JOIN users uDoc ON d.user_id = uDoc.user_id " +
                     "JOIN patients p ON m.patient_id = p.patient_id " +
                     "JOIN users uPat ON p.user_id = uPat.user_id " +
                     "LEFT JOIN appointments a ON m.appointment_id = a.appointment_id " +
                     "WHERE m.patient_id = ? " +
                     "ORDER BY m.created_at DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, patientId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapResultSetToRecord(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<MedicalRecord> getByDoctorId(int doctorId) {
        List<MedicalRecord> list = new ArrayList<>();
        String sql = "SELECT m.*, uDoc.full_name AS doctor_name, d.specialization AS doctor_specialization, " +
                     "uPat.full_name AS patient_name, a.appointment_date " +
                     "FROM medical_records m " +
                     "JOIN doctors d ON m.doctor_id = d.doctor_id " +
                     "JOIN users uDoc ON d.user_id = uDoc.user_id " +
                     "JOIN patients p ON m.patient_id = p.patient_id " +
                     "JOIN users uPat ON p.user_id = uPat.user_id " +
                     "LEFT JOIN appointments a ON m.appointment_id = a.appointment_id " +
                     "WHERE m.doctor_id = ? " +
                     "ORDER BY m.created_at DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, doctorId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapResultSetToRecord(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public MedicalRecord getByAppointmentId(int appointmentId) {
        String sql = "SELECT m.*, uDoc.full_name AS doctor_name, d.specialization AS doctor_specialization, " +
                     "uPat.full_name AS patient_name, a.appointment_date " +
                     "FROM medical_records m " +
                     "JOIN doctors d ON m.doctor_id = d.doctor_id " +
                     "JOIN users uDoc ON d.user_id = uDoc.user_id " +
                     "JOIN patients p ON m.patient_id = p.patient_id " +
                     "JOIN users uPat ON p.user_id = uPat.user_id " +
                     "LEFT JOIN appointments a ON m.appointment_id = a.appointment_id " +
                     "WHERE m.appointment_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, appointmentId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToRecord(rs);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    @Override
    public boolean save(MedicalRecord record) {
        String sql = "INSERT INTO medical_records (patient_id, doctor_id, appointment_id, diagnosis, prescription, notes) VALUES (?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, record.getPatientId());
            ps.setInt(2, record.getDoctorId());
            if (record.getAppointmentId() != null) {
                ps.setInt(3, record.getAppointmentId());
            } else {
                ps.setNull(3, Types.INTEGER);
            }
            ps.setString(4, record.getDiagnosis());
            ps.setString(5, record.getPrescription());
            ps.setString(6, record.getNotes());

            int rows = ps.executeUpdate();
            if (rows > 0) {
                try (ResultSet generatedKeys = ps.getGeneratedKeys()) {
                    if (generatedKeys.next()) {
                        record.setRecordId(generatedKeys.getInt(1));
                    }
                }
                return true;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    @Override
    public boolean update(MedicalRecord record) {
        String sql = "UPDATE medical_records SET diagnosis = ?, prescription = ?, notes = ? WHERE record_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, record.getDiagnosis());
            ps.setString(2, record.getPrescription());
            ps.setString(3, record.getNotes());
            ps.setInt(4, record.getRecordId());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    @Override
    public boolean delete(int recordId) {
        String sql = "DELETE FROM medical_records WHERE record_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, recordId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    private MedicalRecord mapResultSetToRecord(ResultSet rs) throws SQLException {
        MedicalRecord record = new MedicalRecord();
        record.setRecordId(rs.getInt("record_id"));
        record.setPatientId(rs.getInt("patient_id"));
        record.setDoctorId(rs.getInt("doctor_id"));
        int apptId = rs.getInt("appointment_id");
        if (!rs.wasNull()) {
            record.setAppointmentId(apptId);
        }
        record.setDiagnosis(rs.getString("diagnosis"));
        record.setPrescription(rs.getString("prescription"));
        record.setNotes(rs.getString("notes"));
        record.setCreatedAt(rs.getTimestamp("created_at"));

        record.setDoctorName(rs.getString("doctor_name"));
        record.setDoctorSpecialization(rs.getString("doctor_specialization"));
        record.setPatientName(rs.getString("patient_name"));
        record.setAppointmentDate(rs.getDate("appointment_date"));
        return record;
    }
}
