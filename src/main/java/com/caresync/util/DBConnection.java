package com.caresync.util;

import com.caresync.exception.DatabaseException;

import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Properties;

/**
 * Singleton database connection manager using JDBC.
 */
public class DBConnection {

    private static String url = "jdbc:mysql://localhost:3306/caresync_db?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC&characterEncoding=UTF-8";
    private static String username = "root";
    private static String password = "root";

    static {
        try {
            Properties props = new Properties();
            try (InputStream input = DBConnection.class.getClassLoader().getResourceAsStream("db.properties")) {
                if (input != null) {
                    props.load(input);
                    String driver = props.getProperty("db.driver", "com.mysql.cj.jdbc.Driver");
                    Class.forName(driver);
                    url = props.getProperty("db.url", url);
                    username = props.getProperty("db.username", username);
                    password = props.getProperty("db.password", password);
                } else {
                    Class.forName("com.mysql.cj.jdbc.Driver");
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

                // If user pasted a full URL with user:pass@host (common from TiDB / cloud providers)
                if (envUrl.startsWith("jdbc:mysql://") && envUrl.contains("@")) {
                    try {
                        String withoutScheme = envUrl.substring("jdbc:mysql://".length());
                        int atIdx = withoutScheme.indexOf("@");
                        if (atIdx != -1) {
                            String creds = withoutScheme.substring(0, atIdx);
                            String hostAndQuery = withoutScheme.substring(atIdx + 1);

                            if (creds.contains(":")) {
                                String[] parts = creds.split(":", 2);
                                if (username == null || username.isBlank() || username.equals("root")) {
                                    username = parts[0];
                                }
                                if (password == null || password.isBlank() || password.equals("root")) {
                                    password = parts[1];
                                }
                            } else if (username == null || username.isBlank() || username.equals("root")) {
                                username = creds;
                            }
                            envUrl = "jdbc:mysql://" + hostAndQuery;
                        }
                    } catch (Exception ignored) {}
                }
                url = envUrl;
            }
        } catch (Exception e) {
            throw new DatabaseException("Failed to load database driver or properties", e);
        }
    }

    private DBConnection() {
    }

    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(url, username, password);
    }
}
