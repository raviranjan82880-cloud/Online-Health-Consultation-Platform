# Online Health Consultation System - Review 1

## 📌 Project Overview
A Java Web-Based application designed to streamline doctor-patient appointments, digital prescriptions, and user management. Developed as part of third-semester coursework.

## 🛠️ Tech Stack
* **Frontend:** HTML, CSS, Bootstrap, JSP
* **Backend:** Java Servlets
* **Database:** MySQL (JDBC)
* **Server:** Apache Tomcat

## 🗄️ Database Schema (`health_consultation_db`)
1. **users:** Stores user credentials and roles (Patient/Doctor/Admin).
   - `user_id` (PK), `name`, `email`, `password`, `role`
2. **doctors:** Stores professional doctor details.
   - `doctor_id` (PK), `user_id` (FK), `specialization`, `fees`
3. **appointments:** Manages patient-doctor booking slots.
   - `appointment_id` (PK), `patient_id` (FK), `doctor_id` (FK), `date`, `status`
4. **prescriptions:** Stores consultation notes and medicines.
   - `prescription_id` (PK), `appointment_id` (FK), `medicines`, `notes`

## 🚀 Project Structure & Architecture
* `src/main/java/com/health/dao` -> Database connection and CRUD operations (JDBC)
* `src/main/java/com/health/servlet` -> Request handlers and controllers
* `src/main/webapp` -> JSP pages and frontend UI design

## 👥 Team Members
* Aman Kumar
* Shalin Kumar Singh
* Mohit Kumar
* Ravi Ranjan
