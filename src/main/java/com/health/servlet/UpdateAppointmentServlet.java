package com.health.servlet;

import com.health.dao.AppointmentDAO;
import com.health.dao.DoctorDAO;
import com.health.model.Appointment;
import com.health.model.Doctor;
import com.health.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.sql.SQLException;
import java.util.Set;

/**
 * Handles appointment status updates:
 * - Doctors can mark appointments APPROVED, COMPLETED, or CANCELLED.
 * - Patients can cancel their own PENDING or APPROVED appointments.
 */
@WebServlet("/update-appointment")
public class UpdateAppointmentServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private static final Set<String> DOCTOR_ALLOWED_STATUSES = Set.of(
            Appointment.STATUS_APPROVED,
            Appointment.STATUS_COMPLETED,
            Appointment.STATUS_CANCELLED
    );

    private final AppointmentDAO appointmentDAO = new AppointmentDAO();
    private final DoctorDAO doctorDAO = new DoctorDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);
        User user = (session != null && session.getAttribute("user") instanceof User)
                ? (User) session.getAttribute("user")
                : null;

        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp?error=" +
                    encode("Please sign in to manage appointments."));
            return;
        }

        int appointmentId;
        try {
            appointmentId = Integer.parseInt(request.getParameter("appointmentId"));
        } catch (NumberFormatException e) {
            String target = user.isDoctor() ? "/doctor_dashboard.jsp" : "/patient_dashboard.jsp";
            response.sendRedirect(request.getContextPath() + target + "?error=" + encode("Invalid appointment ID."));
            return;
        }

        String requestedStatus = request.getParameter("status") != null
                ? request.getParameter("status").trim().toUpperCase()
                : "";

        try {
            if (user.isDoctor()) {
                handleDoctorUpdate(request, response, user, appointmentId, requestedStatus);
            } else if (user.isPatient()) {
                handlePatientCancel(request, response, user, appointmentId, requestedStatus);
            } else {
                response.sendRedirect(request.getContextPath() + "/login.jsp");
            }
        } catch (SQLException e) {
            String target = user.isDoctor() ? "/doctor_dashboard.jsp" : "/patient_dashboard.jsp";
            response.sendRedirect(request.getContextPath() + target + "?error=" +
                    encode("Database error while updating appointment: " + e.getMessage()));
        }
    }

    private void handleDoctorUpdate(HttpServletRequest request, HttpServletResponse response,
                                    User user, int appointmentId, String requestedStatus)
            throws SQLException, IOException {
        if (!DOCTOR_ALLOWED_STATUSES.contains(requestedStatus)) {
            response.sendRedirect(request.getContextPath() + "/doctor_dashboard.jsp?error=" +
                    encode("Unsupported appointment status."));
            return;
        }

        Doctor doctor = doctorDAO.findByUserId(user.getUserId());
        if (doctor == null) {
            response.sendRedirect(request.getContextPath() + "/doctor_dashboard.jsp?error=" +
                    encode("Doctor profile not found."));
            return;
        }

        boolean updated = appointmentDAO.updateStatusByDoctor(appointmentId, doctor.getDoctorId(), requestedStatus);
        if (updated) {
            response.sendRedirect(request.getContextPath() + "/doctor_dashboard.jsp?success=" +
                    encode("Appointment #" + appointmentId + " updated to " + requestedStatus + "."));
        } else {
            response.sendRedirect(request.getContextPath() + "/doctor_dashboard.jsp?error=" +
                    encode("Unable to update appointment #" + appointmentId + "."));
        }
    }

    private void handlePatientCancel(HttpServletRequest request, HttpServletResponse response,
                                     User user, int appointmentId, String requestedStatus)
            throws SQLException, IOException {
        if (!Appointment.STATUS_CANCELLED.equals(requestedStatus)) {
            response.sendRedirect(request.getContextPath() + "/patient_dashboard.jsp?error=" +
                    encode("Patients can only cancel their appointments."));
            return;
        }

        boolean cancelled = appointmentDAO.cancelByPatient(appointmentId, user.getUserId());
        if (cancelled) {
            response.sendRedirect(request.getContextPath() + "/patient_dashboard.jsp?success=" +
                    encode("Appointment #" + appointmentId + " has been cancelled."));
        } else {
            response.sendRedirect(request.getContextPath() + "/patient_dashboard.jsp?error=" +
                    encode("Appointment could not be cancelled (it may already be completed or cancelled)."));
        }
    }

    private static String encode(String value) {
        return URLEncoder.encode(value, StandardCharsets.UTF_8);
    }
}
