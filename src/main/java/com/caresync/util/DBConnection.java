package com.caresync.util;

import com.caresync.exception.DatabaseException;

import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Properties;

/**
 * Singleton database connection manager supporting both MySQL and PostgreSQL (Neon, Supabase, Aiven).
 */
public class DBConnection {

    private static String url = "jdbc:mysql://localhost:3306/caresync_db?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC&characterEncoding=UTF-8";
    private static String username = "root";
    private static String password = "root";
    private static boolean isPostgres = false;

    static {
        try {
            Properties props = new Properties();
            try (InputStream input = DBConnection.class.getClassLoader().getResourceAsStream("db.properties")) {
                if (input != null) {
                    props.load(input);
                    url = props.getProperty("db.url", url);
                    username = props.getProperty("db.username", username);
                    password = props.getProperty("db.password", password);
                }
            }

            // Cloud deployment environment variable overrides
            String envUrl = System.getenv("DB_URL");
            String envUser = System.getenv("DB_USERNAME");
            String envPass = System.getenv("DB_PASSWORD");

            if (envPass != null) {
                envPass = envPass.trim();
                if ((envPass.startsWith("\"") && envPass.endsWith("\"")) || (envPass.startsWith("'") && envPass.endsWith("'"))) {
                    envPass = envPass.substring(1, envPass.length() - 1);
                }
                password = envPass;
            }

            if (envUser != null && !envUser.isBlank()) {
                envUser = envUser.trim();
                if ((envUser.startsWith("\"") && envUser.endsWith("\"")) || (envUser.startsWith("'") && envUser.endsWith("'"))) {
                    envUser = envUser.substring(1, envUser.length() - 1);
                }
                username = envUser;
            }

            if (envUrl != null && !envUrl.isBlank()) {
                envUrl = envUrl.trim();
                if ((envUrl.startsWith("\"") && envUrl.endsWith("\"")) || (envUrl.startsWith("'") && envUrl.endsWith("'"))) {
                    envUrl = envUrl.substring(1, envUrl.length() - 1);
                }

                // Support postgres:// or postgresql:// formats (from Neon / Supabase / Heroku)
                if (envUrl.startsWith("postgres://")) {
                    envUrl = "jdbc:postgresql://" + envUrl.substring("postgres://".length());
                } else if (envUrl.startsWith("postgresql://")) {
                    envUrl = "jdbc:postgresql://" + envUrl.substring("postgresql://".length());
                }

                // If user pasted a full URL with user:pass@host (Neon / Cloud providers)
                if (envUrl.contains("@")) {
                    String prefix = "";
                    if (envUrl.startsWith("jdbc:mysql://")) {
                        prefix = "jdbc:mysql://";
                    } else if (envUrl.startsWith("jdbc:postgresql://")) {
                        prefix = "jdbc:postgresql://";
                    }

                    if (!prefix.isEmpty()) {
                        try {
                            String withoutScheme = envUrl.substring(prefix.length());
                            int atIdx = withoutScheme.indexOf("@");
                            if (atIdx != -1) {
                                String creds = withoutScheme.substring(0, atIdx);
                                String hostAndQuery = withoutScheme.substring(atIdx + 1);

                                if (creds.contains(":")) {
                                    String[] parts = creds.split(":", 2);
                                    if (envUser == null || envUser.isBlank() || "root".equals(envUser)) {
                                        username = parts[0];
                                    }
                                    if (envPass == null || envPass.isBlank() || "root".equals(envPass)) {
                                        password = parts[1];
                                    }
                                } else if (envUser == null || envUser.isBlank() || "root".equals(envUser)) {
                                    username = creds;
                                }
                                envUrl = prefix + hostAndQuery;
                            }
                        } catch (Exception ignored) {}
                    }
                }
                url = envUrl;
            }

            // Register driver and detect database type
            if (url.startsWith("jdbc:postgresql:")) {
                isPostgres = true;
                Class.forName("org.postgresql.Driver");
            } else {
                isPostgres = false;
                Class.forName("com.mysql.cj.jdbc.Driver");
            }
        } catch (Exception e) {
            throw new DatabaseException("Failed to load database driver or properties", e);
        }
    }

    private DBConnection() {
    }

    public static boolean isPostgres() {
        return isPostgres;
    }

    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(url, username, password);
    }
}
