package com.health.dao;

import com.health.model.Doctor;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * Data Access Object for querying and filtering doctors.
 */
public class DoctorDAO {

    /**
     * Returns all registered doctors ordered by name.
     */
    public List<Doctor> findAllDoctors() throws SQLException {
        return searchDoctors(null, null);
    }

    /**
     * Searches doctors with optional specialization filter and keyword query
     * (matching doctor name or specialization).
     */
    public List<Doctor> searchDoctors(String specialization, String keyword) throws SQLException {
        StringBuilder sql = new StringBuilder(
                "SELECT d.doctor_id, d.user_id, d.specialization, d.fees, u.name, u.email " +
                "FROM doctors d " +
                "INNER JOIN users u ON d.user_id = u.user_id " +
                "WHERE 1=1 "
        );

        List<Object> params = new ArrayList<>();

        if (specialization != null && !specialization.trim().isEmpty() && !"ALL".equalsIgnoreCase(specialization.trim())) {
            sql.append("AND LOWER(d.specialization) = LOWER(?) ");
            params.add(specialization.trim());
        }

        if (keyword != null && !keyword.trim().isEmpty()) {
            sql.append("AND (LOWER(u.name) LIKE LOWER(?) OR LOWER(d.specialization) LIKE LOWER(?)) ");
            String pattern = "%" + keyword.trim() + "%";
            params.add(pattern);
            params.add(pattern);
        }

        sql.append("ORDER BY u.name ASC");

        List<Doctor> doctors = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {

            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    doctors.add(mapRow(rs));
                }
            }
        }
        return doctors;
    }

    /**
     * Returns distinct doctor specializations for populating UI filter dropdowns.
     */
    public List<String> findAllSpecializations() throws SQLException {
        String sql = "SELECT DISTINCT specialization FROM doctors ORDER BY specialization ASC";
        List<String> specializations = new ArrayList<>();

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                specializations.add(rs.getString("specialization"));
            }
        }
        return specializations;
    }

    /**
     * Finds a doctor profile using the associated `users.user_id`.
     */
    public Doctor findByUserId(int userId) throws SQLException {
        String sql = "SELECT d.doctor_id, d.user_id, d.specialization, d.fees, u.name, u.email " +
                     "FROM doctors d " +
                     "INNER JOIN users u ON d.user_id = u.user_id " +
                     "WHERE d.user_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapRow(rs);
                }
            }
        }
        return null;
    }

    /**
     * Finds a doctor profile using `doctors.doctor_id`.
     */
    public Doctor findByDoctorId(int doctorId) throws SQLException {
        String sql = "SELECT d.doctor_id, d.user_id, d.specialization, d.fees, u.name, u.email " +
                     "FROM doctors d " +
                     "INNER JOIN users u ON d.user_id = u.user_id " +
                     "WHERE d.doctor_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, doctorId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapRow(rs);
                }
            }
        }
        return null;
    }

    private Doctor mapRow(ResultSet rs) throws SQLException {
        return new Doctor(
                rs.getInt("doctor_id"),
                rs.getInt("user_id"),
                rs.getString("specialization"),
                rs.getBigDecimal("fees"),
                rs.getString("name"),
                rs.getString("email")
        );
    }
}
