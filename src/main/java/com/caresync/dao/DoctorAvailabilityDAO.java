package com.caresync.dao;

import com.caresync.model.DoctorAvailability;
import com.caresync.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * DoctorAvailabilityDAO handles doctor availability slots.
 */
public class DoctorAvailabilityDAO {

    public List<DoctorAvailability> getSlotsByDoctorAndDate(int doctorId, Date date) {
        List<DoctorAvailability> list = new ArrayList<>();
        String sql = "SELECT * FROM doctor_availability WHERE doctor_id = ? AND available_date = ? ORDER BY start_time ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, doctorId);
            ps.setDate(2, date);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapResultSetToAvailability(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<DoctorAvailability> getAllSlotsForDoctor(int doctorId) {
        List<DoctorAvailability> list = new ArrayList<>();
        String sql = "SELECT * FROM doctor_availability WHERE doctor_id = ? ORDER BY available_date DESC, start_time ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, doctorId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapResultSetToAvailability(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public boolean addSlot(DoctorAvailability slot) {
        String sql = "INSERT INTO doctor_availability (doctor_id, available_date, start_time, end_time, is_available) VALUES (?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, slot.getDoctorId());
            ps.setDate(2, slot.getAvailableDate());
            ps.setTime(3, slot.getStartTime());
            ps.setTime(4, slot.getEndTime());
            ps.setBoolean(5, slot.isAvailable());
            int rows = ps.executeUpdate();
            if (rows > 0) {
                try (ResultSet rs = ps.getGeneratedKeys()) {
                    if (rs.next()) {
                        slot.setAvailabilityId(rs.getInt(1));
                    }
                }
                return true;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean removeSlot(int availabilityId, int doctorId) {
        String sql = "DELETE FROM doctor_availability WHERE availability_id = ? AND doctor_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, availabilityId);
            ps.setInt(2, doctorId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean updateSlotStatus(int availabilityId, boolean isAvailable) {
        String sql = "UPDATE doctor_availability SET is_available = ? WHERE availability_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setBoolean(1, isAvailable);
            ps.setInt(2, availabilityId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    private DoctorAvailability mapResultSetToAvailability(ResultSet rs) throws SQLException {
        DoctorAvailability slot = new DoctorAvailability();
        slot.setAvailabilityId(rs.getInt("availability_id"));
        slot.setDoctorId(rs.getInt("doctor_id"));
        slot.setAvailableDate(rs.getDate("available_date"));
        slot.setStartTime(rs.getTime("start_time"));
        slot.setEndTime(rs.getTime("end_time"));
        slot.setAvailable(rs.getBoolean("is_available"));
        return slot;
    }
}
