<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.health.dao.DoctorDAO" %>
<%@ page import="com.health.model.Doctor" %>
<%@ page import="com.health.model.User" %>
<%@ page import="java.util.Collections" %>
<%@ page import="java.util.List" %>
<%!
    private static String esc(Object value) {
        if (value == null) return "";
        String s = String.valueOf(value);
        return s.replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }

    private static String initials(String name) {
        if (name == null || name.trim().isEmpty()) return "DR";
        String cleaned = name.replaceFirst("(?i)^Dr\\.?\\s*", "").trim();
        String[] parts = cleaned.split("\\s+");
        if (parts.length == 1) {
            return parts[0].substring(0, Math.min(2, parts[0].length())).toUpperCase();
        }
        return ("" + parts[0].charAt(0) + parts[parts.length - 1].charAt(0)).toUpperCase();
    }
%>
<%
    User currentUser = (session != null && session.getAttribute("user") instanceof User)
            ? (User) session.getAttribute("user")
            : null;
    String dashboardHref = (currentUser != null && currentUser.isDoctor())
            ? "doctor_dashboard.jsp"
            : "patient_dashboard.jsp";

    List<Doctor> doctors = Collections.emptyList();
    List<String> specializations = Collections.emptyList();
    String dbNotice = null;
    try {
        DoctorDAO doctorDAO = new DoctorDAO();
        doctors = doctorDAO.findAllDoctors();
        specializations = doctorDAO.findAllSpecializations();
    } catch (Exception e) {
        dbNotice = "Connect MySQL using database/schema.sql to display live doctors.";
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>CareConnect | Online Health Consultation Platform</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="css/style.css" rel="stylesheet">
</head>
<body>

<nav class="navbar navbar-expand-lg navbar-health sticky-top">
    <div class="container py-1">
        <a class="navbar-brand d-flex align-items-center gap-2" href="index.jsp">
            <span class="brand-mark"><i class="bi bi-heart-pulse-fill"></i></span>
            <span>CareConnect</span>
        </a>
        <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#mainNav">
            <span class="navbar-toggler-icon"></span>
        </button>
        <div class="collapse navbar-collapse" id="mainNav">
            <ul class="navbar-nav ms-auto align-items-lg-center gap-2 mt-3 mt-lg-0">
                <li class="nav-item">
                    <a class="nav-link fw-medium" href="#specialists">Specialists</a>
                </li>
                <% if (currentUser != null) { %>
                    <li class="nav-item">
                        <a class="btn btn-teal btn-sm px-3" href="<%= dashboardHref %>">
                            <i class="bi bi-speedometer2 me-1"></i>My Dashboard
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="btn btn-outline-secondary btn-sm px-3" href="login?action=logout">Sign Out</a>
                    </li>
                <% } else { %>
                    <li class="nav-item">
                        <a class="btn btn-outline-teal btn-sm px-3" href="login.jsp">Sign In</a>
                    </li>
                    <li class="nav-item">
                        <a class="btn btn-teal btn-sm px-3" href="register.jsp">Create Account</a>
                    </li>
                <% } %>
            </ul>
        </div>
    </div>
</nav>

<main class="container my-4 my-md-5">
    <!-- Hero Banner -->
    <section class="hero-section mb-5">
        <div class="row align-items-center g-4">
            <div class="col-lg-7">
                <span class="hero-badge mb-3">
                    <i class="bi bi-shield-check"></i> Trusted Digital Healthcare
                </span>
                <h1 class="display-5 fw-bold mb-3">
                    Consult Certified Doctors Online, Anytime.
                </h1>
                <p class="lead text-light opacity-75 mb-4">
                    Browse specialists by expertise, book appointments in seconds, track consultation statuses,
                    and access your digital prescriptions in one unified portal.
                </p>
                <div class="d-flex flex-wrap gap-3">
                    <% if (currentUser != null) { %>
                        <a href="<%= dashboardHref %>" class="btn btn-light btn-lg fw-semibold text-teal px-4">
                            Go to Dashboard <i class="bi bi-arrow-right ms-1"></i>
                        </a>
                    <% } else { %>
                        <a href="register.jsp" class="btn btn-light btn-lg fw-semibold px-4" style="color: #0f766e;">
                            Book a Consultation
                        </a>
                        <a href="login.jsp" class="btn btn-outline-light btn-lg px-4">
                            Sign In
                        </a>
                    <% } %>
                </div>
            </div>
            <div class="col-lg-5">
                <div class="bg-white text-dark rounded-4 p-4 shadow-lg">
                    <div class="d-flex align-items-center justify-content-between mb-3">
                        <span class="fw-bold text-uppercase small text-muted">How It Works</span>
                        <span class="spec-pill">Patient &amp; Doctor Portals</span>
                    </div>
                    <div class="d-flex gap-3 mb-3">
                        <div class="stat-icon bg-primary-subtle text-primary"><i class="bi bi-search"></i></div>
                        <div>
                            <h6 class="fw-bold mb-1">1. Find Your Specialist</h6>
                            <p class="text-muted small mb-0">Filter verified doctors by specialization and consultation fees.</p>
                        </div>
                    </div>
                    <div class="d-flex gap-3 mb-3">
                        <div class="stat-icon bg-info-subtle text-info"><i class="bi bi-calendar2-check"></i></div>
                        <div>
                            <h6 class="fw-bold mb-1">2. Schedule &amp; Track</h6>
                            <p class="text-muted small mb-0">Book a convenient time slot and watch real-time status updates.</p>
                        </div>
                    </div>
                    <div class="d-flex gap-3">
                        <div class="stat-icon bg-success-subtle text-success"><i class="bi bi-file-earmark-medical"></i></div>
                        <div>
                            <h6 class="fw-bold mb-1">3. Receive Digital Prescription</h6>
                            <p class="text-muted small mb-0">Doctors issue medicines and care notes directly to your dashboard.</p>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- Specialists Directory Preview -->
    <section id="specialists" class="mb-5">
        <div class="d-flex flex-wrap justify-content-between align-items-end gap-3 mb-4">
            <div>
                <h2 class="h3 fw-bold mb-1">Available Medical Specialists</h2>
                <p class="text-muted mb-0">Explore registered doctors ready for online consultations.</p>
            </div>
            <% if (!specializations.isEmpty()) { %>
                <div class="d-flex flex-wrap gap-2">
                    <% for (String spec : specializations) { %>
                        <a href="<%= currentUser != null && currentUser.isPatient() ? "patient_dashboard.jsp?specialization=" + java.net.URLEncoder.encode(spec, "UTF-8") : "login.jsp" %>"
                           class="filter-tab">
                            <%= esc(spec) %>
                        </a>
                    <% } %>
                </div>
            <% } %>
        </div>

        <% if (dbNotice != null) { %>
            <div class="alert alert-info d-flex align-items-center gap-2 rounded-3">
                <i class="bi bi-info-circle-fill"></i>
                <span><%= esc(dbNotice) %></span>
            </div>
        <% } else if (doctors.isEmpty()) { %>
            <div class="card-clean p-4 text-center text-muted">
                No doctors registered yet. Register as a Doctor to appear in this directory.
            </div>
        <% } else { %>
            <div class="row g-4">
                <% int count = 0;
                   for (Doctor doc : doctors) {
                       if (count++ >= 6) break; %>
                    <div class="col-md-6 col-lg-4">
                        <div class="card-clean card-hover p-4 h-100 d-flex flex-column justify-content-between">
                            <div>
                                <div class="d-flex align-items-center gap-3 mb-3">
                                    <div class="doctor-avatar"><%= esc(initials(doc.getName())) %></div>
                                    <div>
                                        <h5 class="fw-bold mb-1"><%= esc(doc.getName()) %></h5>
                                        <span class="spec-pill"><%= esc(doc.getSpecialization()) %></span>
                                    </div>
                                </div>
                                <p class="text-muted small mb-3">
                                    <i class="bi bi-envelope me-1"></i><%= esc(doc.getEmail()) %>
                                </p>
                            </div>
                            <div class="d-flex align-items-center justify-content-between pt-3 border-top">
                                <div>
                                    <span class="text-muted small d-block">Consultation Fee</span>
                                    <span class="fw-bold fs-5 text-dark">$<%= esc(doc.getFees()) %></span>
                                </div>
                                <a href="<%= currentUser != null && currentUser.isPatient() ? "patient_dashboard.jsp?specialization=" + java.net.URLEncoder.encode(doc.getSpecialization(), "UTF-8") : "login.jsp" %>"
                                   class="btn btn-outline-teal btn-sm px-3">
                                    Book Now
                                </a>
                            </div>
                        </div>
                    </div>
                <% } %>
            </div>
        <% } %>
    </section>

    <!-- Role Cards -->
    <section class="row g-4">
        <div class="col-md-6">
            <div class="card-clean p-4 h-100">
                <div class="stat-icon bg-primary-subtle text-primary mb-3"><i class="bi bi-person-heart"></i></div>
                <h4 class="fw-bold">For Patients</h4>
                <p class="text-muted">
                    Search specialists by field, schedule consultations, manage upcoming visits, and view prescriptions anytime.
                </p>
                <a href="register.jsp?role=PATIENT" class="btn btn-teal btn-sm px-3">Register as Patient</a>
            </div>
        </div>
        <div class="col-md-6">
            <div class="card-clean p-4 h-100">
                <div class="stat-icon bg-success-subtle text-success mb-3"><i class="bi bi-clipboard2-pulse"></i></div>
                <h4 class="fw-bold">For Doctors</h4>
                <p class="text-muted">
                    Manage your consultation queue, approve or decline requests, and issue structured digital prescriptions.
                </p>
                <a href="register.jsp?role=DOCTOR" class="btn btn-outline-teal btn-sm px-3">Join as Doctor</a>
            </div>
        </div>
    </section>
</main>

<footer class="footer-health py-3 mt-5">
    <div class="container d-flex flex-wrap justify-content-between align-items-center gap-2">
        <span>&copy; 2026 CareConnect Online Health Consultation Platform</span>
        <span>Built with Java Servlets, JSP, JDBC &amp; MySQL</span>
    </div>
</footer>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
