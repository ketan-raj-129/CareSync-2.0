package com.caresync.dao;

import com.caresync.model.Appointment;
import com.caresync.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * AppointmentDAO handles appointment booking, retrieval, and status changes.
 * Demonstrates Collections (ArrayList, HashMap), Generics, and Concurrency-safe JDBC queries.
 */
public class AppointmentDAO implements GenericDAO<Appointment> {

    @Override
    public Appointment getById(int appointmentId) {
        String sql = "SELECT a.*, " +
                     "uDoc.full_name AS doctor_name, d.specialization AS doctor_specialization, " +
                     "uPat.full_name AS patient_name, uPat.phone AS patient_phone, p.gender AS patient_gender, " +
                     "p.user_id AS patient_user_id, d.user_id AS doctor_user_id " +
                     "FROM appointments a " +
                     "JOIN doctors d ON a.doctor_id = d.doctor_id " +
                     "JOIN users uDoc ON d.user_id = uDoc.user_id " +
                     "JOIN patients p ON a.patient_id = p.patient_id " +
                     "JOIN users uPat ON p.user_id = uPat.user_id " +
                     "WHERE a.appointment_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, appointmentId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToAppointment(rs);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    @Override
    public List<Appointment> getAll() {
        List<Appointment> list = new ArrayList<>();
        String sql = "SELECT a.*, " +
                     "uDoc.full_name AS doctor_name, d.specialization AS doctor_specialization, " +
                     "uPat.full_name AS patient_name, uPat.phone AS patient_phone, p.gender AS patient_gender, " +
                     "p.user_id AS patient_user_id, d.user_id AS doctor_user_id " +
                     "FROM appointments a " +
                     "JOIN doctors d ON a.doctor_id = d.doctor_id " +
                     "JOIN users uDoc ON d.user_id = uDoc.user_id " +
                     "JOIN patients p ON a.patient_id = p.patient_id " +
                     "JOIN users uPat ON p.user_id = uPat.user_id " +
                     "ORDER BY a.appointment_date DESC, a.start_time DESC";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                list.add(mapResultSetToAppointment(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Appointment> getByPatientId(int patientId) {
        List<Appointment> list = new ArrayList<>();
        String sql = "SELECT a.*, " +
                     "uDoc.full_name AS doctor_name, d.specialization AS doctor_specialization, " +
                     "uPat.full_name AS patient_name, uPat.phone AS patient_phone, p.gender AS patient_gender, " +
                     "p.user_id AS patient_user_id, d.user_id AS doctor_user_id " +
                     "FROM appointments a " +
                     "JOIN doctors d ON a.doctor_id = d.doctor_id " +
                     "JOIN users uDoc ON d.user_id = uDoc.user_id " +
                     "JOIN patients p ON a.patient_id = p.patient_id " +
                     "JOIN users uPat ON p.user_id = uPat.user_id " +
                     "WHERE a.patient_id = ? " +
                     "ORDER BY a.appointment_date DESC, a.start_time DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, patientId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapResultSetToAppointment(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Appointment> getByDoctorId(int doctorId) {
        List<Appointment> list = new ArrayList<>();
        String sql = "SELECT a.*, " +
                     "uDoc.full_name AS doctor_name, d.specialization AS doctor_specialization, " +
                     "uPat.full_name AS patient_name, uPat.phone AS patient_phone, p.gender AS patient_gender, " +
                     "p.user_id AS patient_user_id, d.user_id AS doctor_user_id " +
                     "FROM appointments a " +
                     "JOIN doctors d ON a.doctor_id = d.doctor_id " +
                     "JOIN users uDoc ON d.user_id = uDoc.user_id " +
                     "JOIN patients p ON a.patient_id = p.patient_id " +
                     "JOIN users uPat ON p.user_id = uPat.user_id " +
                     "WHERE a.doctor_id = ? " +
                     "ORDER BY a.appointment_date DESC, a.start_time DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, doctorId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapResultSetToAppointment(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    @Override
    public boolean save(Appointment appointment) {
        String sql = "INSERT INTO appointments (patient_id, doctor_id, appointment_date, start_time, end_time, reason, status) VALUES (?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, appointment.getPatientId());
            ps.setInt(2, appointment.getDoctorId());
            ps.setDate(3, appointment.getAppointmentDate());
            ps.setTime(4, appointment.getStartTime());
            ps.setTime(5, appointment.getEndTime());
            ps.setString(6, appointment.getReason());
            ps.setString(7, appointment.getStatus() != null ? appointment.getStatus() : "PENDING");

            int rows = ps.executeUpdate();
            if (rows > 0) {
                try (ResultSet generatedKeys = ps.getGeneratedKeys()) {
                    if (generatedKeys.next()) {
                        appointment.setAppointmentId(generatedKeys.getInt(1));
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
    public boolean update(Appointment appointment) {
        String sql = "UPDATE appointments SET appointment_date = ?, start_time = ?, end_time = ?, reason = ?, status = ? WHERE appointment_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setDate(1, appointment.getAppointmentDate());
            ps.setTime(2, appointment.getStartTime());
            ps.setTime(3, appointment.getEndTime());
            ps.setString(4, appointment.getReason());
            ps.setString(5, appointment.getStatus());
            ps.setInt(6, appointment.getAppointmentId());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean updateStatus(int appointmentId, String status) {
        String sql = "UPDATE appointments SET status = ? WHERE appointment_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setInt(2, appointmentId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    @Override
    public boolean delete(int appointmentId) {
        String sql = "DELETE FROM appointments WHERE appointment_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, appointmentId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Checks if doctor has an active overlapping appointment on the given date and time range.
     */
    public boolean hasConflict(int doctorId, Date date, Time start, Time end, int excludeAppointmentId) {
        String sql = "SELECT COUNT(*) FROM appointments " +
                     "WHERE doctor_id = ? AND appointment_date = ? " +
                     "AND status IN ('PENDING', 'CONFIRMED') " +
                     "AND appointment_id <> ? " +
                     "AND (? < end_time AND ? > start_time)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, doctorId);
            ps.setDate(2, date);
            ps.setInt(3, excludeAppointmentId);
            ps.setTime(4, start);
            ps.setTime(5, end);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1) > 0;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public int count() {
        String sql = "SELECT COUNT(*) FROM appointments";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    /**
     * Demonstrates Collections (HashMap) for dashboard statistics.
     */
    public Map<String, Integer> getAppointmentStatistics() {
        Map<String, Integer> stats = new HashMap<>();
        stats.put("TOTAL", 0);
        stats.put("PENDING", 0);
        stats.put("CONFIRMED", 0);
        stats.put("COMPLETED", 0);
        stats.put("CANCELLED", 0);

        String sql = "SELECT status, COUNT(*) AS cnt FROM appointments GROUP BY status";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            int total = 0;
            while (rs.next()) {
                String status = rs.getString("status");
                int count = rs.getInt("cnt");
                stats.put(status.toUpperCase(), count);
                total += count;
            }
            stats.put("TOTAL", total);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return stats;
    }

    public List<Appointment> getUpcomingWithinHours(int hours) {
        List<Appointment> list = new ArrayList<>();
        String timeCondition = DBConnection.isPostgres() ?
                "(a.appointment_date + a.start_time) BETWEEN NOW() AND (NOW() + (? * INTERVAL '1 hour')) " :
                "TIMESTAMP(a.appointment_date, a.start_time) BETWEEN NOW() AND DATE_ADD(NOW(), INTERVAL ? HOUR) ";

        String sql = "SELECT a.*, " +
                     "uDoc.full_name AS doctor_name, d.specialization AS doctor_specialization, " +
                     "uPat.full_name AS patient_name, uPat.phone AS patient_phone, p.gender AS patient_gender, " +
                     "p.user_id AS patient_user_id, d.user_id AS doctor_user_id " +
                     "FROM appointments a " +
                     "JOIN doctors d ON a.doctor_id = d.doctor_id " +
                     "JOIN users uDoc ON d.user_id = uDoc.user_id " +
                     "JOIN patients p ON a.patient_id = p.patient_id " +
                     "JOIN users uPat ON p.user_id = uPat.user_id " +
                     "WHERE a.status = 'CONFIRMED' " +
                     "AND " + timeCondition +
                     "ORDER BY a.appointment_date ASC, a.start_time ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, hours);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapResultSetToAppointment(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    private Appointment mapResultSetToAppointment(ResultSet rs) throws SQLException {
        Appointment a = new Appointment();
        a.setAppointmentId(rs.getInt("appointment_id"));
        a.setPatientId(rs.getInt("patient_id"));
        a.setDoctorId(rs.getInt("doctor_id"));
        a.setAppointmentDate(rs.getDate("appointment_date"));
        a.setStartTime(rs.getTime("start_time"));
        a.setEndTime(rs.getTime("end_time"));
        a.setReason(rs.getString("reason"));
        a.setStatus(rs.getString("status"));
        a.setCreatedAt(rs.getTimestamp("created_at"));

        a.setDoctorName(rs.getString("doctor_name"));
        a.setDoctorSpecialization(rs.getString("doctor_specialization"));
        a.setPatientName(rs.getString("patient_name"));
        a.setPatientPhone(rs.getString("patient_phone"));
        a.setPatientGender(rs.getString("patient_gender"));
        a.setPatientUserId(rs.getInt("patient_user_id"));
        a.setDoctorUserId(rs.getInt("doctor_user_id"));
        return a;
    }
}
