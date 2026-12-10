package com.health.model;

import java.io.Serializable;
import java.math.BigDecimal;

/**
 * Represents a doctor profile mapped to the `doctors` table,
 * including joined user details (name, email) for display.
 */
public class Doctor implements Serializable {
    private static final long serialVersionUID = 1L;

    private int doctorId;
    private int userId;
    private String specialization;
    private BigDecimal fees;

    // Joined fields from `users` table
    private String name;
    private String email;

    public Doctor() {
    }

    public Doctor(int userId, String specialization, BigDecimal fees) {
        this.userId = userId;
        this.specialization = specialization;
        this.fees = fees;
    }

    public Doctor(int doctorId, int userId, String specialization, BigDecimal fees, String name, String email) {
        this.doctorId = doctorId;
        this.userId = userId;
        this.specialization = specialization;
        this.fees = fees;
        this.name = name;
        this.email = email;
    }

    public int getDoctorId() {
        return doctorId;
    }

    public void setDoctorId(int doctorId) {
        this.doctorId = doctorId;
    }

    public int getUserId() {
        return userId;
    }

    public void setUserId(int userId) {
        this.userId = userId;
    }

    public String getSpecialization() {
        return specialization;
    }

    public void setSpecialization(String specialization) {
        this.specialization = specialization;
    }

    public BigDecimal getFees() {
        return fees;
    }

    public void setFees(BigDecimal fees) {
        this.fees = fees;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    @Override
    public String toString() {
        return "Doctor{" +
                "doctorId=" + doctorId +
                ", userId=" + userId +
                ", name='" + name + '\'' +
                ", specialization='" + specialization + '\'' +
                ", fees=" + fees +
                '}';
    }
}
