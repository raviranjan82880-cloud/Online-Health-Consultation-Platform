package com.health.dao;

import com.health.model.Prescription;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

/**
 * Data Access Object for creating, updating, and reading consultation prescriptions.
 */
public class PrescriptionDAO {

    /**
     * Inserts or updates a prescription for the given appointment and marks the
     * appointment status as `COMPLETED` atomically within a transaction.
     */
    public boolean saveOrUpdatePrescription(Prescription prescription, int doctorId) throws SQLException {
        String upsertSql =
                "INSERT INTO prescriptions (appointment_id, medicines, notes) VALUES (?, ?, ?) " +
                "ON DUPLICATE KEY UPDATE medicines = VALUES(medicines), notes = VALUES(notes)";
        String completeApptSql =
                "UPDATE appointments SET status = 'COMPLETED' " +
                "WHERE appointment_id = ? AND doctor_id = ? AND status <> 'CANCELLED'";

        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            // Verify ownership and mark appointment as COMPLETED first
            try (PreparedStatement apptPs = conn.prepareStatement(completeApptSql)) {
                apptPs.setInt(1, prescription.getAppointmentId());
                apptPs.setInt(2, doctorId);
                int updatedRows = apptPs.executeUpdate();
                if (updatedRows == 0) {
                    conn.rollback();
                    return false;
                }
            }

            try (PreparedStatement rxPs = conn.prepareStatement(upsertSql)) {
                rxPs.setInt(1, prescription.getAppointmentId());
                rxPs.setString(2, prescription.getMedicines().trim());
                rxPs.setString(3, prescription.getNotes() != null ? prescription.getNotes().trim() : "");
                rxPs.executeUpdate();
            }

            conn.commit();
            return true;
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
     * Retrieves a prescription by appointment ID, or {@code null} if none exists.
     */
    public Prescription findByAppointmentId(int appointmentId) throws SQLException {
        String sql = "SELECT prescription_id, appointment_id, medicines, notes FROM prescriptions WHERE appointment_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, appointmentId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return new Prescription(
                            rs.getInt("prescription_id"),
                            rs.getInt("appointment_id"),
                            rs.getString("medicines"),
                            rs.getString("notes")
                    );
                }
            }
        }
        return null;
    }
}
