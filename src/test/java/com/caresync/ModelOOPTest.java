package com.caresync;

import com.caresync.model.Admin;
import com.caresync.model.Doctor;
import com.caresync.model.Patient;
import com.caresync.model.User;
import org.junit.jupiter.api.Test;

import java.math.BigDecimal;
import java.sql.Date;
import java.util.ArrayList;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;

/**
 * Validates OOP Requirements: Encapsulation, Inheritance, Polymorphism, Abstraction, Collections.
 */
public class ModelOOPTest {

    @Test
    public void testInheritanceAndPolymorphism() {
        // Polymorphic collection of Users
        List<User> users = new ArrayList<>();

        User admin = new Admin();
        admin.setFullName("Admin User");
        admin.setEmail("admin@caresync.com");

        Doctor doctor = new Doctor();
        doctor.setFullName("Dr. Gregory House");
        doctor.setEmail("house@caresync.com");
        doctor.setSpecialization("Diagnostic Medicine");
        doctor.setConsultationFee(BigDecimal.valueOf(150.00));

        Patient patient = new Patient();
        patient.setFullName("Jane Doe");
        patient.setEmail("jane@caresync.com");
        patient.setDateOfBirth(Date.valueOf("1995-05-15"));
        patient.setBloodGroup("O+");

        users.add(admin);
        users.add(doctor);
        users.add(patient);

        // Verify Inheritance
        for (User u : users) {
            assertNotNull(u.getFullName());
            assertNotNull(u.getEmail());
            assertNotNull(u.getRole());
        }

        // Verify Polymorphism via abstract method overrides
        assertEquals("admin/dashboard", admin.getDashboardUrl());
        assertEquals("doctor/dashboard", doctor.getDashboardUrl());
        assertEquals("patient/dashboard", patient.getDashboardUrl());

        assertTrue(admin.getRoleBadgeClass().contains("danger"));
        assertTrue(doctor.getRoleBadgeClass().contains("info"));
        assertTrue(patient.getRoleBadgeClass().contains("success"));

        // Verify Doctor-specific encapsulation
        assertEquals("Diagnostic Medicine", doctor.getSpecialization());
        assertEquals(BigDecimal.valueOf(150.00), doctor.getConsultationFee());

        // Verify Patient-specific encapsulation
        assertEquals("O+", patient.getBloodGroup());
        assertEquals("1995-05-15", patient.getDateOfBirth().toString());
    }
}
