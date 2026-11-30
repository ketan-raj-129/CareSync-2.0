package com.caresync.util;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

/**
 * Initializes database schema and ensures demo credentials have valid BCrypt hashes.
 */
public class DBInitializer {

    public static void initialize() {
        try (Connection conn = DBConnection.getConnection()) {
            System.out.println("[DBInitializer] Connected to database successfully.");

            // Verify password hashes for demo accounts
            String demoPass = "Demo@123";
            String checkSql = "SELECT user_id, password FROM users WHERE email IN ('admin@caresync.com', 'doctor1@caresync.com', 'patient1@caresync.com')";
            boolean needsUpdate = false;

            try (Statement stmt = conn.createStatement();
                 ResultSet rs = stmt.executeQuery(checkSql)) {
                while (rs.next()) {
                    String hash = rs.getString("password");
                    if (!PasswordUtil.checkPassword(demoPass, hash)) {
                        needsUpdate = true;
                        break;
                    }
                }
            }

            if (needsUpdate) {
                String freshHash = PasswordUtil.hashPassword(demoPass);
                String updateSql = "UPDATE users SET password = ? WHERE email LIKE '%@caresync.com'";
                try (PreparedStatement ps = conn.prepareStatement(updateSql)) {
                    ps.setString(1, freshHash);
                    int updated = ps.executeUpdate();
                    System.out.println("[DBInitializer] Updated " + updated + " demo accounts with valid BCrypt hash for '" + demoPass + "'.");
                }
            } else {
                System.out.println("[DBInitializer] Demo accounts password hashes verified.");
            }
        } catch (SQLException e) {
            System.err.println("[DBInitializer] Database initialization check error: " + e.getMessage());
        }
    }
}
