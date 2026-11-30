package com.caresync.controller;

import com.caresync.dao.AppointmentDAO;
import com.caresync.dao.DoctorAvailabilityDAO;
import com.caresync.dao.DoctorDAO;
import com.caresync.dao.MedicalRecordDAO;
import com.caresync.dao.MedicineDAO;
import com.caresync.dao.LabDAO;
import com.caresync.dao.PrescriptionItemDAO;
import com.caresync.exception.ValidationException;
import com.caresync.model.Appointment;
import com.caresync.model.Doctor;
import com.caresync.model.DoctorAvailability;
import com.caresync.model.LabOrder;
import com.caresync.model.MedicalRecord;
import com.caresync.model.Medicine;
import com.caresync.model.PrescriptionItem;
import com.caresync.model.User;
import com.caresync.service.AppointmentService;
import com.caresync.service.LaboratoryService;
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
 * Controller for Doctor operations.
 */
@WebServlet("/doctor/*")
public class DoctorServlet extends HttpServlet {

    private final DoctorDAO doctorDAO = new DoctorDAO();
    private final AppointmentDAO appointmentDAO = new AppointmentDAO();
    private final AppointmentService appointmentService = new AppointmentService();
    private final DoctorAvailabilityDAO availabilityDAO = new DoctorAvailabilityDAO();
    private final MedicalRecordDAO medicalRecordDAO = new MedicalRecordDAO();
    private final MedicineDAO medicineDAO = new MedicineDAO();
    private final LabDAO labDAO = new LabDAO();
    private final PrescriptionItemDAO prescriptionItemDAO = new PrescriptionItemDAO();
    private final LaboratoryService laboratoryService = new LaboratoryService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        Doctor doctor = getDoctorFromSession(req);
        if (doctor == null) {
            resp.sendRedirect(req.getContextPath() + "/login?error=Doctor+profile+not+found");
            return;
        }

        String path = req.getPathInfo();
        if (path == null || path.equals("/") || path.equals("/dashboard")) {
            showDashboard(req, resp, doctor);
        } else if (path.equals("/appointments")) {
            showAppointments(req, resp, doctor);
        } else if (path.equals("/availability")) {
            showAvailability(req, resp, doctor);
        } else if (path.equals("/records")) {
            showRecords(req, resp, doctor);
        } else if (path.equals("/lab-orders")) {
            showLabOrders(req, resp, doctor);
        } else {
            resp.sendRedirect(req.getContextPath() + "/doctor/dashboard");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        Doctor doctor = getDoctorFromSession(req);
        if (doctor == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String path = req.getPathInfo();
        if ("/confirm-appointment".equals(path)) {
            handleConfirm(req, resp, doctor);
        } else if ("/complete-appointment".equals(path)) {
            handleComplete(req, resp, doctor);
        } else if ("/cancel-appointment".equals(path)) {
            handleCancel(req, resp, doctor);
        } else if ("/add-slot".equals(path)) {
            handleAddSlot(req, resp, doctor);
        } else if ("/remove-slot".equals(path)) {
            handleRemoveSlot(req, resp, doctor);
        } else if ("/add-record".equals(path)) {
            handleAddRecord(req, resp, doctor);
        } else if ("/order-lab".equals(path)) {
            handleOrderLab(req, resp, doctor);
        } else {
            resp.sendRedirect(req.getContextPath() + "/doctor/dashboard");
        }
    }

    private void showDashboard(HttpServletRequest req, HttpServletResponse resp, Doctor doctor) throws ServletException, IOException {
        List<Appointment> allAppts = appointmentDAO.getByDoctorId(doctor.getDoctorId());

        LocalDate today = LocalDate.now();
        List<Appointment> todayAppts = new ArrayList<>();
        int pendingCount = 0;
        int completedCount = 0;

        for (Appointment a : allAppts) {
            if ("PENDING".equalsIgnoreCase(a.getStatus())) pendingCount++;
            if ("COMPLETED".equalsIgnoreCase(a.getStatus())) completedCount++;
            if (a.getAppointmentDate() != null && a.getAppointmentDate().toLocalDate().isEqual(today)) {
                todayAppts.add(a);
            }
        }

        req.setAttribute("doctor", doctor);
        req.setAttribute("todayAppointments", todayAppts);
        req.setAttribute("totalAppointments", allAppts.size());
        req.setAttribute("pendingCount", pendingCount);
        req.setAttribute("completedCount", completedCount);

        req.getRequestDispatcher("/WEB-INF/views/doctor/dashboard.jsp").forward(req, resp);
    }

    private void showAppointments(HttpServletRequest req, HttpServletResponse resp, Doctor doctor) throws ServletException, IOException {
        List<Appointment> appointments = appointmentDAO.getByDoctorId(doctor.getDoctorId());
        req.setAttribute("appointments", appointments);
        req.setAttribute("doctor", doctor);
        req.getRequestDispatcher("/WEB-INF/views/doctor/appointments.jsp").forward(req, resp);
    }

    private void showAvailability(HttpServletRequest req, HttpServletResponse resp, Doctor doctor) throws ServletException, IOException {
        List<DoctorAvailability> slots = availabilityDAO.getAllSlotsForDoctor(doctor.getDoctorId());
        req.setAttribute("slots", slots);
        req.setAttribute("doctor", doctor);
        req.getRequestDispatcher("/WEB-INF/views/doctor/availability.jsp").forward(req, resp);
    }

    private void showRecords(HttpServletRequest req, HttpServletResponse resp, Doctor doctor) throws ServletException, IOException {
        List<MedicalRecord> records = medicalRecordDAO.getByDoctorId(doctor.getDoctorId());
        List<Appointment> completedAppts = new ArrayList<>();
        for (Appointment a : appointmentDAO.getByDoctorId(doctor.getDoctorId())) {
            if ("COMPLETED".equalsIgnoreCase(a.getStatus())) {
                completedAppts.add(a);
            }
        }

        req.setAttribute("records", records);
        req.setAttribute("completedAppointments", completedAppts);
        req.setAttribute("doctor", doctor);
        req.setAttribute("availableMedicines", medicineDAO.getAll());
        req.setAttribute("catalogLabTests", labDAO.getAllActiveTests());
        req.getRequestDispatcher("/WEB-INF/views/doctor/records.jsp").forward(req, resp);
    }

    private void showLabOrders(HttpServletRequest req, HttpServletResponse resp, Doctor doctor) throws ServletException, IOException {
        List<LabOrder> orders = laboratoryService.getOrdersByDoctor(doctor.getDoctorId());
        req.setAttribute("orders", orders);
        req.setAttribute("catalogLabTests", labDAO.getAllActiveTests());
        req.getRequestDispatcher("/WEB-INF/views/doctor/lab_orders.jsp").forward(req, resp);
    }

    private void handleOrderLab(HttpServletRequest req, HttpServletResponse resp, Doctor doctor) throws IOException {
        try {
            int patientId = Integer.parseInt(req.getParameter("patientId"));
            int testId = Integer.parseInt(req.getParameter("testId"));
            String apptIdStr = req.getParameter("appointmentId");
            Integer apptId = (apptIdStr != null && !apptIdStr.isEmpty()) ? Integer.parseInt(apptIdStr) : null;

            LabOrder order = new LabOrder();
            order.setPatientId(patientId);
            order.setDoctorId(doctor.getDoctorId());
            order.setTestId(testId);
            order.setAppointmentId(apptId);
            order.setStatus("ORDERED");

            User user = (User) req.getSession().getAttribute("loggedUser");
            laboratoryService.orderTest(order, user.getUserId(), req.getRemoteAddr());

            resp.sendRedirect(req.getContextPath() + "/doctor/lab-orders?success=Lab+test+ordered+successfully");
        } catch (Exception e) {
            resp.sendRedirect(req.getContextPath() + "/doctor/lab-orders?error=Failed+to+order+lab+test");
        }
    }

    private void handleConfirm(HttpServletRequest req, HttpServletResponse resp, Doctor doctor) throws IOException {
        try {
            int apptId = Integer.parseInt(req.getParameter("appointmentId"));
            appointmentService.confirmAppointment(apptId, doctor.getDoctorId());
            resp.sendRedirect(req.getContextPath() + "/doctor/appointments?success=Appointment+confirmed");
        } catch (ValidationException | NumberFormatException e) {
            resp.sendRedirect(req.getContextPath() + "/doctor/appointments?error=" + e.getMessage());
        }
    }

    private void handleComplete(HttpServletRequest req, HttpServletResponse resp, Doctor doctor) throws IOException {
        try {
            int apptId = Integer.parseInt(req.getParameter("appointmentId"));
            appointmentService.completeAppointment(apptId, doctor.getDoctorId());
            resp.sendRedirect(req.getContextPath() + "/doctor/appointments?success=Appointment+marked+as+completed");
        } catch (ValidationException | NumberFormatException e) {
            resp.sendRedirect(req.getContextPath() + "/doctor/appointments?error=" + e.getMessage());
        }
    }

    private void handleCancel(HttpServletRequest req, HttpServletResponse resp, Doctor doctor) throws IOException {
        try {
            int apptId = Integer.parseInt(req.getParameter("appointmentId"));
            User user = (User) req.getSession().getAttribute("loggedUser");
            appointmentService.cancelAppointment(apptId, user.getUserId(), "DOCTOR");
            resp.sendRedirect(req.getContextPath() + "/doctor/appointments?success=Appointment+cancelled");
        } catch (ValidationException | NumberFormatException e) {
            resp.sendRedirect(req.getContextPath() + "/doctor/appointments?error=" + e.getMessage());
        }
    }

    private void handleAddSlot(HttpServletRequest req, HttpServletResponse resp, Doctor doctor) throws IOException {
        try {
            Date date = Date.valueOf(req.getParameter("availableDate"));
            Time start = Time.valueOf(req.getParameter("startTime") + ":00");
            Time end = Time.valueOf(req.getParameter("endTime") + ":00");

            DoctorAvailability slot = new DoctorAvailability();
            slot.setDoctorId(doctor.getDoctorId());
            slot.setAvailableDate(date);
            slot.setStartTime(start);
            slot.setEndTime(end);
            slot.setAvailable(true);

            availabilityDAO.addSlot(slot);
            resp.sendRedirect(req.getContextPath() + "/doctor/availability?success=Availability+slot+added");
        } catch (Exception e) {
            resp.sendRedirect(req.getContextPath() + "/doctor/availability?error=Invalid+slot+details");
        }
    }

    private void handleRemoveSlot(HttpServletRequest req, HttpServletResponse resp, Doctor doctor) throws IOException {
        try {
            int slotId = Integer.parseInt(req.getParameter("availabilityId"));
            availabilityDAO.removeSlot(slotId, doctor.getDoctorId());
            resp.sendRedirect(req.getContextPath() + "/doctor/availability?success=Slot+removed");
        } catch (Exception e) {
            resp.sendRedirect(req.getContextPath() + "/doctor/availability?error=Failed+to+remove+slot");
        }
    }

    private void handleAddRecord(HttpServletRequest req, HttpServletResponse resp, Doctor doctor) throws IOException {
        try {
            int patientId = Integer.parseInt(req.getParameter("patientId"));
            String apptIdStr = req.getParameter("appointmentId");
            Integer apptId = (apptIdStr != null && !apptIdStr.isEmpty()) ? Integer.parseInt(apptIdStr) : null;
            String diagnosis = req.getParameter("diagnosis");
            String prescription = req.getParameter("prescription");
            String notes = req.getParameter("notes");

            MedicalRecord record = new MedicalRecord();
            record.setPatientId(patientId);
            record.setDoctorId(doctor.getDoctorId());
            record.setAppointmentId(apptId);
            record.setDiagnosis(diagnosis);
            record.setPrescription(prescription);
            record.setNotes(notes);

            medicalRecordDAO.save(record);

            // If structured medicine is provided, save into prescription_items
            String medIdStr = req.getParameter("medicineId");
            if (medIdStr != null && !medIdStr.isEmpty()) {
                int medId = Integer.parseInt(medIdStr);
                Medicine med = medicineDAO.getById(medId);
                String dosage = req.getParameter("dosage");
                String freq = req.getParameter("frequency");
                String duration = req.getParameter("duration");
                String qtyStr = req.getParameter("quantity");
                int qty = (qtyStr != null && !qtyStr.isEmpty()) ? Integer.parseInt(qtyStr) : 1;

                PrescriptionItem pi = new PrescriptionItem();
                pi.setRecordId(record.getRecordId());
                pi.setMedicineId(medId);
                pi.setMedicineName(med != null ? med.getName() : "Prescription Medication");
                pi.setDosage(dosage != null && !dosage.isEmpty() ? dosage : "As directed");
                pi.setFrequency(freq != null && !freq.isEmpty() ? freq : "1-0-1");
                pi.setDuration(duration != null && !duration.isEmpty() ? duration : "5 days");
                pi.setInstructions(prescription != null ? prescription : "Take after meals");
                pi.setQuantity(qty);
                pi.setDispensed(false);

                prescriptionItemDAO.save(pi);
            }

            resp.sendRedirect(req.getContextPath() + "/doctor/records?success=Medical+record+added+successfully");
        } catch (Exception e) {
            resp.sendRedirect(req.getContextPath() + "/doctor/records?error=Failed+to+add+medical+record");
        }
    }

    private Doctor getDoctorFromSession(HttpServletRequest req) {
        HttpSession session = req.getSession(false);
        if (session == null) return null;
        Doctor doc = (Doctor) session.getAttribute("loggedDoctor");
        if (doc == null) {
            User user = (User) session.getAttribute("loggedUser");
            if (user != null && "DOCTOR".equalsIgnoreCase(user.getRole())) {
                doc = doctorDAO.getByUserId(user.getUserId());
                session.setAttribute("loggedDoctor", doc);
            }
        }
        return doc;
    }
}
