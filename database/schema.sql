-- =============================================================================
-- Online Health Consultation Platform - MySQL Database Schema & Seed Data
-- =============================================================================

CREATE DATABASE IF NOT EXISTS health_consultation_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE health_consultation_db;

-- Drop existing tables in reverse dependency order for clean re-runs
DROP TABLE IF EXISTS prescriptions;
DROP TABLE IF EXISTS appointments;
DROP TABLE IF EXISTS doctors;
DROP TABLE IF EXISTS users;

-- -----------------------------------------------------------------------------
-- 1. Users Table (Patients & Doctors)
-- -----------------------------------------------------------------------------
CREATE TABLE users (
    user_id  INT AUTO_INCREMENT PRIMARY KEY,
    name     VARCHAR(100) NOT NULL,
    email    VARCHAR(150) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    role     ENUM('PATIENT', 'DOCTOR') NOT NULL
) ENGINE=InnoDB;

-- -----------------------------------------------------------------------------
-- 2. Doctors Table (Professional profile linked to users)
-- -----------------------------------------------------------------------------
CREATE TABLE doctors (
    doctor_id      INT AUTO_INCREMENT PRIMARY KEY,
    user_id        INT NOT NULL UNIQUE,
    specialization VARCHAR(100) NOT NULL,
    fees           DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    CONSTRAINT fk_doctors_user
        FOREIGN KEY (user_id) REFERENCES users(user_id)
        ON DELETE CASCADE
) ENGINE=InnoDB;

-- -----------------------------------------------------------------------------
-- 3. Appointments Table
-- -----------------------------------------------------------------------------
CREATE TABLE appointments (
    appointment_id      INT AUTO_INCREMENT PRIMARY KEY,
    patient_id          INT NOT NULL,
    doctor_id           INT NOT NULL,
    appointment_date    DATETIME NOT NULL,
    status              ENUM('PENDING', 'APPROVED', 'COMPLETED', 'CANCELLED') NOT NULL DEFAULT 'PENDING',
    problem_description TEXT NOT NULL,
    CONSTRAINT fk_appointments_patient
        FOREIGN KEY (patient_id) REFERENCES users(user_id)
        ON DELETE CASCADE,
    CONSTRAINT fk_appointments_doctor
        FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id)
        ON DELETE CASCADE
) ENGINE=InnoDB;

-- If upgrading an existing database created before `problem_description` was added:
-- ALTER TABLE appointments ADD COLUMN problem_description TEXT NOT NULL AFTER status;

-- -----------------------------------------------------------------------------
-- 4. Prescriptions Table
-- -----------------------------------------------------------------------------
CREATE TABLE prescriptions (
    prescription_id INT AUTO_INCREMENT PRIMARY KEY,
    appointment_id  INT NOT NULL UNIQUE,
    medicines       TEXT NOT NULL,
    notes           TEXT,
    CONSTRAINT fk_prescriptions_appointment
        FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id)
        ON DELETE CASCADE
) ENGINE=InnoDB;

-- -----------------------------------------------------------------------------
-- Seed Data (Demo accounts use password: "password123" hashed with SHA-256)
-- SHA-256("password123") = ef92b778bafe771e89245b89ecbc08a44a4e166c06659911881f383d4473e94f
-- -----------------------------------------------------------------------------
INSERT INTO users (name, email, password, role) VALUES
    ('Alice Johnson',   'alice@patient.com', 'ef92b778bafe771e89245b89ecbc08a44a4e166c06659911881f383d4473e94f', 'PATIENT'),
    ('Bob Williams',    'bob@patient.com',   'ef92b778bafe771e89245b89ecbc08a44a4e166c06659911881f383d4473e94f', 'PATIENT'),
    ('Dr. Sarah Patel', 'sarah@clinic.com',  'ef92b778bafe771e89245b89ecbc08a44a4e166c06659911881f383d4473e94f', 'DOCTOR'),
    ('Dr. James Chen',  'james@clinic.com',  'ef92b778bafe771e89245b89ecbc08a44a4e166c06659911881f383d4473e94f', 'DOCTOR'),
    ('Dr. Elena Rossi', 'elena@clinic.com',  'ef92b778bafe771e89245b89ecbc08a44a4e166c06659911881f383d4473e94f', 'DOCTOR'),
    ('Dr. Marcus Reid', 'marcus@clinic.com', 'ef92b778bafe771e89245b89ecbc08a44a4e166c06659911881f383d4473e94f', 'DOCTOR');

INSERT INTO doctors (user_id, specialization, fees) VALUES
    (3, 'Cardiology',       120.00),
    (4, 'Dermatology',       85.00),
    (5, 'Pediatrics',        95.00),
    (6, 'General Medicine',  65.00);

INSERT INTO appointments (patient_id, doctor_id, appointment_date, status, problem_description) VALUES
    (1, 1, '2026-12-10 10:30:00', 'COMPLETED', 'Mild chest tightness after brisk walking and elevated cholesterol in recent lab test.'),
    (1, 2, '2026-12-15 14:00:00', 'APPROVED',  'Persistent dry skin rash on forearms for the past two weeks.'),
    (2, 1, '2026-12-16 11:00:00', 'PENDING',   'Routine blood pressure check-up and palpitations during exercise.');

INSERT INTO prescriptions (appointment_id, medicines, notes) VALUES
    (1, 'Atorvastatin 10mg (1 tab nightly), Aspirin 75mg (1 tab after breakfast)',
        'Maintain a low-sodium diet, walk 30 minutes daily, and follow up in 4 weeks with a lipid panel.');
