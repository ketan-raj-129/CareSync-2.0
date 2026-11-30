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
            if (envUrl != null && !envUrl.isBlank()) {
                url = envUrl;
            }
            String envUser = System.getenv("DB_USERNAME");
            if (envUser != null && !envUser.isBlank()) {
                username = envUser;
            }
            String envPass = System.getenv("DB_PASSWORD");
            if (envPass != null) {
                password = envPass;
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
