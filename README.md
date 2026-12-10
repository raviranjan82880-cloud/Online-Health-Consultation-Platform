# CareConnect — Online Health Consultation Platform

A modular, role-based **Online Health Consultation Platform** built with **Java Servlets, JSP, JDBC, MySQL**, and **Bootstrap 5**, packaged as a Maven WAR for **Apache Tomcat 10.1 / 11**.

---

## Project Overview & Key Features

CareConnect connects patients and medical specialists through separate, session-protected portals:

### Patient Flow (`patient_dashboard.jsp`)
- **Specialist Discovery**: Browse registered doctors, search by name or specialty keyword, and filter dynamically by medical specialization.
- **Appointment Booking Modal**: Schedule a consultation with a preferred future date/time and a required **Health Problem / Symptoms** description (`problem_description`), backed by server-side slot-conflict validation.
- **Consultation Tracking**: View live summary counters (`Total`, `Pending`, `Approved`, `Completed`), filter appointments by status with color-coded status badges, and cancel pending or approved bookings.
- **Digital Prescription Modal**: Inspect prescribed medicines and clinical notes issued by the doctor, with one-click print support.

### Doctor Flow (`doctor_dashboard.jsp`)
- **Profile & Queue Overview**: View specialization, consultation fee, and real-time consultation metrics (`Total`, `Pending Approval`, `Approved`, `Completed`).
- **Symptom & Queue Management**: Review each patient's submitted `problem_description`, filter consultations by status, and **Approve** or **Decline** (`CANCELLED`) pending requests.
- **Prescription Modal**: Issue or edit structured prescriptions (medicines/dosage + clinical notes). Saving a prescription atomically updates the `prescriptions` table and marks the appointment `COMPLETED`.

---

## Folder & Package Structure

```text
online-health-consultation/
├── .gitignore
├── pom.xml
├── README.md
├── database/
│   └── schema.sql                          # MySQL schema, ALTER note, and demo seed data
└── src/
    └── main/
        ├── java/
        │   └── com/
        │       └── health/
        │           ├── model/              # Domain POJOs
        │           │   ├── User.java
        │           │   ├── Doctor.java
        │           │   ├── Appointment.java
        │           │   └── Prescription.java
        │           ├── dao/                # JDBC Data Access Layer
        │           │   ├── DBConnection.java
        │           │   ├── UserDAO.java
        │           │   ├── DoctorDAO.java
        │           │   ├── AppointmentDAO.java
        │           │   └── PrescriptionDAO.java
        │           └── servlet/            # Jakarta Servlet Controllers
        │               ├── RegisterServlet.java
        │               ├── LoginServlet.java
        │               ├── BookAppointmentServlet.java
        │               ├── UpdateAppointmentServlet.java
        │               └── PrescriptionServlet.java
        └── webapp/                         # JSP Views, Assets & Descriptor
            ├── index.jsp
            ├── register.jsp
            ├── login.jsp
            ├── patient_dashboard.jsp
            ├── doctor_dashboard.jsp
            ├── css/
            │   └── style.css
            └── WEB-INF/
                └── web.xml
```

---

## Prerequisites

- **JDK**: Java 17 or newer (`maven.compiler.source/target` = `17`)
- **Apache Maven**: 3.8+ (or IntelliJ IDEA / Eclipse with Maven support)
- **Apache Tomcat**: 10.1 or 11 (`jakarta.servlet-api` 6.0.0)
- **MySQL**: MySQL Server 8.0+ (with `mysql-connector-j` 8.4.0 managed by `pom.xml`)

---

## Step-by-Step Local Setup & Deployment

### 1. Database Setup (MySQL)

1. Start your MySQL Server (default port `3306`).
2. Run the schema and seed script from the repository root:

```bash
mysql -u root -p < database/schema.sql
```

This creates `health_consultation_db` with 4 relational tables:
1. `users (user_id, name, email, password, role)`
2. `doctors (doctor_id, user_id, specialization, fees)`
3. `appointments (appointment_id, patient_id, doctor_id, appointment_date, status, problem_description)`
4. `prescriptions (prescription_id, appointment_id, medicines, notes)`

> **Upgrading an older database without dropping data?** Run:
> ```sql
> USE health_consultation_db;
> ALTER TABLE appointments ADD COLUMN problem_description TEXT NOT NULL AFTER status;
> ```

#### Demo Seed Accounts (Password: `password123`)

| Role    | Name            | Email               | Specialization   |
|---------|-----------------|---------------------|------------------|
| Patient | Alice Johnson   | `alice@patient.com` | —                |
| Patient | Bob Williams    | `bob@patient.com`   | —                |
| Doctor  | Dr. Sarah Patel | `sarah@clinic.com`  | Cardiology       |
| Doctor  | Dr. James Chen  | `james@clinic.com`  | Dermatology      |
| Doctor  | Dr. Elena Rossi | `elena@clinic.com`  | Pediatrics       |
| Doctor  | Dr. Marcus Reid | `marcus@clinic.com` | General Medicine |

### 2. Configure Database Credentials

`DBConnection.java` reads `HEALTH_DB_URL`, `HEALTH_DB_USER`, and `HEALTH_DB_PASSWORD` from environment variables and falls back to its `DEFAULT_*` constants.

Before running locally (or before pushing to a public repository, make sure no personal password is left hardcoded in `DBConnection.java`), configure your environment variables:

```powershell
# PowerShell (Windows)
$env:HEALTH_DB_URL = "jdbc:mysql://localhost:3306/health_consultation_db?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC"
$env:HEALTH_DB_USER = "root"
$env:HEALTH_DB_PASSWORD = "your_mysql_password"
```

```bash
# Bash (Linux / macOS)
export HEALTH_DB_URL="jdbc:mysql://localhost:3306/health_consultation_db?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC"
export HEALTH_DB_USER="root"
export HEALTH_DB_PASSWORD="your_mysql_password"
```

### 3. Build & Deploy the WAR on Apache Tomcat

1. Build the WAR package using Maven:
   ```bash
   mvn clean package
   ```
   This produces `target/online-health-consultation.war` (bundling `mysql-connector-j-8.4.0.jar` in `WEB-INF/lib/`).
2. Copy `target/online-health-consultation.war` to `<TOMCAT_HOME>/webapps/`.
3. Start Tomcat (`<TOMCAT_HOME>/bin/startup.bat` on Windows or `startup.sh` on Linux/macOS).
4. Access the application in your browser at:
   `http://localhost:8080/online-health-consultation/`

> **IntelliJ IDEA / Eclipse**: Import as a Maven project and attach an **Apache Tomcat 10.1 / 11** Server Run Configuration deploying the `online-health-consultation:war exploded` artifact.

---

## Code Quality & Modular Architecture

- **Layered MVC + DAO Design**: Strict separation between domain models (`com.health.model`), JDBC persistence (`com.health.dao`), HTTP controllers (`com.health.servlet`), and JSP presentation (`src/main/webapp`).
- **SQL Injection Prevention**: Every database operation uses `PreparedStatement` with bound parameters and `try-with-resources` cleanup.
- **Transactional Integrity**: `UserDAO.registerDoctor(...)` and `PrescriptionDAO.saveOrUpdatePrescription(...)` execute multi-table writes inside explicit JDBC transactions with `commit()` / `rollback()`.
- **Security & Session Hygiene**:
  - Passwords are hashed with **SHA-256** before storage and comparison.
  - `LoginServlet` invalidates any prior session on login to prevent session fixation and enforces a 30-minute timeout.
  - Every dashboard and mutation servlet verifies both authentication and role ownership (`patient_id` or `doctor_id`).
  - JSP pages sanitize dynamic values with an HTML-escape helper (`esc(...)`) to prevent XSS, and servlets follow the **Post-Redirect-Get (PRG)** pattern.

---

## Team Contributions (4 Members)

> **Action Required Before Submission:** Replace the placeholder names and GitHub handles below with your actual team members' details.

| Member | Role & Focus Area | Key Modules / Contributions |
|--------|-------------------|-----------------------------|
| **[Member 1 Name]** (`@handle1`) | **Backend / DAO & Database Design** | Designed `database/schema.sql`, `DBConnection.java`, `UserDAO.java`, `DoctorDAO.java`, `AppointmentDAO.java`, `PrescriptionDAO.java`, and transactional JDBC logic. |
| **[Member 2 Name]** (`@handle2`) | **Servlets, Authentication & Business Logic** | Implemented `RegisterServlet.java`, `LoginServlet.java`, `BookAppointmentServlet.java`, `UpdateAppointmentServlet.java`, `PrescriptionServlet.java`, role guards, and slot-conflict validation. |
| **[Member 3 Name]** (`@handle3`) | **Frontend JSP, UI/UX & Responsive Design** | Built `index.jsp`, `register.jsp`, `login.jsp`, `patient_dashboard.jsp`, `doctor_dashboard.jsp`, `css/style.css`, Bootstrap modals, search/specialization filters, and status badges. |
| **[Member 4 Name]** (`@handle4`) | **Documentation, Presentation & QA Testing** | Created `README.md`, `.gitignore`, Maven/Tomcat verification, end-to-end test cases (booking, symptoms, approvals, prescriptions), and Review 2 presentation slides. |

---

## Review 2 Submission Note

- **Submitted Artifacts**: Public/accessible **GitHub Repository Link** + **Presentation File (PPT / PDF)** uploaded via the Review 2 submission form.
- **Important**: Do **not** submit a `localhost` URL as a live link—the repository includes full SQL setup and WAR deployment instructions so reviewers can inspect the code and run it locally on Apache Tomcat.
