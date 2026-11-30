package com.caresync.service;

import com.caresync.dao.PatientDAO;
import com.caresync.dao.UserDAO;
import com.caresync.exception.AuthenticationException;
import com.caresync.exception.ValidationException;
import com.caresync.model.Patient;
import com.caresync.model.User;
import com.caresync.util.DBConnection;
import com.caresync.util.PasswordUtil;

import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

/**
 * AuthService handles user authentication, registration, and security.
 */
public class AuthService {

    private final UserDAO userDAO = new UserDAO();
    private final PatientDAO patientDAO = new PatientDAO();

    public User login(String email, String password) throws AuthenticationException {
        if (email == null || email.trim().isEmpty() || password == null || password.trim().isEmpty()) {
            throw new AuthenticationException("Email and password are required.");
        }

        User user;
        try {
            user = userDAO.findByEmail(email.trim().toLowerCase());
        } catch (com.caresync.exception.DatabaseException e) {
            throw new AuthenticationException("Database connection error: " + (e.getCause() != null ? e.getCause().getMessage() : e.getMessage()));
        }

        if (user == null) {
            throw new AuthenticationException("Invalid email or password.");
        }

        if (!"ACTIVE".equalsIgnoreCase(user.getStatus())) {
            throw new AuthenticationException("Your account is inactive. Please contact system administrator.");
        }

        if (!PasswordUtil.checkPassword(password, user.getPassword())) {
            throw new AuthenticationException("Invalid email or password.");
        }

        return user;
    }

    public Patient registerPatient(String fullName, String email, String password, String phone,
                                   Date dob, String gender, String address, String bloodGroup) throws ValidationException {
        // Backend Validation
        if (fullName == null || fullName.trim().isEmpty()) {
            throw new ValidationException("Full name is required.");
        }
        if (email == null || email.trim().isEmpty() || !email.contains("@")) {
            throw new ValidationException("A valid email address is required.");
        }
        if (password == null || password.length() < 6) {
            throw new ValidationException("Password must be at least 6 characters long.");
        }

        String cleanEmail = email.trim().toLowerCase();
        if (userDAO.findByEmail(cleanEmail) != null) {
            throw new ValidationException("An account with this email address already exists.");
        }

        String hashedPassword = PasswordUtil.hashPassword(password);

        // Transactional insertion for user and patient tables
        String sqlUser = "INSERT INTO users (full_name, email, password, phone, role, status) VALUES (?, ?, ?, ?, 'PATIENT', 'ACTIVE')";
        String sqlPatient = "INSERT INTO patients (user_id, date_of_birth, gender, address, blood_group) VALUES (?, ?, ?, ?, ?)";

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try (PreparedStatement psUser = conn.prepareStatement(sqlUser, Statement.RETURN_GENERATED_KEYS)) {
                psUser.setString(1, fullName.trim());
                psUser.setString(2, cleanEmail);
                psUser.setString(3, hashedPassword);
                psUser.setString(4, phone != null ? phone.trim() : null);

                int affected = psUser.executeUpdate();
                if (affected == 0) {
                    throw new SQLException("Creating user failed, no rows affected.");
                }

                int userId;
                try (ResultSet keys = psUser.getGeneratedKeys()) {
                    if (keys.next()) {
                        userId = keys.getInt(1);
                    } else {
                        throw new SQLException("Creating user failed, no ID obtained.");
                    }
                }

                try (PreparedStatement psPatient = conn.prepareStatement(sqlPatient, Statement.RETURN_GENERATED_KEYS)) {
                    psPatient.setInt(1, userId);
                    psPatient.setDate(2, dob);
                    psPatient.setString(3, gender);
                    psPatient.setString(4, address != null ? address.trim() : null);
                    psPatient.setString(5, bloodGroup);

                    psPatient.executeUpdate();
                    int patientId;
                    try (ResultSet pKeys = psPatient.getGeneratedKeys()) {
                        if (pKeys.next()) {
                            patientId = pKeys.getInt(1);
                        } else {
                            throw new SQLException("Creating patient profile failed, no ID obtained.");
                        }
                    }

                    conn.commit();

                    Patient patient = new Patient();
                    patient.setUserId(userId);
                    patient.setPatientId(patientId);
                    patient.setFullName(fullName.trim());
                    patient.setEmail(cleanEmail);
                    patient.setPhone(phone);
                    patient.setRole("PATIENT");
                    patient.setStatus("ACTIVE");
                    patient.setDateOfBirth(dob);
                    patient.setGender(gender);
                    patient.setAddress(address);
                    patient.setBloodGroup(bloodGroup);
                    return patient;
                }
            } catch (SQLException ex) {
                conn.rollback();
                throw new ValidationException("Failed to register patient: " + ex.getMessage());
            }
        } catch (SQLException e) {
            throw new ValidationException("Database connection error: " + e.getMessage());
        }
    }
}
