package com.caresync;

import com.caresync.dao.AppointmentDAO;
import com.caresync.dao.DoctorDAO;
import com.caresync.dao.PatientDAO;
import com.caresync.dao.UserDAO;
import com.caresync.model.Doctor;
import com.caresync.model.Patient;
import com.caresync.model.User;
import com.caresync.util.DBConnection;
import org.junit.jupiter.api.Test;

import java.sql.Connection;
import java.util.List;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.*;

public class DatabaseIntegrationTest {

    @Test
    public void testJDBCConnection() throws Exception {
        try (Connection conn = DBConnection.getConnection()) {
            assertNotNull(conn);
            assertFalse(conn.isClosed());
        }
    }

    @Test
    public void testUserAndRoleRetrieval() {
        UserDAO userDAO = new UserDAO();
        User admin = userDAO.findByEmail("admin@caresync.com");
        assertNotNull(admin, "Admin demo account should exist");
        assertEquals("ADMIN", admin.getRole());

        DoctorDAO doctorDAO = new DoctorDAO();
        List<Doctor> doctors = doctorDAO.getAll();
        assertFalse(doctors.isEmpty(), "Demo doctors should exist in DB");
        assertTrue(doctors.size() >= 3, "At least 3 doctors expected");

        PatientDAO patientDAO = new PatientDAO();
        List<Patient> patients = patientDAO.getAll();
        assertFalse(patients.isEmpty(), "Demo patients should exist in DB");
        assertTrue(patients.size() >= 5, "At least 5 patients expected");
    }

    @Test
    public void testAppointmentStatisticsCollection() {
        AppointmentDAO appointmentDAO = new AppointmentDAO();
        Map<String, Integer> stats = appointmentDAO.getAppointmentStatistics();
        assertNotNull(stats);
        assertTrue(stats.containsKey("TOTAL"));
        assertTrue(stats.get("TOTAL") >= 1);
    }

    @Test
    public void testDBInitializer() {
        assertDoesNotThrow(() -> com.caresync.util.DBInitializer.initialize());
    }
}
