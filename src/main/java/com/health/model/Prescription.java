package com.health.model;

import java.io.Serializable;

/**
 * Represents a medical prescription mapped to the `prescriptions` table.
 */
public class Prescription implements Serializable {
    private static final long serialVersionUID = 1L;

    private int prescriptionId;
    private int appointmentId;
    private String medicines;
    private String notes;

    public Prescription() {
    }

    public Prescription(int appointmentId, String medicines, String notes) {
        this.appointmentId = appointmentId;
        this.medicines = medicines;
        this.notes = notes;
    }

    public Prescription(int prescriptionId, int appointmentId, String medicines, String notes) {
        this.prescriptionId = prescriptionId;
        this.appointmentId = appointmentId;
        this.medicines = medicines;
        this.notes = notes;
    }

    public int getPrescriptionId() {
        return prescriptionId;
    }

    public void setPrescriptionId(int prescriptionId) {
        this.prescriptionId = prescriptionId;
    }

    public int getAppointmentId() {
        return appointmentId;
    }

    public void setAppointmentId(int appointmentId) {
        this.appointmentId = appointmentId;
    }

    public String getMedicines() {
        return medicines;
    }

    public void setMedicines(String medicines) {
        this.medicines = medicines;
    }

    public String getNotes() {
        return notes;
    }

    public void setNotes(String notes) {
        this.notes = notes;
    }

    @Override
    public String toString() {
        return "Prescription{" +
                "prescriptionId=" + prescriptionId +
                ", appointmentId=" + appointmentId +
                '}';
    }
}
