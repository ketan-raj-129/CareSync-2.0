package com.caresync.model;

import java.sql.Timestamp;

/**
 * Admin model representing an administrator user.
 * Demonstrates Inheritance from User and Polymorphism.
 */
public class Admin extends User {
    private static final long serialVersionUID = 1L;

    public Admin() {
        super();
        setRole("ADMIN");
    }

    public Admin(int userId, String fullName, String email, String password, String phone, String status, Timestamp createdAt) {
        super(userId, fullName, email, password, phone, "ADMIN", status, createdAt);
    }

    @Override
    public String getDashboardUrl() {
        return "admin/dashboard";
    }

    @Override
    public String getRoleBadgeClass() {
        return "badge bg-danger";
    }
}
