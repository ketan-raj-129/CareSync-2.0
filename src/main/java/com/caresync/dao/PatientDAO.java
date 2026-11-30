package com.caresync.dao;

import com.caresync.model.Patient;
import com.caresync.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * PatientDAO handles patient profiles and joins with users table.
 */
public class PatientDAO implements GenericDAO<Patient> {

    @Override
    public Patient getById(int patientId) {
        String sql = "SELECT u.user_id, u.full_name, u.email, u.password, u.phone, u.status, u.created_at, " +
                     "p.patient_id, p.date_of_birth, p.gender, p.address, p.blood_group " +
                     "FROM patients p JOIN users u ON p.user_id = u.user_id WHERE p.patient_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, patientId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToPatient(rs);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public Patient getByUserId(int userId) {
        String sql = "SELECT u.user_id, u.full_name, u.email, u.password, u.phone, u.status, u.created_at, " +
                     "p.patient_id, p.date_of_birth, p.gender, p.address, p.blood_group " +
                     "FROM patients p JOIN users u ON p.user_id = u.user_id WHERE p.user_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToPatient(rs);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    @Override
    public List<Patient> getAll() {
        List<Patient> patients = new ArrayList<>();
        String sql = "SELECT u.user_id, u.full_name, u.email, u.password, u.phone, u.status, u.created_at, " +
                     "p.patient_id, p.date_of_birth, p.gender, p.address, p.blood_group " +
                     "FROM patients p JOIN users u ON p.user_id = u.user_id ORDER BY p.patient_id ASC";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                patients.add(mapResultSetToPatient(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return patients;
    }

    @Override
    public boolean save(Patient patient) {
        String sql = "INSERT INTO patients (user_id, date_of_birth, gender, address, blood_group) VALUES (?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, patient.getUserId());
            ps.setDate(2, patient.getDateOfBirth());
            ps.setString(3, patient.getGender());
            ps.setString(4, patient.getAddress());
            ps.setString(5, patient.getBloodGroup());

            int rows = ps.executeUpdate();
            if (rows > 0) {
                try (ResultSet generatedKeys = ps.getGeneratedKeys()) {
                    if (generatedKeys.next()) {
                        patient.setPatientId(generatedKeys.getInt(1));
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
    public boolean update(Patient patient) {
        String sqlPatient = "UPDATE patients SET date_of_birth = ?, gender = ?, address = ?, blood_group = ? WHERE patient_id = ?";
        String sqlUser = "UPDATE users SET full_name = ?, phone = ? WHERE user_id = ?";

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try (PreparedStatement psPat = conn.prepareStatement(sqlPatient);
                 PreparedStatement psUser = conn.prepareStatement(sqlUser)) {

                psPat.setDate(1, patient.getDateOfBirth());
                psPat.setString(2, patient.getGender());
                psPat.setString(3, patient.getAddress());
                psPat.setString(4, patient.getBloodGroup());
                psPat.setInt(5, patient.getPatientId());
                psPat.executeUpdate();

                psUser.setString(1, patient.getFullName());
                psUser.setString(2, patient.getPhone());
                psUser.setInt(3, patient.getUserId());
                psUser.executeUpdate();

                conn.commit();
                return true;
            } catch (SQLException ex) {
                conn.rollback();
                throw ex;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    @Override
    public boolean delete(int patientId) {
        String sql = "DELETE FROM patients WHERE patient_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, patientId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    private Patient mapResultSetToPatient(ResultSet rs) throws SQLException {
        Patient patient = new Patient();
        patient.setUserId(rs.getInt("user_id"));
        patient.setFullName(rs.getString("full_name"));
        patient.setEmail(rs.getString("email"));
        patient.setPassword(rs.getString("password"));
        patient.setPhone(rs.getString("phone"));
        patient.setStatus(rs.getString("status"));
        patient.setCreatedAt(rs.getTimestamp("created_at"));

        patient.setPatientId(rs.getInt("patient_id"));
        patient.setDateOfBirth(rs.getDate("date_of_birth"));
        patient.setGender(rs.getString("gender"));
        patient.setAddress(rs.getString("address"));
        patient.setBloodGroup(rs.getString("blood_group"));
        return patient;
    }
}
