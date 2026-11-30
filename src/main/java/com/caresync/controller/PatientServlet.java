package com.caresync.controller;

import com.caresync.dao.AppointmentDAO;
import com.caresync.dao.BillingDAO;
import com.caresync.dao.DoctorAvailabilityDAO;
import com.caresync.dao.DoctorDAO;
import com.caresync.dao.LabDAO;
import com.caresync.dao.MedicalRecordDAO;
import com.caresync.dao.PatientDAO;
import com.caresync.exception.AppointmentConflictException;
import com.caresync.exception.ValidationException;
import com.caresync.model.Appointment;
import com.caresync.model.Doctor;
import com.caresync.model.DoctorAvailability;
import com.caresync.model.Invoice;
import com.caresync.model.LabOrder;
import com.caresync.model.MedicalRecord;
import com.caresync.model.Patient;
import com.caresync.model.User;
import com.caresync.service.AppointmentService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.Date;
import java.sql.Time;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

/**
 * Controller for Patient operations.
 */
@WebServlet("/patient/*")
public class PatientServlet extends HttpServlet {

    private final PatientDAO patientDAO = new PatientDAO();
    private final DoctorDAO doctorDAO = new DoctorDAO();
    private final AppointmentDAO appointmentDAO = new AppointmentDAO();
    private final AppointmentService appointmentService = new AppointmentService();
    private final DoctorAvailabilityDAO availabilityDAO = new DoctorAvailabilityDAO();
    private final MedicalRecordDAO medicalRecordDAO = new MedicalRecordDAO();
    private final LabDAO labDAO = new LabDAO();
    private final BillingDAO billingDAO = new BillingDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        Patient patient = getPatientFromSession(req);
        if (patient == null) {
            resp.sendRedirect(req.getContextPath() + "/login?error=Patient+profile+not+found");
            return;
        }

        String path = req.getPathInfo();
        if (path == null || path.equals("/") || path.equals("/dashboard")) {
            showDashboard(req, resp, patient);
        } else if (path.equals("/doctors")) {
            showDoctors(req, resp);
        } else if (path.equals("/book")) {
            showBookAppointment(req, resp);
        } else if (path.equals("/appointments")) {
            showAppointments(req, resp, patient);
        } else if (path.equals("/records")) {
            showRecords(req, resp, patient);
        } else if (path.equals("/lab-reports")) {
            showLabReports(req, resp, patient);
        } else if (path.equals("/invoices")) {
            showInvoices(req, resp, patient);
        } else if (path.equals("/profile")) {
            showProfile(req, resp, patient);
        } else {
            resp.sendRedirect(req.getContextPath() + "/patient/dashboard");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        Patient patient = getPatientFromSession(req);
        if (patient == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String path = req.getPathInfo();
        if ("/book".equals(path)) {
            handleBookAppointment(req, resp, patient);
        } else if ("/cancel-appointment".equals(path)) {
            handleCancelAppointment(req, resp, patient);
        } else if ("/profile".equals(path)) {
            handleUpdateProfile(req, resp, patient);
        } else {
            resp.sendRedirect(req.getContextPath() + "/patient/dashboard");
        }
    }

    private void showDashboard(HttpServletRequest req, HttpServletResponse resp, Patient patient) throws ServletException, IOException {
        List<Appointment> allAppts = appointmentDAO.getByPatientId(patient.getPatientId());
        List<MedicalRecord> records = medicalRecordDAO.getByPatientId(patient.getPatientId());

        LocalDate today = LocalDate.now();
        List<Appointment> upcoming = new ArrayList<>();
        List<Appointment> past = new ArrayList<>();

        for (Appointment a : allAppts) {
            if (a.getAppointmentDate() != null && !a.getAppointmentDate().toLocalDate().isBefore(today)
                && !"CANCELLED".equalsIgnoreCase(a.getStatus()) && !"COMPLETED".equalsIgnoreCase(a.getStatus())) {
                upcoming.add(a);
            } else {
                past.add(a);
            }
        }

        req.setAttribute("patient", patient);
        req.setAttribute("upcomingAppointments", upcoming);
        req.setAttribute("pastAppointments", past);
        req.setAttribute("records", records);
        req.getRequestDispatcher("/WEB-INF/views/patient/dashboard.jsp").forward(req, resp);
    }

    private void showDoctors(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        List<Doctor> doctors = doctorDAO.getActiveDoctors();
        List<String> specializations = doctorDAO.getAllSpecializations();

        req.setAttribute("doctors", doctors);
        req.setAttribute("specializations", specializations);
        req.getRequestDispatcher("/WEB-INF/views/patient/doctors.jsp").forward(req, resp);
    }

    private void showBookAppointment(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        List<Doctor> doctors = doctorDAO.getActiveDoctors();
        String docIdStr = req.getParameter("doctorId");
        Doctor selectedDoctor = null;
        List<DoctorAvailability> slots = new ArrayList<>();

        if (docIdStr != null && !docIdStr.isEmpty()) {
            try {
                int docId = Integer.parseInt(docIdStr);
                selectedDoctor = doctorDAO.getById(docId);
                slots = availabilityDAO.getAllSlotsForDoctor(docId);
            } catch (NumberFormatException ignored) {}
        }

        req.setAttribute("doctors", doctors);
        req.setAttribute("selectedDoctor", selectedDoctor);
        req.setAttribute("slots", slots);
        req.getRequestDispatcher("/WEB-INF/views/patient/book.jsp").forward(req, resp);
    }

    private void showAppointments(HttpServletRequest req, HttpServletResponse resp, Patient patient) throws ServletException, IOException {
        List<Appointment> appointments = appointmentDAO.getByPatientId(patient.getPatientId());
        req.setAttribute("appointments", appointments);
        req.setAttribute("patient", patient);
        req.getRequestDispatcher("/WEB-INF/views/patient/appointments.jsp").forward(req, resp);
    }

    private void showRecords(HttpServletRequest req, HttpServletResponse resp, Patient patient) throws ServletException, IOException {
        List<MedicalRecord> records = medicalRecordDAO.getByPatientId(patient.getPatientId());
        req.setAttribute("records", records);
        req.setAttribute("patient", patient);
        req.getRequestDispatcher("/WEB-INF/views/patient/records.jsp").forward(req, resp);
    }

    private void showLabReports(HttpServletRequest req, HttpServletResponse resp, Patient patient) throws ServletException, IOException {
        List<LabOrder> orders = labDAO.getOrdersByPatient(patient.getPatientId());
        req.setAttribute("orders", orders);
        req.setAttribute("patient", patient);
        req.getRequestDispatcher("/WEB-INF/views/patient/lab_reports.jsp").forward(req, resp);
    }

    private void showInvoices(HttpServletRequest req, HttpServletResponse resp, Patient patient) throws ServletException, IOException {
        List<Invoice> invoices = billingDAO.getInvoicesByPatient(patient.getPatientId());
        req.setAttribute("invoices", invoices);
        req.setAttribute("patient", patient);
        req.getRequestDispatcher("/WEB-INF/views/patient/invoices.jsp").forward(req, resp);
    }

    private void showProfile(HttpServletRequest req, HttpServletResponse resp, Patient patient) throws ServletException, IOException {
        Patient freshPatient = patientDAO.getById(patient.getPatientId());
        req.setAttribute("patient", freshPatient != null ? freshPatient : patient);
        req.getRequestDispatcher("/WEB-INF/views/patient/profile.jsp").forward(req, resp);
    }

    private void handleBookAppointment(HttpServletRequest req, HttpServletResponse resp, Patient patient) throws IOException {
        try {
            int doctorId = Integer.parseInt(req.getParameter("doctorId"));
            Date date = Date.valueOf(req.getParameter("appointmentDate"));
            Time startTime = Time.valueOf(req.getParameter("startTime") + ":00");
            Time endTime = Time.valueOf(req.getParameter("endTime") + ":00");
            String reason = req.getParameter("reason");

            appointmentService.bookAppointment(patient.getPatientId(), doctorId, date, startTime, endTime, reason);
            resp.sendRedirect(req.getContextPath() + "/patient/appointments?success=Appointment+booked+successfully!+Pending+confirmation.");
        } catch (AppointmentConflictException ace) {
            resp.sendRedirect(req.getContextPath() + "/patient/book?doctorId=" + req.getParameter("doctorId") + "&error=" + ace.getMessage());
        } catch (ValidationException ve) {
            resp.sendRedirect(req.getContextPath() + "/patient/book?doctorId=" + req.getParameter("doctorId") + "&error=" + ve.getMessage());
        } catch (Exception e) {
            resp.sendRedirect(req.getContextPath() + "/patient/book?error=Invalid+appointment+details+entered.");
        }
    }

    private void handleCancelAppointment(HttpServletRequest req, HttpServletResponse resp, Patient patient) throws IOException {
        try {
            int apptId = Integer.parseInt(req.getParameter("appointmentId"));
            User user = (User) req.getSession().getAttribute("loggedUser");
            appointmentService.cancelAppointment(apptId, user.getUserId(), "PATIENT");
            resp.sendRedirect(req.getContextPath() + "/patient/appointments?success=Appointment+cancelled+successfully");
        } catch (ValidationException | NumberFormatException e) {
            resp.sendRedirect(req.getContextPath() + "/patient/appointments?error=" + e.getMessage());
        }
    }

    private void handleUpdateProfile(HttpServletRequest req, HttpServletResponse resp, Patient patient) throws IOException {
        try {
            String fullName = req.getParameter("fullName");
            String phone = req.getParameter("phone");
            String dobStr = req.getParameter("dob");
            String gender = req.getParameter("gender");
            String address = req.getParameter("address");
            String bloodGroup = req.getParameter("bloodGroup");

            Date dob = null;
            if (dobStr != null && !dobStr.trim().isEmpty()) {
                dob = Date.valueOf(dobStr.trim());
            }

            patient.setFullName(fullName);
            patient.setPhone(phone);
            patient.setDateOfBirth(dob);
            patient.setGender(gender);
            patient.setAddress(address);
            patient.setBloodGroup(bloodGroup);

            patientDAO.update(patient);

            // Update session attributes
            HttpSession session = req.getSession();
            User user = (User) session.getAttribute("loggedUser");
            if (user != null) {
                user.setFullName(fullName);
                user.setPhone(phone);
            }
            session.setAttribute("loggedPatient", patient);

            resp.sendRedirect(req.getContextPath() + "/patient/profile?success=Profile+updated+successfully");
        } catch (Exception e) {
            resp.sendRedirect(req.getContextPath() + "/patient/profile?error=Failed+to+update+profile");
        }
    }

    private Patient getPatientFromSession(HttpServletRequest req) {
        HttpSession session = req.getSession(false);
        if (session == null) return null;
        Patient pat = (Patient) session.getAttribute("loggedPatient");
        if (pat == null) {
            User user = (User) session.getAttribute("loggedUser");
            if (user != null && "PATIENT".equalsIgnoreCase(user.getRole())) {
                pat = patientDAO.getByUserId(user.getUserId());
                session.setAttribute("loggedPatient", pat);
            }
        }
        return pat;
    }
}
