package com.caresync.model;

import java.sql.Timestamp;

public class Receptionist extends User {
    private static final long serialVersionUID = 1L;

    public Receptionist() {
        super();
        setRole("RECEPTIONIST");
    }

    public Receptionist(int userId, String fullName, String email, String password, String phone, String status, Timestamp createdAt) {
        super(userId, fullName, email, password, phone, "RECEPTIONIST", status, createdAt);
    }

    @Override
    public String getDashboardUrl() {
        return "billing/dashboard";
    }

    @Override
    public String getRoleBadgeClass() {
        return "badge bg-secondary";
    }
}
