package com.health.dao;

import com.health.model.Appointment;
import com.health.model.Prescription;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Timestamp;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

/**
 * Data Access Object for booking, querying, and updating consultation appointments.
 */
public class AppointmentDAO {

    /**
     * Creates a new appointment with initial status `PENDING` and returns its generated ID.
     */
    public int bookAppointment(Appointment appointment) throws SQLException {

        String sql = "INSERT INTO appointments (patient_id, doctor_id, appointment_date, status, problem_description) VALUES (?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, appointment.getPatientId());
            ps.setInt(2, appointment.getDoctorId());
            ps.setTimestamp(3, Timestamp.valueOf(appointment.getAppointmentDate()));
            ps.setString(4, Appointment.STATUS_PENDING);
            ps.setString(5, appointment.getProblemDescription());
            ps.executeUpdate();

            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) {
                    int id = keys.getInt(1);
                    appointment.setAppointmentId(id);
                    return id;
                }
            }
        }
        throw new SQLException("Failed to retrieve generated appointment ID.");
    }

    /**
     * Checks if a doctor already has an active (non-cancelled) appointment at the exact requested slot.
     */
    public boolean hasSlotConflict(int doctorId, LocalDateTime dateTime) throws SQLException {
        String sql = "SELECT 1 FROM appointments " +
                "WHERE doctor_id = ? AND appointment_date = ? AND status <> 'CANCELLED' LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, doctorId);
            ps.setTimestamp(2, Timestamp.valueOf(dateTime));
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    /**
     * Returns all appointments booked by a specific patient, optionally filtered by status.
     */
    public List<Appointment> findByPatientId(int patientId, String statusFilter) throws SQLException {
        StringBuilder sql = new StringBuilder(
                "SELECT a.appointment_id, a.patient_id, a.doctor_id, a.appointment_date, a.status, a.problem_description, " +
                        "       pu.name AS patient_name, pu.email AS patient_email, " +
                        "       du.name AS doctor_name, d.specialization, d.fees, " +
                        "       pr.prescription_id, pr.medicines, pr.notes " +
                        "FROM appointments a " +
                        "INNER JOIN users pu ON a.patient_id = pu.user_id " +
                        "INNER JOIN doctors d ON a.doctor_id = d.doctor_id " +
                        "INNER JOIN users du ON d.user_id = du.user_id " +
                        "LEFT JOIN prescriptions pr ON a.appointment_id = pr.appointment_id " +
                        "WHERE a.patient_id = ? "
        );

        boolean hasStatus = statusFilter != null && !statusFilter.trim().isEmpty()
                && !"ALL".equalsIgnoreCase(statusFilter.trim());
        if (hasStatus) {
            sql.append("AND a.status = ? ");
        }
        sql.append("ORDER BY a.appointment_date DESC");

        List<Appointment> appointments = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            ps.setInt(1, patientId);
            if (hasStatus) {
                ps.setString(2, statusFilter.trim().toUpperCase());
            }

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    appointments.add(mapJoinedRow(rs));
                }
            }
        }
        return appointments;
    }

    /**
     * Returns all appointments assigned to a specific doctor, optionally filtered by status.
     */
    public List<Appointment> findByDoctorId(int doctorId, String statusFilter) throws SQLException {
        StringBuilder sql = new StringBuilder(
                "SELECT a.appointment_id, a.patient_id, a.doctor_id, a.appointment_date, a.status, a.problem_description, " +
                        "       pu.name AS patient_name, pu.email AS patient_email, " +
                        "       du.name AS doctor_name, d.specialization, d.fees, " +
                        "       pr.prescription_id, pr.medicines, pr.notes " +
                        "FROM appointments a " +
                        "INNER JOIN users pu ON a.patient_id = pu.user_id " +
                        "INNER JOIN doctors d ON a.doctor_id = d.doctor_id " +
                        "INNER JOIN users du ON d.user_id = du.user_id " +
                        "LEFT JOIN prescriptions pr ON a.appointment_id = pr.appointment_id " +
                        "WHERE a.doctor_id = ? "
        );

        boolean hasStatus = statusFilter != null && !statusFilter.trim().isEmpty()
                && !"ALL".equalsIgnoreCase(statusFilter.trim());
        if (hasStatus) {
            sql.append("AND a.status = ? ");
        }
        sql.append("ORDER BY a.appointment_date DESC");

        List<Appointment> appointments = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            ps.setInt(1, doctorId);
            if (hasStatus) {
                ps.setString(2, statusFilter.trim().toUpperCase());
            }

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    appointments.add(mapJoinedRow(rs));
                }
            }
        }
        return appointments;
    }

    /**
     * Finds a single appointment with joined metadata by ID.
     */
    public Appointment findById(int appointmentId) throws SQLException {
        String sql = "SELECT a.appointment_id, a.patient_id, a.doctor_id, a.appointment_date, a.status, a.problem_description, " +
                "       pu.name AS patient_name, pu.email AS patient_email, " +
                "       du.name AS doctor_name, d.specialization, d.fees, " +
                "       pr.prescription_id, pr.medicines, pr.notes " +
                "FROM appointments a " +
                "INNER JOIN users pu ON a.patient_id = pu.user_id " +
                "INNER JOIN doctors d ON a.doctor_id = d.doctor_id " +
                "INNER JOIN users du ON d.user_id = du.user_id " +
                "LEFT JOIN prescriptions pr ON a.appointment_id = pr.appointment_id " +
                "WHERE a.appointment_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, appointmentId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapJoinedRow(rs);
                }
            }
        }
        return null;
    }

    /**
     * Updates the status of an appointment owned by the specified doctor.
     */
    public boolean updateStatusByDoctor(int appointmentId, int doctorId, String newStatus) throws SQLException {
        String sql = "UPDATE appointments SET status = ? WHERE appointment_id = ? AND doctor_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, newStatus.toUpperCase());
            ps.setInt(2, appointmentId);
            ps.setInt(3, doctorId);
            return ps.executeUpdate() > 0;
        }
    }

    /**
     * Allows a patient to cancel their own pending or approved appointment.
     */
    public boolean cancelByPatient(int appointmentId, int patientId) throws SQLException {
        String sql = "UPDATE appointments SET status = 'CANCELLED' " +
                "WHERE appointment_id = ? AND patient_id = ? AND status IN ('PENDING', 'APPROVED')";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, appointmentId);
            ps.setInt(2, patientId);
            return ps.executeUpdate() > 0;
        }
    }

    private Appointment mapJoinedRow(ResultSet rs) throws SQLException {
        Appointment appt = new Appointment();
        appt.setAppointmentId(rs.getInt("appointment_id"));
        appt.setPatientId(rs.getInt("patient_id"));
        appt.setDoctorId(rs.getInt("doctor_id"));
        appt.setProblemDescription(rs.getString("problem_description"));

        Timestamp ts = rs.getTimestamp("appointment_date");
        if (ts != null) {
            appt.setAppointmentDate(ts.toLocalDateTime());
        }

        appt.setStatus(rs.getString("status"));
        appt.setPatientName(rs.getString("patient_name"));
        appt.setPatientEmail(rs.getString("patient_email"));
        appt.setDoctorName(rs.getString("doctor_name"));
        appt.setSpecialization(rs.getString("specialization"));
        appt.setFees(rs.getBigDecimal("fees"));

        int prescriptionId = rs.getInt("prescription_id");
        if (!rs.wasNull()) {
            Prescription p = new Prescription(
                    prescriptionId,
                    appt.getAppointmentId(),
                    rs.getString("medicines"),
                    rs.getString("notes")
            );
            appt.setPrescription(p);
        }
        return appt;
    }
}