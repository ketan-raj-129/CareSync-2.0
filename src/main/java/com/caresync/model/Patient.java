package com.caresync.model;

import java.sql.Date;
import java.sql.Timestamp;

/**
 * Patient model representing a registered patient.
 * Demonstrates Inheritance from User and Polymorphism.
 */
public class Patient extends User {
    private static final long serialVersionUID = 1L;

    private int patientId;
    private Date dateOfBirth;
    private String gender;
    private String address;
    private String bloodGroup;

    public Patient() {
        super();
        setRole("PATIENT");
    }

    public Patient(int userId, String fullName, String email, String password, String phone, String status, Timestamp createdAt,
                   int patientId, Date dateOfBirth, String gender, String address, String bloodGroup) {
        super(userId, fullName, email, password, phone, "PATIENT", status, createdAt);
        this.patientId = patientId;
        this.dateOfBirth = dateOfBirth;
        this.gender = gender;
        this.address = address;
        this.bloodGroup = bloodGroup;
    }

    @Override
    public String getDashboardUrl() {
        return "patient/dashboard";
    }

    @Override
    public String getRoleBadgeClass() {
        return "badge bg-success";
    }

    public int getPatientId() {
        return patientId;
    }

    public void setPatientId(int patientId) {
        this.patientId = patientId;
    }

    public Date getDateOfBirth() {
        return dateOfBirth;
    }

    public void setDateOfBirth(Date dateOfBirth) {
        this.dateOfBirth = dateOfBirth;
    }

    public String getGender() {
        return gender;
    }

    public void setGender(String gender) {
        this.gender = gender;
    }

    public String getAddress() {
        return address;
    }

    public void setAddress(String address) {
        this.address = address;
    }

    public String getBloodGroup() {
        return bloodGroup;
    }

    public void setBloodGroup(String bloodGroup) {
        this.bloodGroup = bloodGroup;
    }
}
