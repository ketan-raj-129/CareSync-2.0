package com.caresync.dao;

import com.caresync.model.Feedback;
import com.caresync.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * Data Access Object for handling user feedback and reviews.
 */
public class FeedbackDAO {

    public boolean save(Feedback feedback) {
        String sql = "INSERT INTO feedback (name, email, category, rating, message, is_reviewed, is_public, ip_address) " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, feedback.getName() != null && !feedback.getName().trim().isEmpty() ? feedback.getName().trim() : "Anonymous Patient");
            ps.setString(2, feedback.getEmail() != null && !feedback.getEmail().trim().isEmpty() ? feedback.getEmail().trim() : null);
            ps.setString(3, feedback.getCategory());
            ps.setInt(4, feedback.getRating());
            ps.setString(5, feedback.getMessage().trim());
            ps.setBoolean(6, feedback.isReviewed());
            ps.setBoolean(7, feedback.isPublic());
            ps.setString(8, feedback.getIpAddress());

            int affected = ps.executeUpdate();
            if (affected > 0) {
                try (ResultSet rs = ps.getGeneratedKeys()) {
                    if (rs.next()) {
                        feedback.setFeedbackId(rs.getInt(1));
                    }
                }
                return true;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public List<Feedback> getAll() {
        List<Feedback> list = new ArrayList<>();
        String sql = "SELECT * FROM feedback ORDER BY created_at DESC";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                list.add(mapResultSet(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Feedback> getApprovedPublic(int limit) {
        List<Feedback> list = new ArrayList<>();
        String sql = "SELECT * FROM feedback WHERE is_public = TRUE ORDER BY created_at DESC LIMIT ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapResultSet(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public boolean toggleReviewed(int feedbackId, boolean isReviewed) {
        String sql = "UPDATE feedback SET is_reviewed = ? WHERE feedback_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setBoolean(1, isReviewed);
            ps.setInt(2, feedbackId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean delete(int feedbackId) {
        String sql = "DELETE FROM feedback WHERE feedback_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, feedbackId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    private Feedback mapResultSet(ResultSet rs) throws SQLException {
        Feedback f = new Feedback();
        f.setFeedbackId(rs.getInt("feedback_id"));
        f.setName(rs.getString("name"));
        f.setEmail(rs.getString("email"));
        f.setCategory(rs.getString("category"));
        f.setRating(rs.getInt("rating"));
        f.setMessage(rs.getString("message"));
        f.setReviewed(rs.getBoolean("is_reviewed"));
        f.setPublic(rs.getBoolean("is_public"));
        f.setIpAddress(rs.getString("ip_address"));
        f.setCreatedAt(rs.getTimestamp("created_at"));
        return f;
    }
}
