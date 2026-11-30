package com.caresync;

import com.caresync.dao.DoctorDAO;
import com.caresync.dao.PatientDAO;
import com.caresync.exception.AppointmentConflictException;
import com.caresync.exception.ValidationException;
import com.caresync.model.Appointment;
import com.caresync.model.Doctor;
import com.caresync.model.Patient;
import com.caresync.service.AppointmentService;
import org.junit.jupiter.api.Test;

import java.sql.Date;
import java.sql.Time;
import java.time.LocalDate;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;

public class AppointmentServiceTest {

    private final AppointmentService appointmentService = new AppointmentService();
    private final DoctorDAO doctorDAO = new DoctorDAO();
    private final PatientDAO patientDAO = new PatientDAO();

    @Test
    public void testBookingConflictPrevention() throws Exception {
        List<Doctor> doctors = doctorDAO.getAll();
        List<Patient> patients = patientDAO.getAll();
        assertFalse(doctors.isEmpty());
        assertFalse(patients.isEmpty());

        Doctor doctor = doctors.get(0);
        Patient patient1 = patients.get(0);
        Patient patient2 = patients.size() > 1 ? patients.get(1) : patients.get(0);

        // Date in future (e.g. 15 days ahead)
        Date testDate = Date.valueOf(LocalDate.now().plusDays(15));
        Time start = Time.valueOf("11:00:00");
        Time end = Time.valueOf("11:30:00");

        // First booking should succeed
        Appointment appt1 = appointmentService.bookAppointment(
                patient1.getPatientId(), doctor.getDoctorId(), testDate, start, end, "Unit Test Consultation 1"
        );
        assertNotNull(appt1);
        assertEquals("PENDING", appt1.getStatus());

        // Second overlapping booking for the same doctor and time slot MUST fail with AppointmentConflictException!
        assertThrows(AppointmentConflictException.class, () -> {
            appointmentService.bookAppointment(
                    patient2.getPatientId(), doctor.getDoctorId(), testDate, start, end, "Unit Test Overlap Attempt"
            );
        });

        // Test Confirm and Complete status flow
        boolean confirmed = appointmentService.confirmAppointment(appt1.getAppointmentId(), doctor.getDoctorId());
        assertTrue(confirmed);

        boolean completed = appointmentService.completeAppointment(appt1.getAppointmentId(), doctor.getDoctorId());
        assertTrue(completed);
    }
}
