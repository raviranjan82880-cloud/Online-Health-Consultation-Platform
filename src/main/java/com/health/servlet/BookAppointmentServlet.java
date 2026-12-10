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
import java.time.LocalDateTime;
import java.time.format.DateTimeParseException;

/**
 * Handles appointment booking requests initiated by authenticated Patients.
 */
@WebServlet("/book-appointment")
public class BookAppointmentServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private final DoctorDAO doctorDAO = new DoctorDAO();
    private final AppointmentDAO appointmentDAO = new AppointmentDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);
        User user = (session != null && session.getAttribute("user") instanceof User)
                ? (User) session.getAttribute("user")
                : null;

        if (user == null || !user.isPatient()) {
            response.sendRedirect(request.getContextPath() + "/login.jsp?error=" +
                    encode("Please sign in as a patient to book an appointment."));
            return;
        }

        String doctorIdStr = request.getParameter("doctorId");
        String appointmentDateStr = request.getParameter("appointmentDate");
        String problemDescription = request.getParameter("problemDescription");

        if (problemDescription != null) {
            problemDescription = problemDescription.trim();
        }
        if (problemDescription == null || problemDescription.isEmpty()) {
            redirectWithError(request, response, "Please describe your health problem.");
            return;
        }

        int doctorId;
        try {
            doctorId = Integer.parseInt(doctorIdStr);
        } catch (NumberFormatException e) {
            redirectWithError(request, response, "Invalid doctor selection.");
            return;
        }

        LocalDateTime appointmentDate;
        try {
            appointmentDate = LocalDateTime.parse(appointmentDateStr);
        } catch (DateTimeParseException | NullPointerException e) {
            redirectWithError(request, response, "Please choose a valid appointment date and time.");
            return;
        }

        if (appointmentDate.isBefore(LocalDateTime.now().minusMinutes(1))) {
            redirectWithError(request, response, "Appointment time cannot be in the past.");
            return;
        }

        try {
            Doctor doctor = doctorDAO.findByDoctorId(doctorId);
            if (doctor == null) {
                redirectWithError(request, response, "Selected doctor was not found.");
                return;
            }

            if (appointmentDAO.hasSlotConflict(doctorId, appointmentDate)) {
                redirectWithError(request, response,
                        "That time slot is already booked for " + doctor.getName() + ". Please pick another time.");
                return;
            }

            Appointment appointment = new Appointment(
                    user.getUserId(),
                    doctorId,
                    appointmentDate,
                    Appointment.STATUS_PENDING
            );
            appointment.setProblemDescription(problemDescription);
            appointmentDAO.bookAppointment(appointment);


            response.sendRedirect(request.getContextPath() + "/patient_dashboard.jsp?success=" +
                    encode("Appointment requested with " + doctor.getName() + "!"));
        } catch (SQLException e) {
            redirectWithError(request, response, "Could not book appointment: " + e.getMessage());
        }
    }

    private void redirectWithError(HttpServletRequest request, HttpServletResponse response, String message)
            throws IOException {
        response.sendRedirect(request.getContextPath() + "/patient_dashboard.jsp?error=" + encode(message));
    }

    private static String encode(String value) {
        return URLEncoder.encode(value, StandardCharsets.UTF_8);
    }
}
