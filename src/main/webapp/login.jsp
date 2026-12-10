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
    String error = request.getAttribute("error") != null
            ? (String) request.getAttribute("error")
            : request.getParameter("error");
    String success = request.getParameter("success");
    String email = request.getAttribute("email") != null ? (String) request.getAttribute("email") : "";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sign In | CareConnect</title>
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
        <a href="register.jsp" class="btn btn-teal btn-sm px-3">Create Account</a>
    </div>
</nav>

<main class="container my-5">
    <div class="auth-card p-4 p-md-5">
        <div class="text-center mb-4">
            <div class="brand-mark mx-auto mb-3" style="width: 48px; height: 48px; font-size: 1.4rem;">
                <i class="bi bi-shield-lock-fill"></i>
            </div>
            <h1 class="h3 fw-bold mb-1">Welcome Back</h1>
            <p class="text-muted small mb-0">Sign in to access your Patient or Doctor portal</p>
        </div>

        <% if (success != null && !success.isEmpty()) { %>
            <div class="alert alert-success d-flex align-items-center gap-2 py-2" role="alert">
                <i class="bi bi-check-circle-fill"></i>
                <span><%= esc(success) %></span>
            </div>
        <% } %>

        <% if (error != null && !error.isEmpty()) { %>
            <div class="alert alert-danger d-flex align-items-center gap-2 py-2" role="alert">
                <i class="bi bi-exclamation-triangle-fill"></i>
                <span><%= esc(error) %></span>
            </div>
        <% } %>

        <form action="login" method="post" id="loginForm">
            <div class="mb-3">
                <label for="email" class="form-label fw-medium">Email Address</label>
                <input type="email" class="form-control" id="email" name="email"
                       placeholder="name@example.com" value="<%= esc(email) %>" required>
            </div>

            <div class="mb-4">
                <label for="password" class="form-label fw-medium">Password</label>
                <input type="password" class="form-control" id="password" name="password"
                       placeholder="Enter your password" required>
            </div>

            <button type="submit" class="btn btn-teal w-100 py-2 fs-6">
                Sign In <i class="bi bi-box-arrow-in-right ms-1"></i>
            </button>
        </form>

        <!-- Demo Quick-Fill Helper -->
        <div class="mt-4 pt-3 border-top">
            <p class="text-muted small fw-semibold mb-2">
                <i class="bi bi-lightning-charge me-1"></i>Demo Seed Accounts (password: <code>password123</code>)
            </p>
            <div class="d-flex flex-wrap gap-2">
                <button type="button" class="btn btn-outline-secondary btn-sm"
                        onclick="fillDemo('alice@patient.com', 'password123')">
                    Patient Demo (Alice)
                </button>
                <button type="button" class="btn btn-outline-secondary btn-sm"
                        onclick="fillDemo('sarah@clinic.com', 'password123')">
                    Doctor Demo (Dr. Sarah)
                </button>
            </div>
        </div>
    </div>
</main>

<script>
    function fillDemo(email, password) {
        document.getElementById('email').value = email;
        document.getElementById('password').value = password;
    }
</script>
</body>
</html>
