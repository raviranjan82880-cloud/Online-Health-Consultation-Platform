package com.health.servlet;

import com.health.dao.UserDAO;
import com.health.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.math.BigDecimal;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.sql.SQLException;
import java.util.regex.Pattern;

/**
 * Handles user registration for both Patients and Doctors.
 */
@WebServlet("/register")
public class RegisterServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private static final Pattern EMAIL_PATTERN =
            Pattern.compile("^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$");

    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("/register.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        String name = trim(request.getParameter("name"));
        String email = trim(request.getParameter("email"));
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");
        String role = trim(request.getParameter("role")).toUpperCase();
        String specialization = trim(request.getParameter("specialization"));
        String feesStr = trim(request.getParameter("fees"));

        // Preserve input values if validation fails
        request.setAttribute("name", name);
        request.setAttribute("email", email);
        request.setAttribute("role", role.isEmpty() ? User.ROLE_PATIENT : role);
        request.setAttribute("specialization", specialization);
        request.setAttribute("fees", feesStr);

        String validationError = validateInput(name, email, password, confirmPassword, role, specialization, feesStr);
        if (validationError != null) {
            request.setAttribute("error", validationError);
            request.getRequestDispatcher("/register.jsp").forward(request, response);
            return;
        }

        try {
            if (userDAO.emailExists(email)) {
                request.setAttribute("error", "An account with this email address already exists.");
                request.getRequestDispatcher("/register.jsp").forward(request, response);
                return;
            }

            User user = new User(name, email, password, role);
            if (User.ROLE_DOCTOR.equals(role)) {
                BigDecimal fees = new BigDecimal(feesStr);
                userDAO.registerDoctor(user, specialization, fees);
            } else {
                userDAO.registerPatient(user);
            }

            String msg = URLEncoder.encode("Account created successfully! Please sign in.", StandardCharsets.UTF_8);
            response.sendRedirect(request.getContextPath() + "/login.jsp?success=" + msg);
        } catch (SQLException e) {
            request.setAttribute("error", "Registration failed due to a database error: " + e.getMessage());
            request.getRequestDispatcher("/register.jsp").forward(request, response);
        }
    }

    private String validateInput(String name, String email, String password, String confirmPassword,
                                 String role, String specialization, String feesStr) {
        if (name.isEmpty() || name.length() < 2) {
            return "Please enter your full name (at least 2 characters).";
        }
        if (email.isEmpty() || !EMAIL_PATTERN.matcher(email).matches()) {
            return "Please enter a valid email address.";
        }
        if (password == null || password.length() < 6) {
            return "Password must be at least 6 characters long.";
        }
        if (!password.equals(confirmPassword)) {
            return "Passwords do not match.";
        }
        if (!User.ROLE_PATIENT.equals(role) && !User.ROLE_DOCTOR.equals(role)) {
            return "Please select a valid account role.";
        }
        if (User.ROLE_DOCTOR.equals(role)) {
            if (specialization.isEmpty()) {
                return "Please specify your medical specialization.";
            }
            try {
                BigDecimal fees = new BigDecimal(feesStr);
                if (fees.compareTo(BigDecimal.ZERO) < 0) {
                    return "Consultation fees cannot be negative.";
                }
            } catch (NumberFormatException e) {
                return "Please enter a valid numeric consultation fee.";
            }
        }
        return null;
    }

    private static String trim(String s) {
        return s == null ? "" : s.trim();
    }
}
