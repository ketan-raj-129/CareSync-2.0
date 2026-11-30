package com.caresync.util;

import java.io.BufferedReader;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

/**
 * Initializes database schema, runs automated seeding when necessary,
 * and ensures demo credentials have valid BCrypt hashes.
 */
public class DBInitializer {

    private static final String DEMO_PASSWORD = "Demo@123";

    public static void initialize() {
        try (Connection conn = DBConnection.getConnection()) {
            System.out.println("[DBInitializer] Connected to database successfully.");

            // 1. Check if database needs automated initialization and seeding
            boolean needsSeeding = false;
            try (Statement stmt = conn.createStatement()) {
                try (ResultSet rs = stmt.executeQuery("SELECT COUNT(*) FROM doctors")) {
                    if (rs.next() && rs.getInt(1) == 0) {
                        needsSeeding = true;
                    }
                } catch (SQLException e) {
                    // Table 'doctors' does not exist yet
                    needsSeeding = true;
                }

                if (!needsSeeding) {
                    try (ResultSet rs = stmt.executeQuery("SELECT COUNT(*) FROM users WHERE role = 'DOCTOR'")) {
                        if (rs.next() && rs.getInt(1) == 0) {
                            needsSeeding = true;
                        }
                    } catch (SQLException e) {
                        needsSeeding = true;
                    }
                }
            } catch (SQLException e) {
                needsSeeding = true;
            }

            if (needsSeeding) {
                String script = DBConnection.isPostgres() ? "/full_database_setup_postgres.sql" : "/full_database_setup.sql";
                System.out.println("[DBInitializer] Database requires schema initialization or seed data. Running automated setup using " + script + "...");
                runScript(conn, script);
                System.out.println("[DBInitializer] Database initialization and seed completed.");
            } else {
                System.out.println("[DBInitializer] Database already seeded with required records.");
            }

            // 2. Ensure all demo accounts have valid BCrypt hashes for "Demo@123"
            ensureValidDemoPasswords(conn);

        } catch (SQLException e) {
            System.err.println("[DBInitializer] Database initialization error: " + e.getMessage());
        }
    }

    /**
     * Executes SQL script statements from classpath resource safely.
     */
    private static void runScript(Connection conn, String resourcePath) {
        try (InputStream is = DBInitializer.class.getResourceAsStream(resourcePath)) {
            if (is == null) {
                System.err.println("[DBInitializer] Resource not found on classpath: " + resourcePath);
                return;
            }

            try (BufferedReader reader = new BufferedReader(new InputStreamReader(is, StandardCharsets.UTF_8));
                 Statement stmt = conn.createStatement()) {

                if (DBConnection.isPostgres()) {
                    try {
                        stmt.execute("SET session_replication_role = 'replica'");
                    } catch (SQLException ignored) {}
                } else {
                    try {
                        stmt.execute("SET FOREIGN_KEY_CHECKS = 0");
                    } catch (SQLException ignored) {}
                }

                StringBuilder sb = new StringBuilder();
                String line;
                int count = 0;

                while ((line = reader.readLine()) != null) {
                    String trimmed = line.trim();
                    if (trimmed.startsWith("--") || trimmed.startsWith("//")) {
                        continue;
                    }
                    if (trimmed.isEmpty()) {
                        continue;
                    }

                    sb.append(line).append("\n");

                    if (trimmed.endsWith(";")) {
                        String sql = sb.toString().trim();
                        if (sql.endsWith(";")) {
                            sql = sql.substring(0, sql.length() - 1).trim();
                        }

                        String upper = sql.toUpperCase();
                        if (!upper.startsWith("CREATE DATABASE") && !upper.startsWith("USE ")) {
                            try {
                                stmt.execute(sql);
                                count++;
                            } catch (SQLException ex) {
                                System.out.println("[DBInitializer] Note on statement: " + ex.getMessage());
                            }
                        }
                        sb.setLength(0);
                    }
                }

                if (sb.toString().trim().length() > 0) {
                    String sql = sb.toString().trim();
                    if (sql.endsWith(";")) {
                        sql = sql.substring(0, sql.length() - 1).trim();
                    }
                    try {
                        stmt.execute(sql);
                        count++;
                    } catch (SQLException ignored) {}
                }

                if (DBConnection.isPostgres()) {
                    try {
                        stmt.execute("SET session_replication_role = 'origin'");
                    } catch (SQLException ignored) {}
                } else {
                    try {
                        stmt.execute("SET FOREIGN_KEY_CHECKS = 1");
                    } catch (SQLException ignored) {}
                }

                System.out.println("[DBInitializer] Executed " + count + " SQL statements successfully.");
            }
        } catch (Exception e) {
            System.err.println("[DBInitializer] Script execution error: " + e.getMessage());
        }
    }

    /**
     * Verifies and synchronizes demo account password hashes to ensure "Demo@123" works.
     */
    private static void ensureValidDemoPasswords(Connection conn) {
        try {
            boolean needsUpdate = false;
            String checkSql = "SELECT password FROM users WHERE email LIKE '%@caresync.com'";

            try (Statement stmt = conn.createStatement();
                 ResultSet rs = stmt.executeQuery(checkSql)) {
                int inspected = 0;
                while (rs.next()) {
                    inspected++;
                    String hash = rs.getString("password");
                    if (hash == null || !PasswordUtil.checkPassword(DEMO_PASSWORD, hash)) {
                        needsUpdate = true;
                        break;
                    }
                }
                if (inspected == 0) {
                    needsUpdate = true;
                }
            }

            if (needsUpdate) {
                String freshHash = PasswordUtil.hashPassword(DEMO_PASSWORD);
                String updateSql = "UPDATE users SET password = ? WHERE email LIKE '%@caresync.com'";
                try (PreparedStatement ps = conn.prepareStatement(updateSql)) {
                    ps.setString(1, freshHash);
                    int updated = ps.executeUpdate();
                    System.out.println("[DBInitializer] Synchronized " + updated + " demo accounts with valid BCrypt hash for '" + DEMO_PASSWORD + "'.");
                }
            } else {
                System.out.println("[DBInitializer] Demo accounts password hashes verified.");
            }
        } catch (SQLException e) {
            System.err.println("[DBInitializer] Demo password verification error: " + e.getMessage());
        }
    }
}
