package com.caresync.service;

import com.caresync.dao.AppointmentDAO;
import com.caresync.dao.DoctorDAO;
import com.caresync.dao.PatientDAO;
import com.caresync.dao.SystemSettingDAO;
import com.caresync.dao.UserDAO;
import com.caresync.exception.ValidationException;
import com.caresync.model.Doctor;
import com.caresync.model.User;
import com.caresync.util.DBConnection;
import com.caresync.util.PasswordUtil;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * AdminService handles dashboard analytics, user administration, and system settings.
 * Demonstrates Collections (HashMap) and Business Logic encapsulation.
 */
public class AdminService {

    private final UserDAO userDAO = new UserDAO();
    private final DoctorDAO doctorDAO = new DoctorDAO();
    private final PatientDAO patientDAO = new PatientDAO();
    private final AppointmentDAO appointmentDAO = new AppointmentDAO();
    private final SystemSettingDAO settingDAO = new SystemSettingDAO();

    public Map<String, Object> getDashboardStatistics() {
        Map<String, Object> stats = new HashMap<>();

        int totalDoctors = userDAO.countByRole("DOCTOR");
        int totalPatients = userDAO.countByRole("PATIENT");
        Map<String, Integer> apptStats = appointmentDAO.getAppointmentStatistics();

        stats.put("totalDoctors", totalDoctors);
        stats.put("totalPatients", totalPatients);
        stats.put("totalAppointments", apptStats.getOrDefault("TOTAL", 0));
        stats.put("pendingAppointments", apptStats.getOrDefault("PENDING", 0));
        stats.put("confirmedAppointments", apptStats.getOrDefault("CONFIRMED", 0));
        stats.put("completedAppointments", apptStats.getOrDefault("COMPLETED", 0));
        stats.put("cancelledAppointments", apptStats.getOrDefault("CANCELLED", 0));

        return stats;
    }

    public List<User> getAllUsers() {
        return userDAO.getAll();
    }

    public boolean toggleUserStatus(int userId, String currentStatus) {
        String newStatus = "ACTIVE".equalsIgnoreCase(currentStatus) ? "INACTIVE" : "ACTIVE";
        return userDAO.updateStatus(userId, newStatus);
    }

    public boolean deleteUser(int userId) {
        return userDAO.delete(userId);
    }

    public Doctor createDoctor(String fullName, String email, String password, String phone,
                               String specialization, String qualification, int experienceYears,
                               BigDecimal fee, String bio) throws ValidationException {
        if (fullName == null || fullName.trim().isEmpty() || email == null || email.trim().isEmpty()) {
            throw new ValidationException("Doctor name and email are required.");
        }
        if (userDAO.findByEmail(email.trim().toLowerCase()) != null) {
            throw new ValidationException("An account with this email already exists.");
        }

        String hashedPassword = PasswordUtil.hashPassword(password != null && !password.isEmpty() ? password : "Demo@123");

        String sqlUser = "INSERT INTO users (full_name, email, password, phone, role, status) VALUES (?, ?, ?, ?, 'DOCTOR', 'ACTIVE')";
        String sqlDoc = "INSERT INTO doctors (user_id, specialization, qualification, experience_years, consultation_fee, bio) VALUES (?, ?, ?, ?, ?, ?)";

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try (PreparedStatement psUser = conn.prepareStatement(sqlUser, Statement.RETURN_GENERATED_KEYS)) {
                psUser.setString(1, fullName.trim());
                psUser.setString(2, email.trim().toLowerCase());
                psUser.setString(3, hashedPassword);
                psUser.setString(4, phone != null ? phone.trim() : null);
                psUser.executeUpdate();

                int userId;
                try (ResultSet rs = psUser.getGeneratedKeys()) {
                    if (rs.next()) {
                        userId = rs.getInt(1);
                    } else {
                        throw new SQLException("User creation failed.");
                    }
                }

                try (PreparedStatement psDoc = conn.prepareStatement(sqlDoc, Statement.RETURN_GENERATED_KEYS)) {
                    psDoc.setInt(1, userId);
                    psDoc.setString(2, specialization != null ? specialization.trim() : "General Medicine");
                    psDoc.setString(3, qualification != null ? qualification.trim() : "MBBS, MD");
                    psDoc.setInt(4, experienceYears);
                    psDoc.setBigDecimal(5, fee != null ? fee : BigDecimal.valueOf(100.00));
                    psDoc.setString(6, bio != null ? bio.trim() : "");
                    psDoc.executeUpdate();
                }

                conn.commit();
                return doctorDAO.getByUserId(userId);
            } catch (SQLException e) {
                conn.rollback();
                throw new ValidationException("Failed to register doctor: " + e.getMessage());
            }
        } catch (SQLException e) {
            throw new ValidationException("Database connection error: " + e.getMessage());
        }
    }

    public Map<String, String> getSystemSettings() {
        return settingDAO.getAllSettings();
    }

    public void updateSystemSettings(Map<String, String> newSettings) {
        for (Map.Entry<String, String> entry : newSettings.entrySet()) {
            settingDAO.updateSetting(entry.getKey(), entry.getValue());
        }
    }
}
