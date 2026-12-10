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

    if (currentUser == null) {
        response.sendRedirect("login.jsp?error=" +
                URLEncoder.encode("Please sign in to access your patient dashboard.", StandardCharsets.UTF_8));
        return;
    }
    if (!currentUser.isPatient()) {
        response.sendRedirect("doctor_dashboard.jsp");
        return;
    }

    String specFilter = request.getParameter("specialization") != null ? request.getParameter("specialization").trim() : "ALL";
    String keyword = request.getParameter("q") != null ? request.getParameter("q").trim() : "";
    String statusFilter = request.getParameter("status") != null ? request.getParameter("status").trim().toUpperCase() : "ALL";

    String successMsg = request.getParameter("success");
    String errorMsg = request.getParameter("error");

    DoctorDAO doctorDAO = new DoctorDAO();
    AppointmentDAO appointmentDAO = new AppointmentDAO();

    List<String> specializations = Collections.emptyList();
    List<Doctor> doctors = Collections.emptyList();
    List<Appointment> allAppointments = Collections.emptyList();
    List<Appointment> appointments = Collections.emptyList();
    String loadError = null;

    try {
        specializations = doctorDAO.findAllSpecializations();
        doctors = doctorDAO.searchDoctors(specFilter, keyword);
        allAppointments = appointmentDAO.findByPatientId(currentUser.getUserId(), "ALL");
        appointments = "ALL".equals(statusFilter)
                ? allAppointments
                : appointmentDAO.findByPatientId(currentUser.getUserId(), statusFilter);
    } catch (Exception e) {
        loadError = "Unable to load dashboard data: " + e.getMessage();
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
    <title>Patient Dashboard | CareConnect</title>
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
                <div class="text-muted" style="font-size: 0.75rem;">Patient Portal</div>
            </div>
            <a href="login?action=logout" class="btn btn-outline-secondary btn-sm px-3">
                <i class="bi bi-box-arrow-right me-1"></i>Sign Out
            </a>
        </div>
    </div>
</nav>

<main class="container my-4 my-md-5">
    <!-- Alerts -->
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

    <!-- Header & Stats -->
    <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-4">
        <div>
            <h1 class="h3 fw-bold mb-1">Welcome, <%= esc(currentUser.getName()) %></h1>
            <p class="text-muted mb-0">Find a specialist, book consultations, and review your prescriptions.</p>
        </div>
    </div>

    <div class="row g-3 mb-5">
        <div class="col-6 col-lg-3">
            <div class="stat-card d-flex align-items-center gap-3">
                <div class="stat-icon bg-light text-dark"><i class="bi bi-calendar-week"></i></div>
                <div>
                    <div class="text-muted small">Total Bookings</div>
                    <div class="fs-4 fw-bold"><%= totalCount %></div>
                </div>
            </div>
        </div>
        <div class="col-6 col-lg-3">
            <div class="stat-card d-flex align-items-center gap-3">
                <div class="stat-icon bg-warning-subtle text-warning"><i class="bi bi-hourglass-split"></i></div>
                <div>
                    <div class="text-muted small">Pending</div>
                    <div class="fs-4 fw-bold"><%= pendingCount %></div>
                </div>
            </div>
        </div>
        <div class="col-6 col-lg-3">
            <div class="stat-card d-flex align-items-center gap-3">
                <div class="stat-icon bg-primary-subtle text-primary"><i class="bi bi-check2-circle"></i></div>
                <div>
                    <div class="text-muted small">Approved</div>
                    <div class="fs-4 fw-bold"><%= approvedCount %></div>
                </div>
            </div>
        </div>
        <div class="col-6 col-lg-3">
            <div class="stat-card d-flex align-items-center gap-3">
                <div class="stat-icon bg-success-subtle text-success"><i class="bi bi-file-earmark-medical"></i></div>
                <div>
                    <div class="text-muted small">Completed</div>
                    <div class="fs-4 fw-bold"><%= completedCount %></div>
                </div>
            </div>
        </div>
    </div>

    <!-- Find a Doctor & Search/Filter -->
    <section class="mb-5">
        <div class="card-clean p-4">
            <div class="d-flex flex-wrap justify-content-between align-items-center gap-3 mb-4">
                <div>
                    <h2 class="h4 fw-bold mb-1">Find a Doctor</h2>
                    <p class="text-muted small mb-0">Search by doctor name or filter by medical specialization</p>
                </div>
                <form action="patient_dashboard.jsp" method="get" class="d-flex flex-wrap gap-2">
                    <input type="hidden" name="status" value="<%= esc(statusFilter) %>">
                    <div class="input-group input-group-sm" style="width: 220px;">
                        <span class="input-group-text bg-white"><i class="bi bi-search text-muted"></i></span>
                        <input type="text" class="form-control" name="q" placeholder="Search doctor or field..."
                               value="<%= esc(keyword) %>">
                    </div>
                    <select class="form-select form-select-sm" name="specialization" style="width: 190px;"
                            onchange="this.form.submit()">
                        <option value="ALL" <%= "ALL".equalsIgnoreCase(specFilter) ? "selected" : "" %>>
                            All Specializations
                        </option>
                        <% for (String spec : specializations) { %>
                            <option value="<%= esc(spec) %>" <%= spec.equalsIgnoreCase(specFilter) ? "selected" : "" %>>
                                <%= esc(spec) %>
                            </option>
                        <% } %>
                    </select>
                    <button type="submit" class="btn btn-teal btn-sm px-3">Filter</button>
                    <% if (!"ALL".equalsIgnoreCase(specFilter) || !keyword.isEmpty()) { %>
                        <a href="patient_dashboard.jsp" class="btn btn-outline-secondary btn-sm">Reset</a>
                    <% } %>
                </form>
            </div>

            <% if (doctors.isEmpty()) { %>
                <div class="text-center py-4 text-muted">
                    <i class="bi bi-search fs-2 d-block mb-2"></i>
                    No doctors matched your filter criteria.
                </div>
            <% } else { %>
                <div class="row g-3">
                    <% for (Doctor doc : doctors) { %>
                        <div class="col-md-6 col-lg-4">
                            <div class="card-clean card-hover p-3 h-100 d-flex flex-column justify-content-between">
                                <div>
                                    <div class="d-flex align-items-center gap-3 mb-3">
                                        <div class="doctor-avatar"><%= esc(initials(doc.getName())) %></div>
                                        <div>
                                            <h5 class="fw-bold mb-1 h6"><%= esc(doc.getName()) %></h5>
                                            <span class="spec-pill"><%= esc(doc.getSpecialization()) %></span>
                                        </div>
                                    </div>
                                    <p class="text-muted small mb-2">
                                        <i class="bi bi-envelope me-1"></i><%= esc(doc.getEmail()) %>
                                    </p>
                                </div>
                                <div class="d-flex align-items-center justify-content-between pt-2 border-top">
                                    <div>
                                        <span class="text-muted" style="font-size: 0.75rem;">Fee</span>
                                        <div class="fw-bold text-dark">$<%= esc(doc.getFees()) %></div>
                                    </div>
                                    <button type="button"
                                            class="btn btn-teal btn-sm px-3 book-btn"
                                            data-bs-toggle="modal"
                                            data-bs-target="#bookModal"
                                            data-doctor-id="<%= doc.getDoctorId() %>"
                                            data-doctor-name="<%= esc(doc.getName()) %>"
                                            data-doctor-spec="<%= esc(doc.getSpecialization()) %>"
                                            data-doctor-fees="<%= esc(doc.getFees()) %>">
                                        <i class="bi bi-calendar-plus me-1"></i>Book
                                    </button>
                                </div>
                            </div>
                        </div>
                    <% } %>
                </div>
            <% } %>
        </div>
    </section>

    <!-- My Appointments -->
    <section>
        <div class="card-clean p-4">
            <div class="d-flex flex-wrap justify-content-between align-items-center gap-3 mb-4">
                <div>
                    <h2 class="h4 fw-bold mb-1">My Consultations</h2>
                    <p class="text-muted small mb-0">Track appointment approvals and view issued prescriptions</p>
                </div>
                <div class="d-flex flex-wrap gap-2">
                    <% String[] statuses = {"ALL", "PENDING", "APPROVED", "COMPLETED", "CANCELLED"};
                       for (String st : statuses) {
                           String url = "patient_dashboard.jsp?status=" + st
                                   + "&specialization=" + URLEncoder.encode(specFilter, StandardCharsets.UTF_8)
                                   + "&q=" + URLEncoder.encode(keyword, StandardCharsets.UTF_8);
                    %>
                        <a href="<%= url %>" class="filter-tab <%= st.equalsIgnoreCase(statusFilter) ? "active" : "" %>">
                            <%= st %>
                        </a>
                    <% } %>
                </div>
            </div>

            <% if (appointments.isEmpty()) { %>
                <div class="text-center py-4 text-muted">
                    <i class="bi bi-calendar-x fs-2 d-block mb-2"></i>
                    No appointments found for this filter.
                </div>
            <% } else { %>
                <div class="table-responsive">
                    <table class="table table-clean align-middle mb-0">
                        <thead>
                        <tr>
                            <th>#</th>
                            <th>Doctor</th>
                            <th>Specialization</th>
                            <th>Date &amp; Time</th>
                            <th>Fee</th>
                            <th>Status</th>
                            <th class="text-end">Actions</th>
                        </tr>
                        </thead>
                        <tbody>
                        <% for (Appointment appt : appointments) {
                               Prescription rx = appt.getPrescription();
                               boolean canCancel = Appointment.STATUS_PENDING.equalsIgnoreCase(appt.getStatus())
                                       || Appointment.STATUS_APPROVED.equalsIgnoreCase(appt.getStatus());
                        %>
                            <tr>
                                <td class="fw-semibold text-muted">#<%= appt.getAppointmentId() %></td>
                                <td class="fw-semibold"><%= esc(appt.getDoctorName()) %></td>
                                <td><span class="spec-pill"><%= esc(appt.getSpecialization()) %></span></td>
                                <td><%= esc(appt.getFormattedDate()) %></td>
                                <td class="fw-semibold">$<%= esc(appt.getFees()) %></td>
                                <td>
                                    <span class="status-badge <%= esc(appt.getStatusBadgeClass()) %>">
                                        <%= esc(appt.getStatus()) %>
                                    </span>
                                </td>
                                <td class="text-end">
                                    <div class="d-inline-flex gap-2">
                                        <% if (rx != null) { %>
                                            <button type="button"
                                                    class="btn btn-outline-teal btn-sm view-rx-btn"
                                                    data-bs-toggle="modal"
                                                    data-bs-target="#rxModal"
                                                    data-doctor="<%= esc(appt.getDoctorName()) %>"
                                                    data-spec="<%= esc(appt.getSpecialization()) %>"
                                                    data-date="<%= esc(appt.getFormattedDate()) %>"
                                                    data-medicines="<%= esc(rx.getMedicines()) %>"
                                                    data-notes="<%= esc(rx.getNotes()) %>">
                                                <i class="bi bi-file-medical me-1"></i>Prescription
                                            </button>
                                        <% } %>
                                        <% if (canCancel) { %>
                                            <form action="update-appointment" method="post" class="d-inline"
                                                  onsubmit="return confirm('Cancel appointment #<%= appt.getAppointmentId() %>?');">
                                                <input type="hidden" name="appointmentId" value="<%= appt.getAppointmentId() %>">
                                                <input type="hidden" name="status" value="CANCELLED">
                                                <button type="submit" class="btn btn-outline-danger btn-sm">
                                                    Cancel
                                                </button>
                                            </form>
                                        <% } %>
                                    </div>
                                </td>
                            </tr>
                        <% } %>
                        </tbody>
                    </table>
                </div>
            <% } %>
        </div>
    </section>
</main>

<!-- Book Appointment Modal -->
<div class="modal fade" id="bookModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content rounded-4 border-0 shadow">
            <form action="book-appointment" method="post">
                <div class="modal-header border-bottom-0 pb-0">
                    <h5 class="modal-title fw-bold">Book Consultation</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <input type="hidden" name="doctorId" id="modalDoctorId">
                    <div class="p-3 rounded-3 bg-light border mb-3">
                        <div class="fw-bold fs-6" id="modalDoctorName"></div>
                        <div class="d-flex justify-content-between align-items-center mt-1">
                            <span class="spec-pill" id="modalDoctorSpec"></span>
                            <span class="fw-bold text-dark">Fee: $<span id="modalDoctorFees"></span></span>
                        </div>
                    </div>
                    <div class="mb-2">
                        <label for="appointmentDate" class="form-label fw-medium">Preferred Date &amp; Time</label>
                        <input type="datetime-local" class="form-control" id="appointmentDate" name="appointmentDate" required>
                        <div class="form-text">Your request will be sent to the doctor for approval.</div>
                    </div>
                    <div class="mb-3">
                        <label for="problemDescription" class="form-label fw-medium">Health Problem / Symptoms</label>
                        <textarea class="form-control" id="problemDescription" name="problemDescription" rows="3" required placeholder="Describe your symptoms or reason for consultation..."></textarea>
                    </div>
                </div>
                <div class="modal-footer border-top-0 pt-0">
                    <button type="button" class="btn btn-light" data-bs-dismiss="modal">Close</button>
                    <button type="submit" class="btn btn-teal px-4">Confirm Booking</button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- View Prescription Modal -->
<div class="modal fade" id="rxModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content rounded-4 border-0 shadow">
            <div class="modal-header">
                <div>
                    <h5 class="modal-title fw-bold mb-0"><i class="bi bi-file-earmark-medical me-2 text-teal"></i>Digital Prescription</h5>
                    <small class="text-muted" id="rxMeta"></small>
                </div>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body">
                <div class="mb-3">
                    <div class="small fw-bold text-uppercase text-muted mb-1">Prescribed Medicines</div>
                    <div class="p-3 rounded-3 bg-light border" style="white-space: pre-wrap;" id="rxMedicines"></div>
                </div>
                <div>
                    <div class="small fw-bold text-uppercase text-muted mb-1">Doctor's Notes &amp; Advice</div>
                    <div class="p-3 rounded-3 bg-light border" style="white-space: pre-wrap;" id="rxNotes"></div>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-outline-secondary btn-sm" onclick="window.print()">
                    <i class="bi bi-printer me-1"></i>Print
                </button>
                <button type="button" class="btn btn-teal btn-sm px-3" data-bs-dismiss="modal">Close</button>
            </div>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
    (function () {
        // Set min attribute on datetime-local to current local time
        const dateInput = document.getElementById('appointmentDate');
        if (dateInput) {
            const now = new Date();
            now.setMinutes(now.getMinutes() - now.getTimezoneOffset());
            dateInput.min = now.toISOString().slice(0, 16);
        }

        document.querySelectorAll('.book-btn').forEach(function (btn) {
            btn.addEventListener('click', function () {
                document.getElementById('modalDoctorId').value = btn.dataset.doctorId || '';
                document.getElementById('modalDoctorName').textContent = btn.dataset.doctorName || '';
                document.getElementById('modalDoctorSpec').textContent = btn.dataset.doctorSpec || '';
                document.getElementById('modalDoctorFees').textContent = btn.dataset.doctorFees || '';
            });
        });

        document.querySelectorAll('.view-rx-btn').forEach(function (btn) {
            btn.addEventListener('click', function () {
                const meta = (btn.dataset.doctor || '') + ' (' + (btn.dataset.spec || '') + ') • ' + (btn.dataset.date || '');
                document.getElementById('rxMeta').textContent = meta;
                document.getElementById('rxMedicines').textContent = btn.dataset.medicines || 'No medicines listed.';
                document.getElementById('rxNotes').textContent = btn.dataset.notes || 'No additional notes.';
            });
        });
    })();
</script>
</body>
</html>``