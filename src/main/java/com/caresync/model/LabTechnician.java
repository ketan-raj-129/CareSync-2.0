package com.caresync.model;

import java.sql.Timestamp;

public class LabTechnician extends User {
    private static final long serialVersionUID = 1L;

    public LabTechnician() {
        super();
        setRole("LAB_TECHNICIAN");
    }

    public LabTechnician(int userId, String fullName, String email, String password, String phone, String status, Timestamp createdAt) {
        super(userId, fullName, email, password, phone, "LAB_TECHNICIAN", status, createdAt);
    }

    @Override
    public String getDashboardUrl() {
        return "laboratory/dashboard";
    }

    @Override
    public String getRoleBadgeClass() {
        return "badge bg-info text-dark";
    }
}
