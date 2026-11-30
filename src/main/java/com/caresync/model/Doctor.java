package com.caresync.model;

import java.math.BigDecimal;
import java.sql.Timestamp;

/**
 * Doctor model representing a healthcare practitioner.
 * Demonstrates Inheritance from User and Polymorphism.
 */
public class Doctor extends User {
    private static final long serialVersionUID = 1L;

    private int doctorId;
    private String specialization;
    private String qualification;
    private int experienceYears;
    private BigDecimal consultationFee;
    private String bio;

    public Doctor() {
        super();
        setRole("DOCTOR");
    }

    public Doctor(int userId, String fullName, String email, String password, String phone, String status, Timestamp createdAt,
                  int doctorId, String specialization, String qualification, int experienceYears, BigDecimal consultationFee, String bio) {
        super(userId, fullName, email, password, phone, "DOCTOR", status, createdAt);
        this.doctorId = doctorId;
        this.specialization = specialization;
        this.qualification = qualification;
        this.experienceYears = experienceYears;
        this.consultationFee = consultationFee;
        this.bio = bio;
    }

    @Override
    public String getDashboardUrl() {
        return "doctor/dashboard";
    }

    @Override
    public String getRoleBadgeClass() {
        return "badge bg-info text-dark";
    }

    public int getDoctorId() {
        return doctorId;
    }

    public void setDoctorId(int doctorId) {
        this.doctorId = doctorId;
    }

    public String getSpecialization() {
        return specialization;
    }

    public void setSpecialization(String specialization) {
        this.specialization = specialization;
    }

    public String getQualification() {
        return qualification;
    }

    public void setQualification(String qualification) {
        this.qualification = qualification;
    }

    public int getExperienceYears() {
        return experienceYears;
    }

    public void setExperienceYears(int experienceYears) {
        this.experienceYears = experienceYears;
    }

    public BigDecimal getConsultationFee() {
        return consultationFee;
    }

    public void setConsultationFee(BigDecimal consultationFee) {
        this.consultationFee = consultationFee;
    }

    public String getBio() {
        return bio;
    }

    public void setBio(String bio) {
        this.bio = bio;
    }
}
