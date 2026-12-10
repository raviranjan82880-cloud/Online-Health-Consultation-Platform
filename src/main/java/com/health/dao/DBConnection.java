package com.health.dao;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/**
 * Central JDBC connection factory for MySQL.
 * <p>
 * Connection parameters can be overridden via environment variables:
 * {@code HEALTH_DB_URL}, {@code HEALTH_DB_USER}, and {@code HEALTH_DB_PASSWORD}.
 */
public final class DBConnection {

    private static final String DEFAULT_URL =
            "jdbc:mysql://localhost:3306/health_consultation_db?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
    private static final String DEFAULT_USER = "root";
    private static final String DEFAULT_PASSWORD = "Ravi@Ranjan98014";

    private static final String DB_URL = getEnvOrDefault("HEALTH_DB_URL", DEFAULT_URL);
    private static final String DB_USER = getEnvOrDefault("HEALTH_DB_USER", DEFAULT_USER);
    private static final String DB_PASSWORD = getEnvOrDefault("HEALTH_DB_PASSWORD", DEFAULT_PASSWORD);

    static {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new IllegalStateException("MySQL JDBC Driver (com.mysql.cj.jdbc.Driver) not found in classpath.", e);
        }
    }

    private DBConnection() {
    }

    /**
     * Opens and returns a new {@link Connection} to the MySQL database.
     */
    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(DB_URL, DB_USER, DB_PASSWORD);
    }

    private static String getEnvOrDefault(String key, String fallback) {
        String value = System.getenv(key);
        return (value != null && !value.trim().isEmpty()) ? value.trim() : fallback;
    }
}
