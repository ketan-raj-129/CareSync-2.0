package com.caresync.controller;

import com.caresync.dao.AppointmentDAO;
import com.caresync.dao.DoctorDAO;
import com.caresync.dao.FeedbackDAO;
import com.caresync.dao.PatientDAO;
import com.caresync.dao.UserDAO;
import com.caresync.exception.ValidationException;
import com.caresync.model.Appointment;
import com.caresync.model.AuditLog;
import com.caresync.model.Department;
import com.caresync.model.Doctor;
import com.caresync.model.Feedback;
import com.caresync.model.Patient;
import com.caresync.model.User;
import com.caresync.service.AdminService;
import com.caresync.service.AppointmentService;
import com.caresync.service.HospitalAdminService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Controller for Admin operations.
 */
@WebServlet("/admin/*")
public class AdminServlet extends HttpServlet {

    private final AdminService adminService = new AdminService();
    private final HospitalAdminService hospitalAdminService = new HospitalAdminService();
    private final AppointmentService appointmentService = new AppointmentService();
    private final AppointmentDAO appointmentDAO = new AppointmentDAO();
    private final DoctorDAO doctorDAO = new DoctorDAO();
    private final PatientDAO patientDAO = new PatientDAO();
    private final UserDAO userDAO = new UserDAO();
    private final FeedbackDAO feedbackDAO = new FeedbackDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getPathInfo();
        if (path == null || path.equals("/") || path.equals("/dashboard")) {
            showDashboard(req, resp);
        } else if (path.equals("/users")) {
            showUsers(req, resp);
        } else if (path.equals("/appointments")) {
            showAppointments(req, resp);
        } else if (path.equals("/departments")) {
            showDepartments(req, resp);
        } else if (path.equals("/audit-logs")) {
            showAuditLogs(req, resp);
        } else if (path.equals("/feedback")) {
            showFeedback(req, resp);
        } else if (path.equals("/settings")) {
            showSettings(req, resp);
        } else {
            resp.sendRedirect(req.getContextPath() + "/admin/dashboard");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getPathInfo();

        if ("/create-doctor".equals(path)) {
            handleCreateDoctor(req, resp);
        } else if ("/toggle-user".equals(path)) {
            handleToggleUser(req, resp);
        } else if ("/delete-user".equals(path)) {
            handleDeleteUser(req, resp);
        } else if ("/cancel-appointment".equals(path)) {
            handleCancelAppointment(req, resp);
        } else if ("/departments/save".equals(path)) {
            handleSaveDepartment(req, resp);
        } else if ("/feedback-toggle".equals(path)) {
            handleFeedbackToggle(req, resp);
        } else if ("/feedback-delete".equals(path)) {
            handleFeedbackDelete(req, resp);
        } else if ("/settings".equals(path)) {
            handleUpdateSettings(req, resp);
        } else {
            resp.sendRedirect(req.getContextPath() + "/admin/dashboard");
        }
    }

    private void showDashboard(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        Map<String, Object> stats = adminService.getDashboardStatistics();
        stats.putAll(hospitalAdminService.getHospitalStats());

        List<Appointment> recentAppointments = appointmentDAO.getAll();
        if (recentAppointments.size() > 6) {
            recentAppointments = recentAppointments.subList(0, 6);
        }

        req.setAttribute("stats", stats);
        req.setAttribute("recentAppointments", recentAppointments);
        req.getRequestDispatcher("/WEB-INF/views/admin/dashboard.jsp").forward(req, resp);
    }

    private void showUsers(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        List<User> users = adminService.getAllUsers();
        List<Doctor> doctors = doctorDAO.getAll();
        List<Patient> patients = patientDAO.getAll();

        req.setAttribute("users", users);
        req.setAttribute("doctors", doctors);
        req.setAttribute("patients", patients);
        req.getRequestDispatcher("/WEB-INF/views/admin/users.jsp").forward(req, resp);
    }

    private void showAppointments(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        List<Appointment> appointments = appointmentDAO.getAll();
        req.setAttribute("appointments", appointments);
        req.getRequestDispatcher("/WEB-INF/views/admin/appointments.jsp").forward(req, resp);
    }

    private void showSettings(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        Map<String, String> settings = adminService.getSystemSettings();
        req.setAttribute("settings", settings);
        req.getRequestDispatcher("/WEB-INF/views/admin/settings.jsp").forward(req, resp);
    }

    private void handleCreateDoctor(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String name = req.getParameter("fullName");
        String email = req.getParameter("email");
        String password = req.getParameter("password");
        String phone = req.getParameter("phone");
        String specialization = req.getParameter("specialization");
        String qualification = req.getParameter("qualification");
        String experienceStr = req.getParameter("experience");
        String feeStr = req.getParameter("fee");
        String bio = req.getParameter("bio");

        try {
            int exp = (experienceStr != null && !experienceStr.isEmpty()) ? Integer.parseInt(experienceStr) : 0;
            BigDecimal fee = (feeStr != null && !feeStr.isEmpty()) ? new BigDecimal(feeStr) : BigDecimal.valueOf(100.00);

            adminService.createDoctor(name, email, password, phone, specialization, qualification, exp, fee, bio);
            resp.sendRedirect(req.getContextPath() + "/admin/users?success=Doctor+created+successfully");
        } catch (ValidationException | NumberFormatException e) {
            resp.sendRedirect(req.getContextPath() + "/admin/users?error=" + e.getMessage());
        }
    }

    private void handleToggleUser(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        try {
            int userId = Integer.parseInt(req.getParameter("userId"));
            String currentStatus = req.getParameter("status");
            adminService.toggleUserStatus(userId, currentStatus);
            resp.sendRedirect(req.getContextPath() + "/admin/users?success=User+status+updated");
        } catch (Exception e) {
            resp.sendRedirect(req.getContextPath() + "/admin/users?error=Failed+to+update+user+status");
        }
    }

    private void handleDeleteUser(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        try {
            int userId = Integer.parseInt(req.getParameter("userId"));
            adminService.deleteUser(userId);
            resp.sendRedirect(req.getContextPath() + "/admin/users?success=User+deleted+successfully");
        } catch (Exception e) {
            resp.sendRedirect(req.getContextPath() + "/admin/users?error=Failed+to+delete+user");
        }
    }

    private void handleCancelAppointment(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        try {
            int apptId = Integer.parseInt(req.getParameter("appointmentId"));
            User user = (User) req.getSession().getAttribute("loggedUser");
            appointmentService.cancelAppointment(apptId, user.getUserId(), user.getRole());
            resp.sendRedirect(req.getContextPath() + "/admin/appointments?success=Appointment+cancelled");
        } catch (ValidationException | NumberFormatException e) {
            resp.sendRedirect(req.getContextPath() + "/admin/appointments?error=" + e.getMessage());
        }
    }

    private void handleUpdateSettings(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        Map<String, String> updated = new HashMap<>();
        updated.put("hospital_name", req.getParameter("hospital_name"));
        updated.put("contact_email", req.getParameter("contact_email"));
        updated.put("contact_phone", req.getParameter("contact_phone"));
        updated.put("hospital_address", req.getParameter("hospital_address"));
        updated.put("appointment_duration", req.getParameter("appointment_duration"));

        adminService.updateSystemSettings(updated);
        resp.sendRedirect(req.getContextPath() + "/admin/settings?success=Settings+updated+successfully");
    }

    private void showDepartments(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        List<Department> departments = hospitalAdminService.getAllDepartments();
        List<Doctor> doctors = doctorDAO.getAll();
        req.setAttribute("departments", departments);
        req.setAttribute("doctors", doctors);
        req.getRequestDispatcher("/WEB-INF/views/admin/departments.jsp").forward(req, resp);
    }

    private void handleSaveDepartment(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        User user = (User) req.getSession().getAttribute("loggedUser");
        int userId = (user != null) ? user.getUserId() : 1;

        String idStr = req.getParameter("departmentId");
        String name = req.getParameter("name");
        String code = req.getParameter("code");
        String description = req.getParameter("description");
        String headStr = req.getParameter("headDoctorId");
        String location = req.getParameter("location");
        String phone = req.getParameter("phone");
        String email = req.getParameter("email");
        String status = req.getParameter("status");

        Department dept = new Department();
        if (idStr != null && !idStr.isEmpty()) {
            dept.setDepartmentId(Integer.parseInt(idStr));
        }
        dept.setName(name);
        dept.setCode(code);
        dept.setDescription(description);
        if (headStr != null && !headStr.isEmpty()) {
            dept.setHeadDoctorId(Integer.parseInt(headStr));
        }
        dept.setLocation(location);
        dept.setPhone(phone);
        dept.setEmail(email);
        dept.setStatus(status != null ? status : "ACTIVE");

        if (dept.getDepartmentId() > 0) {
            hospitalAdminService.updateDepartment(dept, userId, req.getRemoteAddr());
        } else {
            hospitalAdminService.saveDepartment(dept, userId, req.getRemoteAddr());
        }

        resp.sendRedirect(req.getContextPath() + "/admin/departments?success=Department+saved+successfully");
    }

    private void showAuditLogs(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        List<AuditLog> logs = hospitalAdminService.getRecentAuditLogs(50);
        req.setAttribute("auditLogs", logs);
        req.getRequestDispatcher("/WEB-INF/views/admin/audit_logs.jsp").forward(req, resp);
    }

    private void showFeedback(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        List<Feedback> feedbackList = feedbackDAO.getAll();
        req.setAttribute("feedbackList", feedbackList);
        req.getRequestDispatcher("/WEB-INF/views/admin/feedback.jsp").forward(req, resp);
    }

    private void handleFeedbackToggle(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        try {
            int feedbackId = Integer.parseInt(req.getParameter("feedbackId"));
            boolean reviewed = Boolean.parseBoolean(req.getParameter("isReviewed"));
            feedbackDAO.toggleReviewed(feedbackId, !reviewed);
            resp.sendRedirect(req.getContextPath() + "/admin/feedback?success=Feedback+status+updated");
        } catch (Exception e) {
            resp.sendRedirect(req.getContextPath() + "/admin/feedback?error=Failed+to+update+feedback");
        }
    }

    private void handleFeedbackDelete(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        try {
            int feedbackId = Integer.parseInt(req.getParameter("feedbackId"));
            feedbackDAO.delete(feedbackId);
            resp.sendRedirect(req.getContextPath() + "/admin/feedback?success=Feedback+entry+deleted");
        } catch (Exception e) {
            resp.sendRedirect(req.getContextPath() + "/admin/feedback?error=Failed+to+delete+feedback");
        }
    }
}
