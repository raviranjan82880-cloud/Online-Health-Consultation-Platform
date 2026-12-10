<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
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
    String error = (String) request.getAttribute("error");
    String name = request.getAttribute("name") != null ? (String) request.getAttribute("name") : "";
    String email = request.getAttribute("email") != null ? (String) request.getAttribute("email") : "";
    String selectedRole = (String) request.getAttribute("role");
    if (selectedRole == null || selectedRole.isEmpty()) {
        String paramRole = request.getParameter("role");
        selectedRole = "DOCTOR".equalsIgnoreCase(paramRole) ? "DOCTOR" : "PATIENT";
    }
    String specialization = request.getAttribute("specialization") != null ? (String) request.getAttribute("specialization") : "";
    String fees = request.getAttribute("fees") != null ? (String) request.getAttribute("fees") : "";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Register | CareConnect</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="css/style.css" rel="stylesheet">
</head>
<body>

<nav class="navbar navbar-health">
    <div class="container py-1">
        <a class="navbar-brand d-flex align-items-center gap-2" href="index.jsp">
            <span class="brand-mark"><i class="bi bi-heart-pulse-fill"></i></span>
            <span>CareConnect</span>
        </a>
        <a href="login.jsp" class="btn btn-outline-teal btn-sm px-3">Already have an account? Sign In</a>
    </div>
</nav>

<main class="container my-5">
    <div class="auth-card p-4 p-md-5">
        <div class="text-center mb-4">
            <h1 class="h3 fw-bold mb-1">Create Your Account</h1>
            <p class="text-muted small mb-0">Join CareConnect as a Patient or Medical Specialist</p>
        </div>

        <% if (error != null) { %>
            <div class="alert alert-danger d-flex align-items-center gap-2 py-2" role="alert">
                <i class="bi bi-exclamation-triangle-fill"></i>
                <span><%= esc(error) %></span>
            </div>
        <% } %>

        <form action="register" method="post" novalidate>
            <!-- Role Selector -->
            <div class="mb-3">
                <label class="form-label fw-semibold small text-uppercase text-muted">Account Type</label>
                <div class="row g-2">
                    <div class="col-6">
                        <input type="radio" class="btn-check" name="role" id="rolePatient" value="PATIENT"
                               <%= !"DOCTOR".equals(selectedRole) ? "checked" : "" %>>
                        <label class="btn btn-outline-teal w-100 py-2" for="rolePatient">
                            <i class="bi bi-person me-1"></i> Patient
                        </label>
                    </div>
                    <div class="col-6">
                        <input type="radio" class="btn-check" name="role" id="roleDoctor" value="DOCTOR"
                               <%= "DOCTOR".equals(selectedRole) ? "checked" : "" %>>
                        <label class="btn btn-outline-teal w-100 py-2" for="roleDoctor">
                            <i class="bi bi-clipboard2-pulse me-1"></i> Doctor
                        </label>
                    </div>
                </div>
            </div>

            <div class="mb-3">
                <label for="name" class="form-label fw-medium">Full Name</label>
                <input type="text" class="form-control" id="name" name="name"
                       placeholder="e.g. Dr. Priya Nair or John Doe" value="<%= esc(name) %>" required>
            </div>

            <div class="mb-3">
                <label for="email" class="form-label fw-medium">Email Address</label>
                <input type="email" class="form-control" id="email" name="email"
                       placeholder="name@example.com" value="<%= esc(email) %>" required>
            </div>

            <!-- Doctor-specific fields -->
            <div id="doctorFields" class="p-3 rounded-3 bg-light border mb-3"
                 style="display: <%= "DOCTOR".equals(selectedRole) ? "block" : "none" %>;">
                <div class="small fw-bold text-uppercase text-muted mb-2">
                    <i class="bi bi-award me-1"></i>Doctor Profile Details
                </div>
                <div class="mb-3">
                    <label for="specialization" class="form-label fw-medium">Specialization</label>
                    <input type="text" class="form-control" id="specialization" name="specialization"
                           list="specializationOptions" placeholder="e.g. Cardiology"
                           value="<%= esc(specialization) %>">
                    <datalist id="specializationOptions">
                        <option value="Cardiology">
                        <option value="Dermatology">
                        <option value="Pediatrics">
                        <option value="General Medicine">
                        <option value="Neurology">
                        <option value="Orthopedics">
                    </datalist>
                </div>
                <div>
                    <label for="fees" class="form-label fw-medium">Consultation Fee ($)</label>
                    <input type="number" step="0.01" min="0" class="form-control" id="fees" name="fees"
                           placeholder="e.g. 90.00" value="<%= esc(fees) %>">
                </div>
            </div>

            <div class="row g-3 mb-4">
                <div class="col-md-6">
                    <label for="password" class="form-label fw-medium">Password</label>
                    <input type="password" class="form-control" id="password" name="password"
                           minlength="6" placeholder="Min. 6 characters" required>
                </div>
                <div class="col-md-6">
                    <label for="confirmPassword" class="form-label fw-medium">Confirm Password</label>
                    <input type="password" class="form-control" id="confirmPassword" name="confirmPassword"
                           minlength="6" placeholder="Re-enter password" required>
                </div>
            </div>

            <button type="submit" class="btn btn-teal w-100 py-2 fs-6">
                Create Account <i class="bi bi-arrow-right ms-1"></i>
            </button>
        </form>
    </div>
</main>

<script>
    (function () {
        const patientRadio = document.getElementById('rolePatient');
        const doctorRadio = document.getElementById('roleDoctor');
        const doctorFields = document.getElementById('doctorFields');
        const specInput = document.getElementById('specialization');
        const feesInput = document.getElementById('fees');

        function toggleDoctorFields() {
            const isDoc = doctorRadio.checked;
            doctorFields.style.display = isDoc ? 'block' : 'none';
            specInput.required = isDoc;
            feesInput.required = isDoc;
        }

        patientRadio.addEventListener('change', toggleDoctorFields);
        doctorRadio.addEventListener('change', toggleDoctorFields);
        toggleDoctorFields();
    })();
</script>
</body>
</html>
