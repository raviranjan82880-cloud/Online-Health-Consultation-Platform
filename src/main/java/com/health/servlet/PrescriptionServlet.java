package com.health.servlet;

import com.health.dao.DoctorDAO;
import com.health.dao.PrescriptionDAO;
import com.health.model.Doctor;
import com.health.model.Prescription;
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

/**
 * Handles creating and updating medical prescriptions by authenticated Doctors.
 */
@WebServlet("/prescription")
public class PrescriptionServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private final DoctorDAO doctorDAO = new DoctorDAO();
    private final PrescriptionDAO prescriptionDAO = new PrescriptionDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);
        User user = (session != null && session.getAttribute("user") instanceof User)
                ? (User) session.getAttribute("user")
                : null;

        if (user == null || !user.isDoctor()) {
            response.sendRedirect(request.getContextPath() + "/login.jsp?error=" +
                    encode("Only signed-in doctors can issue prescriptions."));
            return;
        }

        int appointmentId;
        try {
            appointmentId = Integer.parseInt(request.getParameter("appointmentId"));
        } catch (NumberFormatException e) {
            redirectWithError(request, response, "Invalid appointment reference.");
            return;
        }

        String medicines = request.getParameter("medicines") != null
                ? request.getParameter("medicines").trim()
                : "";
        String notes = request.getParameter("notes") != null
                ? request.getParameter("notes").trim()
                : "";

        if (medicines.isEmpty()) {
            redirectWithError(request, response, "Please enter at least one prescribed medicine.");
            return;
        }

        try {
            Doctor doctor = doctorDAO.findByUserId(user.getUserId());
            if (doctor == null) {
                redirectWithError(request, response, "Doctor profile not found.");
                return;
            }

            Prescription prescription = new Prescription(appointmentId, medicines, notes);
            boolean saved = prescriptionDAO.saveOrUpdatePrescription(prescription, doctor.getDoctorId());
            if (saved) {
                response.sendRedirect(request.getContextPath() + "/doctor_dashboard.jsp?success=" +
                        encode("Prescription saved for Appointment #" + appointmentId + " and consultation marked COMPLETED."));
            } else {
                redirectWithError(request, response,
                        "Unable to issue prescription. Ensure the appointment belongs to you and is not cancelled.");
            }
        } catch (SQLException e) {
            redirectWithError(request, response, "Database error while saving prescription: " + e.getMessage());
        }
    }

    private void redirectWithError(HttpServletRequest request, HttpServletResponse response, String message)
            throws IOException {
        response.sendRedirect(request.getContextPath() + "/doctor_dashboard.jsp?error=" + encode(message));
    }

    private static String encode(String value) {
        return URLEncoder.encode(value, StandardCharsets.UTF_8);
    }
}
