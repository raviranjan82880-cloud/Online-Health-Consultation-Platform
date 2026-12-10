<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.health.dao.AppointmentDAO" %>
<%@ page import="com.health.dao.DoctorDAO" %>
<%@ page import="com.health.model.Appointment" %>
<%@ page import="com.health.model.Doctor" %>
<%@ page import="com.health.model.Prescription" %>
<%@ page import="com.health.model.User" %>
<%@ page import="java.net.URLEncoder" %>
<%@ page import="java.nio.charset.StandardCharsets" %>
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
%>
<%
    User currentUser = (session != null && session.getAttribute("user") instanceof User)
            ? (User) session.getAttribute("user")
            : null;

    if (currentUser == null) {
        response.sendRedirect("login.jsp?error=" +
                URLEncoder.encode("Please sign in to access your doctor dashboard.", StandardCharsets.UTF_8));
        return;
    }
    if (!currentUser.isDoctor()) {
        response.sendRedirect("patient_dashboard.jsp");
        return;
    }

    String statusFilter = request.getParameter("status") != null ? request.getParameter("status").trim().toUpperCase() : "ALL";
    String successMsg = request.getParameter("success");
    String errorMsg = request.getParameter("error");

    DoctorDAO doctorDAO = new DoctorDAO();
    AppointmentDAO appointmentDAO = new AppointmentDAO();

    Doctor doctorProfile = null;
    List<Appointment> allAppointments = Collections.emptyList();
    List<Appointment> appointments = Collections.emptyList();
    String loadError = null;

    try {
        doctorProfile = doctorDAO.findByUserId(currentUser.getUserId());
        if (doctorProfile != null) {
            allAppointments = appointmentDAO.findByDoctorId(doctorProfile.getDoctorId(), "ALL");
            appointments = "ALL".equals(statusFilter)
                    ? allAppointments
                    : appointmentDAO.findByDoctorId(doctorProfile.getDoctorId(), statusFilter);
        } else {
            loadError = "Doctor profile record not found for your account.";
        }
    } catch (Exception e) {
        loadError = "Unable to load consultations: " + e.getMessage();
    }

    int totalCount = allAppointments.size();
    int pendingCount = 0;
    int approvedCount = 0;
    int completedCount = 0;
    for (Appointment a : allAppointments) {
        if (Appointment.STATUS_PENDING.equalsIgnoreCase(a.getStatus())) pendingCount++;
        else if (Appointment.STATUS_APPROVED.equalsIgnoreCase(a.getStatus())) approvedCount++;
        else if (Appointment.STATUS_COMPLETED.equalsIgnoreCase(a.getStatus())) completedCount++;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Doctor Dashboard | CareConnect</title>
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
        <div class="d-flex align-items-center gap-3 ms-auto">
            <div class="d-none d-sm-block text-end">
                <div class="fw-semibold small"><%= esc(currentUser.getName()) %></div>
                <div class="text-muted" style="font-size: 0.75rem;">
                    <%= doctorProfile != null ? esc(doctorProfile.getSpecialization()) : "Doctor Portal" %>
                </div>
            </div>
            <a href="login?action=logout" class="btn btn-outline-secondary btn-sm px-3">
                <i class="bi bi-box-arrow-right me-1"></i>Sign Out
            </a>
        </div>
    </div>
</nav>

<main class="container my-4 my-md-5">
    <% if (successMsg != null && !successMsg.isEmpty()) { %>
        <div class="alert alert-success alert-dismissible fade show d-flex align-items-center gap-2" role="alert">
            <i class="bi bi-check-circle-fill"></i>
            <span><%= esc(successMsg) %></span>
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    <% } %>
    <% if (errorMsg != null && !errorMsg.isEmpty()) { %>
        <div class="alert alert-danger alert-dismissible fade show d-flex align-items-center gap-2" role="alert">
            <i class="bi bi-exclamation-triangle-fill"></i>
            <span><%= esc(errorMsg) %></span>
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    <% } %>
    <% if (loadError != null) { %>
        <div class="alert alert-danger"><%= esc(loadError) %></div>
    <% } %>

    <!-- Doctor Profile Banner -->
    <div class="card-clean p-4 mb-4 d-flex flex-wrap justify-content-between align-items-center gap-3">
        <div>
            <h1 class="h3 fw-bold mb-1"><%= esc(currentUser.getName()) %></h1>
            <div class="d-flex flex-wrap align-items-center gap-2 text-muted small">
                <% if (doctorProfile != null) { %>
                    <span class="spec-pill"><%= esc(doctorProfile.getSpecialization()) %></span>
                    <span>&bull; Consultation Fee: <strong>$<%= esc(doctorProfile.getFees()) %></strong></span>
                <% } %>
                <span>&bull; <%= esc(currentUser.getEmail()) %></span>
            </div>
        </div>
        <span class="badge text-bg-light border px-3 py-2">Doctor Portal</span>
    </div>

    <!-- Summary Stats -->
    <div class="row g-3 mb-4">
        <div class="col-6 col-lg-3">
            <div class="stat-card d-flex align-items-center gap-3">
                <div class="stat-icon bg-light text-dark"><i class="bi bi-people"></i></div>
                <div>
                    <div class="text-muted small">Total Requests</div>
                    <div class="fs-4 fw-bold"><%= totalCount %></div>
                </div>
            </div>
        </div>
        <div class="col-6 col-lg-3">
            <div class="stat-card d-flex align-items-center gap-3">
                <div class="stat-icon bg-warning-subtle text-warning"><i class="bi bi-clock-history"></i></div>
                <div>
                    <div class="text-muted small">Pending Approval</div>
                    <div class="fs-4 fw-bold"><%= pendingCount %></div>
                </div>
            </div>
        </div>
        <div class="col-6 col-lg-3">
            <div class="stat-card d-flex align-items-center gap-3">
                <div class="stat-icon bg-primary-subtle text-primary"><i class="bi bi-calendar2-check"></i></div>
                <div>
                    <div class="text-muted small">Approved</div>
                    <div class="fs-4 fw-bold"><%= approvedCount %></div>
                </div>
            </div>
        </div>
        <div class="col-6 col-lg-3">
            <div class="stat-card d-flex align-items-center gap-3">
                <div class="stat-icon bg-success-subtle text-success"><i class="bi bi-check-all"></i></div>
                <div>
                    <div class="text-muted small">Completed</div>
                    <div class="fs-4 fw-bold"><%= completedCount %></div>
                </div>
            </div>
        </div>
    </div>

    <!-- Appointments Queue -->
    <section class="card-clean p-4">
        <div class="d-flex flex-wrap justify-content-between align-items-center gap-3 mb-4">
            <div>
                <h2 class="h4 fw-bold mb-1">Consultation Queue</h2>
                <p class="text-muted small mb-0">Approve appointments and issue digital prescriptions</p>
            </div>
            <div class="d-flex flex-wrap gap-2">
                <% String[] statuses = {"ALL", "PENDING", "APPROVED", "COMPLETED", "CANCELLED"};
                   for (String st : statuses) { %>
                    <a href="doctor_dashboard.jsp?status=<%= st %>"
                       class="filter-tab <%= st.equalsIgnoreCase(statusFilter) ? "active" : "" %>">
                        <%= st %>
                    </a>
                <% } %>
            </div>
        </div>

        <% if (appointments.isEmpty()) { %>
            <div class="text-center py-4 text-muted">
                <i class="bi bi-inbox fs-2 d-block mb-2"></i>
                No consultations found for this filter.
            </div>
        <% } else { %>
            <div class="table-responsive">
                <table class="table table-clean align-middle mb-0">
                    <thead>
                    <tr>
                        <th>#</th>
                        <th>Patient</th>
                        <th>Scheduled Time</th>
                        <th>Status</th>
                        <th>Prescription</th>
                        <th class="text-end">Actions</th>
                    </tr>
                    </thead>
                    <tbody>
                    <% for (Appointment appt : appointments) {
                           String st = appt.getStatus() != null ? appt.getStatus().toUpperCase() : "PENDING";
                           Prescription rx = appt.getPrescription();
                           boolean isPending = Appointment.STATUS_PENDING.equals(st);
                           boolean isApproved = Appointment.STATUS_APPROVED.equals(st);
                           boolean isCompleted = Appointment.STATUS_COMPLETED.equals(st);
                    %>
                        <tr>
                            <td class="fw-semibold text-muted">#<%= appt.getAppointmentId() %></td>
                            <td>
                                <div class="fw-semibold"><%= esc(appt.getPatientName()) %></div>
                                <div class="text-muted small"><%= esc(appt.getPatientEmail()) %></div>
                                <div class="text-dark small mt-1"><strong>Problem:</strong> <%= esc(appt.getProblemDescription()) %></div>
                            </td>
                            <td><%= esc(appt.getFormattedDate()) %></td>
                            <td>
                                <span class="status-badge <%= esc(appt.getStatusBadgeClass()) %>">
                                    <%= esc(st) %>
                                </span>
                            </td>
                            <td>
                                <% if (rx != null) { %>
                                    <span class="badge text-bg-success-subtle text-success border border-success-subtle">
                                        <i class="bi bi-check2 me-1"></i>Issued
                                    </span>
                                <% } else { %>
                                    <span class="text-muted small">Not issued</span>
                                <% } %>
                            </td>
                            <td class="text-end">
                                <div class="d-inline-flex flex-wrap justify-content-end gap-2">
                                    <% if (isPending) { %>
                                        <form action="update-appointment" method="post" class="d-inline">
                                            <input type="hidden" name="appointmentId" value="<%= appt.getAppointmentId() %>">
                                            <input type="hidden" name="status" value="APPROVED">
                                            <button type="submit" class="btn btn-teal btn-sm">
                                                <i class="bi bi-check-lg me-1"></i>Approve
                                            </button>
                                        </form>
                                        <form action="update-appointment" method="post" class="d-inline"
                                              onsubmit="return confirm('Decline appointment #<%= appt.getAppointmentId() %>?');">
                                            <input type="hidden" name="appointmentId" value="<%= appt.getAppointmentId() %>">
                                            <input type="hidden" name="status" value="CANCELLED">
                                            <button type="submit" class="btn btn-outline-danger btn-sm">Decline</button>
                                        </form>
                                    <% } else if (isApproved || isCompleted) { %>
                                        <button type="button"
                                                class="btn <%= rx != null ? "btn-outline-teal" : "btn-teal" %> btn-sm rx-modal-btn"
                                                data-bs-toggle="modal"
                                                data-bs-target="#prescriptionModal"
                                                data-appt-id="<%= appt.getAppointmentId() %>"
                                                data-patient-name="<%= esc(appt.getPatientName()) %>"
                                                data-appt-date="<%= esc(appt.getFormattedDate()) %>"
                                                data-medicines="<%= rx != null ? esc(rx.getMedicines()) : "" %>"
                                                data-notes="<%= rx != null ? esc(rx.getNotes()) : "" %>">
                                            <i class="bi bi-prescription2 me-1"></i>
                                            <%= rx != null ? "Edit Prescription" : "Write Prescription" %>
                                        </button>
                                        <% if (isApproved) { %>
                                            <form action="update-appointment" method="post" class="d-inline"
                                                  onsubmit="return confirm('Cancel appointment #<%= appt.getAppointmentId() %>?');">
                                                <input type="hidden" name="appointmentId" value="<%= appt.getAppointmentId() %>">
                                                <input type="hidden" name="status" value="CANCELLED">
                                                <button type="submit" class="btn btn-outline-danger btn-sm">Cancel</button>
                                            </form>
                                        <% } %>
                                    <% } else { %>
                                        <span class="text-muted small">No actions</span>
                                    <% } %>
                                </div>
                            </td>
                        </tr>
                    <% } %>
                    </tbody>
                </table>
            </div>
        <% } %>
    </section>
</main>

<!-- Prescription Modal -->
<div class="modal fade" id="prescriptionModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content rounded-4 border-0 shadow">
            <form action="prescription" method="post">
                <div class="modal-header">
                    <div>
                        <h5 class="modal-title fw-bold mb-0">
                            <i class="bi bi-prescription2 me-2 text-teal"></i>Issue Prescription
                        </h5>
                        <small class="text-muted" id="rxPatientMeta"></small>
                    </div>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <input type="hidden" name="appointmentId" id="rxAppointmentId">
                    <div class="mb-3">
                        <label for="rxMedicinesInput" class="form-label fw-medium">Medicines &amp; Dosage</label>
                        <textarea class="form-control" id="rxMedicinesInput" name="medicines" rows="4"
                                  placeholder="e.g. Amoxicillin 500mg - 1 capsule twice daily for 5 days" required></textarea>
                    </div>
                    <div class="mb-2">
                        <label for="rxNotesInput" class="form-label fw-medium">Clinical Notes &amp; Instructions</label>
                        <textarea class="form-control" id="rxNotesInput" name="notes" rows="3"
                                  placeholder="e.g. Take after meals, stay hydrated, follow up in 1 week."></textarea>
                    </div>
                    <div class="form-text">
                        Saving this prescription will automatically mark the consultation as <strong>COMPLETED</strong>.
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-light" data-bs-dismiss="modal">Close</button>
                    <button type="submit" class="btn btn-teal px-4">Save Prescription</button>
                </div>
            </form>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
    (function () {
        document.querySelectorAll('.rx-modal-btn').forEach(function (btn) {
            btn.addEventListener('click', function () {
                document.getElementById('rxAppointmentId').value = btn.dataset.apptId || '';
                document.getElementById('rxPatientMeta').textContent =
                    (btn.dataset.patientName || '') + ' • ' + (btn.dataset.apptDate || '');
                document.getElementById('rxMedicinesInput').value = btn.dataset.medicines || '';
                document.getElementById('rxNotesInput').value = btn.dataset.notes || '';
            });
        });
    })();
</script>
</body>
</html>
