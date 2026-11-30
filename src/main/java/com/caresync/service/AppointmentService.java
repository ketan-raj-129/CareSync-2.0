package com.caresync.service;

import com.caresync.dao.AppointmentDAO;
import com.caresync.dao.DoctorDAO;
import com.caresync.dao.PatientDAO;
import com.caresync.exception.AppointmentConflictException;
import com.caresync.exception.ValidationException;
import com.caresync.model.Appointment;
import com.caresync.util.DBConnection;

import java.sql.*;
import java.time.LocalDate;
import java.time.LocalTime;
import java.util.List;

/**
 * AppointmentService handles business logic for booking, confirming, completing, and cancelling appointments.
 * Demonstrates Concurrency Control, Synchronization, and JDBC Transactions.
 */
public class AppointmentService {

    private final AppointmentDAO appointmentDAO = new AppointmentDAO();
    private final DoctorDAO doctorDAO = new DoctorDAO();
    private final PatientDAO patientDAO = new PatientDAO();

    /**
     * Books an appointment using both Java synchronized method lock and database-level transaction locking (FOR UPDATE).
     */
    public synchronized Appointment bookAppointment(int patientId, int doctorId, Date appointmentDate,
                                                    Time startTime, Time endTime, String reason)
            throws ValidationException, AppointmentConflictException {

        if (patientId <= 0 || doctorId <= 0) {
            throw new ValidationException("Invalid patient or doctor selection.");
        }
        if (appointmentDate == null || startTime == null || endTime == null) {
            throw new ValidationException("Appointment date and time slots are required.");
        }

        LocalDate today = LocalDate.now();
        LocalDate apptLocalDate = appointmentDate.toLocalDate();
        if (apptLocalDate.isBefore(today)) {
            throw new ValidationException("Appointment date must be today or in the future.");
        }
        if (apptLocalDate.isEqual(today)) {
            LocalTime now = LocalTime.now();
            if (startTime.toLocalTime().isBefore(now)) {
                throw new ValidationException("Appointment time must be in the future.");
            }
        }

        if (!endTime.toLocalTime().isAfter(startTime.toLocalTime())) {
            throw new ValidationException("End time must be after start time.");
        }

        // Database-level transaction with concurrency protection
        String checkConflictSql = "SELECT appointment_id FROM appointments " +
                                  "WHERE doctor_id = ? AND appointment_date = ? " +
                                  "AND status IN ('PENDING', 'CONFIRMED') " +
                                  "AND (? < end_time AND ? > start_time) " +
                                  "FOR UPDATE";

        String insertSql = "INSERT INTO appointments (patient_id, doctor_id, appointment_date, start_time, end_time, reason, status) " +
                           "VALUES (?, ?, ?, ?, ?, ?, 'PENDING')";

        String updateSlotSql = "UPDATE doctor_availability SET is_available = FALSE " +
                               "WHERE doctor_id = ? AND available_date = ? AND start_time = ?";

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                // 1. Conflict Check with Row-Level Lock
                try (PreparedStatement psCheck = conn.prepareStatement(checkConflictSql)) {
                    psCheck.setInt(1, doctorId);
                    psCheck.setDate(2, appointmentDate);
                    psCheck.setTime(3, startTime);
                    psCheck.setTime(4, endTime);

                    try (ResultSet rs = psCheck.executeQuery()) {
                        if (rs.next()) {
                            throw new AppointmentConflictException("The selected doctor already has a booking during this time slot.");
                        }
                    }
                }

                // 2. Insert Appointment
                int newAppointmentId;
                try (PreparedStatement psInsert = conn.prepareStatement(insertSql, Statement.RETURN_GENERATED_KEYS)) {
                    psInsert.setInt(1, patientId);
                    psInsert.setInt(2, doctorId);
                    psInsert.setDate(3, appointmentDate);
                    psInsert.setTime(4, startTime);
                    psInsert.setTime(5, endTime);
                    psInsert.setString(6, reason != null ? reason.trim() : "General Consultation");

                    psInsert.executeUpdate();
                    try (ResultSet keys = psInsert.getGeneratedKeys()) {
                        if (keys.next()) {
                            newAppointmentId = keys.getInt(1);
                        } else {
                            throw new SQLException("Failed to retrieve generated appointment ID.");
                        }
                    }
                }

                // 3. Update doctor availability slot if matches
                try (PreparedStatement psSlot = conn.prepareStatement(updateSlotSql)) {
                    psSlot.setInt(1, doctorId);
                    psSlot.setDate(2, appointmentDate);
                    psSlot.setTime(3, startTime);
                    psSlot.executeUpdate();
                }

                // Commit Transaction
                conn.commit();

                return appointmentDAO.getById(newAppointmentId);

            } catch (AppointmentConflictException ace) {
                conn.rollback();
                throw ace;
            } catch (SQLException ex) {
                conn.rollback();
                throw new ValidationException("Database transaction failed: " + ex.getMessage());
            }
        } catch (SQLException e) {
            throw new ValidationException("Database connection error: " + e.getMessage());
        }
    }

    public boolean confirmAppointment(int appointmentId, int doctorId) throws ValidationException {
        Appointment appt = appointmentDAO.getById(appointmentId);
        if (appt == null) {
            throw new ValidationException("Appointment not found.");
        }
        if (appt.getDoctorId() != doctorId) {
            throw new ValidationException("You are not authorized to confirm this appointment.");
        }
        if (!"PENDING".equalsIgnoreCase(appt.getStatus())) {
            throw new ValidationException("Only pending appointments can be confirmed.");
        }
        return appointmentDAO.updateStatus(appointmentId, "CONFIRMED");
    }

    public boolean completeAppointment(int appointmentId, int doctorId) throws ValidationException {
        Appointment appt = appointmentDAO.getById(appointmentId);
        if (appt == null) {
            throw new ValidationException("Appointment not found.");
        }
        if (appt.getDoctorId() != doctorId) {
            throw new ValidationException("You are not authorized to complete this appointment.");
        }
        if (!"CONFIRMED".equalsIgnoreCase(appt.getStatus())) {
            throw new ValidationException("Only confirmed appointments can be marked as completed.");
        }
        return appointmentDAO.updateStatus(appointmentId, "COMPLETED");
    }

    public boolean cancelAppointment(int appointmentId, int userId, String role) throws ValidationException {
        Appointment appt = appointmentDAO.getById(appointmentId);
        if (appt == null) {
            throw new ValidationException("Appointment not found.");
        }

        // Authorization validation
        if ("PATIENT".equalsIgnoreCase(role)) {
            if (appt.getPatientUserId() != userId) {
                throw new ValidationException("You are not authorized to cancel this appointment.");
            }
        } else if ("DOCTOR".equalsIgnoreCase(role)) {
            if (appt.getDoctorUserId() != userId) {
                throw new ValidationException("You are not authorized to cancel this appointment.");
            }
        } else if (!"ADMIN".equalsIgnoreCase(role)) {
            throw new ValidationException("Unauthorized role.");
        }

        if ("COMPLETED".equalsIgnoreCase(appt.getStatus())) {
            throw new ValidationException("Completed appointments cannot be cancelled.");
        }

        boolean updated = appointmentDAO.updateStatus(appointmentId, "CANCELLED");
        if (updated) {
            // Restore doctor availability slot if applicable
            String restoreSql = "UPDATE doctor_availability SET is_available = TRUE WHERE doctor_id = ? AND available_date = ? AND start_time = ?";
            try (Connection conn = DBConnection.getConnection();
                 PreparedStatement ps = conn.prepareStatement(restoreSql)) {
                ps.setInt(1, appt.getDoctorId());
                ps.setDate(2, appt.getAppointmentDate());
                ps.setTime(3, appt.getStartTime());
                ps.executeUpdate();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
        return updated;
    }

    public List<Appointment> getAppointmentsForPatient(int patientId) {
        return appointmentDAO.getByPatientId(patientId);
    }

    public List<Appointment> getAppointmentsForDoctor(int doctorId) {
        return appointmentDAO.getByDoctorId(doctorId);
    }

    public List<Appointment> getAllAppointments() {
        return appointmentDAO.getAll();
    }
}
