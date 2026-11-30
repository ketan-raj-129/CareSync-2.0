package com.caresync.model;

import java.sql.Timestamp;

public class Pharmacist extends User {
    private static final long serialVersionUID = 1L;

    public Pharmacist() {
        super();
        setRole("PHARMACIST");
    }

    public Pharmacist(int userId, String fullName, String email, String password, String phone, String status, Timestamp createdAt) {
        super(userId, fullName, email, password, phone, "PHARMACIST", status, createdAt);
    }

    @Override
    public String getDashboardUrl() {
        return "pharmacy/dashboard";
    }

    @Override
    public String getRoleBadgeClass() {
        return "badge bg-warning text-dark";
    }
}
