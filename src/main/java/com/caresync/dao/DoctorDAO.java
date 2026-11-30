package com.caresync.dao;

import com.caresync.model.Doctor;
import com.caresync.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * DoctorDAO handles doctor details and joins with users table.
 */
public class DoctorDAO implements GenericDAO<Doctor> {

    @Override
    public Doctor getById(int doctorId) {
        String sql = "SELECT u.user_id, u.full_name, u.email, u.password, u.phone, u.status, u.created_at, " +
                     "d.doctor_id, d.specialization, d.qualification, d.experience_years, d.consultation_fee, d.bio " +
                     "FROM doctors d JOIN users u ON d.user_id = u.user_id WHERE d.doctor_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, doctorId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToDoctor(rs);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public Doctor getByUserId(int userId) {
        String sql = "SELECT u.user_id, u.full_name, u.email, u.password, u.phone, u.status, u.created_at, " +
                     "d.doctor_id, d.specialization, d.qualification, d.experience_years, d.consultation_fee, d.bio " +
                     "FROM doctors d JOIN users u ON d.user_id = u.user_id WHERE d.user_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToDoctor(rs);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    @Override
    public List<Doctor> getAll() {
        List<Doctor> doctors = new ArrayList<>();
        String sql = "SELECT u.user_id, u.full_name, u.email, u.password, u.phone, u.status, u.created_at, " +
                     "d.doctor_id, d.specialization, d.qualification, d.experience_years, d.consultation_fee, d.bio " +
                     "FROM doctors d JOIN users u ON d.user_id = u.user_id ORDER BY d.doctor_id ASC";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                doctors.add(mapResultSetToDoctor(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return doctors;
    }

    public List<Doctor> getActiveDoctors() {
        List<Doctor> doctors = new ArrayList<>();
        String sql = "SELECT u.user_id, u.full_name, u.email, u.password, u.phone, u.status, u.created_at, " +
                     "d.doctor_id, d.specialization, d.qualification, d.experience_years, d.consultation_fee, d.bio " +
                     "FROM doctors d JOIN users u ON d.user_id = u.user_id WHERE u.status = 'ACTIVE' ORDER BY d.doctor_id ASC";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                doctors.add(mapResultSetToDoctor(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return doctors;
    }

    @Override
    public boolean save(Doctor doctor) {
        String sql = "INSERT INTO doctors (user_id, specialization, qualification, experience_years, consultation_fee, bio) VALUES (?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, doctor.getUserId());
            ps.setString(2, doctor.getSpecialization());
            ps.setString(3, doctor.getQualification());
            ps.setInt(4, doctor.getExperienceYears());
            ps.setBigDecimal(5, doctor.getConsultationFee());
            ps.setString(6, doctor.getBio());

            int rows = ps.executeUpdate();
            if (rows > 0) {
                try (ResultSet generatedKeys = ps.getGeneratedKeys()) {
                    if (generatedKeys.next()) {
                        doctor.setDoctorId(generatedKeys.getInt(1));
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
    public boolean update(Doctor doctor) {
        String sqlDoctor = "UPDATE doctors SET specialization = ?, qualification = ?, experience_years = ?, consultation_fee = ?, bio = ? WHERE doctor_id = ?";
        String sqlUser = "UPDATE users SET full_name = ?, phone = ? WHERE user_id = ?";

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try (PreparedStatement psDoc = conn.prepareStatement(sqlDoctor);
                 PreparedStatement psUser = conn.prepareStatement(sqlUser)) {

                psDoc.setString(1, doctor.getSpecialization());
                psDoc.setString(2, doctor.getQualification());
                psDoc.setInt(3, doctor.getExperienceYears());
                psDoc.setBigDecimal(4, doctor.getConsultationFee());
                psDoc.setString(5, doctor.getBio());
                psDoc.setInt(6, doctor.getDoctorId());
                psDoc.executeUpdate();

                psUser.setString(1, doctor.getFullName());
                psUser.setString(2, doctor.getPhone());
                psUser.setInt(3, doctor.getUserId());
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
    public boolean delete(int doctorId) {
        String sql = "DELETE FROM doctors WHERE doctor_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, doctorId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public List<String> getAllSpecializations() {
        List<String> list = new ArrayList<>();
        String sql = "SELECT DISTINCT specialization FROM doctors ORDER BY specialization ASC";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                list.add(rs.getString("specialization"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    private Doctor mapResultSetToDoctor(ResultSet rs) throws SQLException {
        Doctor doctor = new Doctor();
        doctor.setUserId(rs.getInt("user_id"));
        doctor.setFullName(rs.getString("full_name"));
        doctor.setEmail(rs.getString("email"));
        doctor.setPassword(rs.getString("password"));
        doctor.setPhone(rs.getString("phone"));
        doctor.setStatus(rs.getString("status"));
        doctor.setCreatedAt(rs.getTimestamp("created_at"));

        doctor.setDoctorId(rs.getInt("doctor_id"));
        doctor.setSpecialization(rs.getString("specialization"));
        doctor.setQualification(rs.getString("qualification"));
        doctor.setExperienceYears(rs.getInt("experience_years"));
        doctor.setConsultationFee(rs.getBigDecimal("consultation_fee"));
        doctor.setBio(rs.getString("bio"));
        return doctor;
    }
}
