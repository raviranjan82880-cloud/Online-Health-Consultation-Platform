package com.health.dao;

import com.health.model.User;

import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

/**
 * Data Access Object for user registration, authentication, and lookup.
 */
public class UserDAO {

    /**
     * Hashes a plain-text password using SHA-256 and returns lowercase hex.
     */
    public static String hashPassword(String plainPassword) {
        if (plainPassword == null) {
            throw new IllegalArgumentException("Password cannot be null.");
        }
        try {
            MessageDigest digest = MessageDigest.getInstance("SHA-256");
            byte[] encoded = digest.digest(plainPassword.getBytes(StandardCharsets.UTF_8));
            StringBuilder hex = new StringBuilder(encoded.length * 2);
            for (byte b : encoded) {
                String h = Integer.toHexString(0xff & b);
                if (h.length() == 1) {
                    hex.append('0');
                }
                hex.append(h);
            }
            return hex.toString();
        } catch (NoSuchAlgorithmException e) {
            throw new IllegalStateException("SHA-256 algorithm unavailable.", e);
        }
    }

    /**
     * Checks whether an email address is already registered.
     */
    public boolean emailExists(String email) throws SQLException {
        String sql = "SELECT 1 FROM users WHERE LOWER(email) = LOWER(?) LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, email.trim());
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    /**
     * Registers a standard patient user and returns the generated user_id.
     */
    public int registerPatient(User user) throws SQLException {
        String sql = "INSERT INTO users (name, email, password, role) VALUES (?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, user.getName().trim());
            ps.setString(2, user.getEmail().trim().toLowerCase());
            ps.setString(3, hashPassword(user.getPassword()));
            ps.setString(4, User.ROLE_PATIENT);
            ps.executeUpdate();

            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) {
                    int id = keys.getInt(1);
                    user.setUserId(id);
                    return id;
                }
            }
        }
        throw new SQLException("Failed to retrieve generated user ID after patient registration.");
    }

    /**
     * Registers a doctor atomically by creating both `users` and `doctors` records
     * inside a single database transaction.
     */
    public int registerDoctor(User user, String specialization, BigDecimal fees) throws SQLException {
        String insertUserSql = "INSERT INTO users (name, email, password, role) VALUES (?, ?, ?, ?)";
        String insertDoctorSql = "INSERT INTO doctors (user_id, specialization, fees) VALUES (?, ?, ?)";

        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            int userId;
            try (PreparedStatement userPs = conn.prepareStatement(insertUserSql, Statement.RETURN_GENERATED_KEYS)) {
                userPs.setString(1, user.getName().trim());
                userPs.setString(2, user.getEmail().trim().toLowerCase());
                userPs.setString(3, hashPassword(user.getPassword()));
                userPs.setString(4, User.ROLE_DOCTOR);
                userPs.executeUpdate();

                try (ResultSet keys = userPs.getGeneratedKeys()) {
                    if (!keys.next()) {
                        throw new SQLException("Failed to retrieve generated user ID for doctor.");
                    }
                    userId = keys.getInt(1);
                    user.setUserId(userId);
                }
            }

            try (PreparedStatement docPs = conn.prepareStatement(insertDoctorSql)) {
                docPs.setInt(1, userId);
                docPs.setString(2, specialization.trim());
                docPs.setBigDecimal(3, fees);
                docPs.executeUpdate();
            }

            conn.commit();
            return userId;
        } catch (SQLException ex) {
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException suppressed) {
                    ex.addSuppressed(suppressed);
                }
            }
            throw ex;
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    conn.close();
                } catch (SQLException ignored) {
                    // Connection cleanup
                }
            }
        }
    }

    /**
     * Authenticates a user by email and plain-text password.
     *
     * @return matching {@link User} without exposing password hash, or {@code null} if invalid.
     */
    public User authenticate(String email, String plainPassword) throws SQLException {
        String sql = "SELECT user_id, name, email, role FROM users WHERE LOWER(email) = LOWER(?) AND password = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, email.trim());
            ps.setString(2, hashPassword(plainPassword));

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    User user = new User();
                    user.setUserId(rs.getInt("user_id"));
                    user.setName(rs.getString("name"));
                    user.setEmail(rs.getString("email"));
                    user.setRole(rs.getString("role"));
                    return user;
                }
            }
        }
        return null;
    }

    /**
     * Finds a user by primary key.
     */
    public User findById(int userId) throws SQLException {
        String sql = "SELECT user_id, name, email, role FROM users WHERE user_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    User user = new User();
                    user.setUserId(rs.getInt("user_id"));
                    user.setName(rs.getString("name"));
                    user.setEmail(rs.getString("email"));
                    user.setRole(rs.getString("role"));
                    return user;
                }
            }
        }
        return null;
    }
}
