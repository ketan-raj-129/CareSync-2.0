package com.caresync.dao;

import com.caresync.model.AuditLog;
import com.caresync.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class AuditLogDAO {

    public boolean log(AuditLog log) {
        String sql = "INSERT INTO audit_logs (user_id, action, entity, entity_id, details, ip_address) " +
                     "VALUES (?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            if (log.getUserId() != null && log.getUserId() > 0) {
                ps.setInt(1, log.getUserId());
            } else {
                ps.setNull(1, Types.INTEGER);
            }
            ps.setString(2, log.getAction());
            ps.setString(3, log.getEntity());
            if (log.getEntityId() != null && log.getEntityId() > 0) {
                ps.setInt(4, log.getEntityId());
            } else {
                ps.setNull(4, Types.INTEGER);
            }
            ps.setString(5, log.getDetails());
            ps.setString(6, log.getIpAddress());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public List<AuditLog> getRecentLogs(int limit) {
        List<AuditLog> list = new ArrayList<>();
        String sql = "SELECT al.*, u.email as user_email FROM audit_logs al " +
                     "LEFT JOIN users u ON al.user_id = u.user_id " +
                     "ORDER BY al.log_id DESC LIMIT ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, limit > 0 ? limit : 50);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    AuditLog al = new AuditLog();
                    al.setLogId(rs.getInt("log_id"));
                    int uid = rs.getInt("user_id");
                    if (!rs.wasNull()) al.setUserId(uid);
                    al.setUserEmail(rs.getString("user_email"));
                    al.setAction(rs.getString("action"));
                    al.setEntity(rs.getString("entity"));
                    int eid = rs.getInt("entity_id");
                    if (!rs.wasNull()) al.setEntityId(eid);
                    al.setDetails(rs.getString("details"));
                    al.setIpAddress(rs.getString("ip_address"));
                    al.setCreatedAt(rs.getTimestamp("created_at"));
                    list.add(al);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }
}
