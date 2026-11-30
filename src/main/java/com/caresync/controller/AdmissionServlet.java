package com.caresync.controller;

import com.caresync.dao.DoctorDAO;
import com.caresync.dao.PatientDAO;
import com.caresync.model.*;
import com.caresync.service.AdmissionService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;

@WebServlet(urlPatterns = {
    "/admissions/dashboard",
    "/admissions/wards",
    "/admissions/admit",
    "/admissions/discharge"
})
public class AdmissionServlet extends HttpServlet {

    private final AdmissionService admissionService = new AdmissionService();
    private final PatientDAO patientDAO = new PatientDAO();
    private final DoctorDAO doctorDAO = new DoctorDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getServletPath();
        if ("/admissions/dashboard".equals(path)) {
            handleDashboard(req, resp);
        } else if ("/admissions/wards".equals(path)) {
            handleWards(req, resp);
        } else {
            resp.sendRedirect(req.getContextPath() + "/admissions/dashboard");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getServletPath();
        if ("/admissions/admit".equals(path)) {
            handleAdmitPatient(req, resp);
        } else if ("/admissions/discharge".equals(path)) {
            handleDischargePatient(req, resp);
        } else {
            resp.sendRedirect(req.getContextPath() + "/admissions/dashboard");
        }
    }

    private void handleDashboard(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        List<Admission> activeAdmissions = admissionService.getActiveAdmissions();
        List<Admission> allAdmissions = admissionService.getAllAdmissions();
        List<Ward> wards = admissionService.getAllWards();
        List<Bed> availableBeds = admissionService.getAvailableBeds();
        List<Patient> patients = patientDAO.getAll();
        List<Doctor> doctors = doctorDAO.getAll();

        int totalBeds = wards.stream().mapToInt(Ward::getTotalBeds).sum();
        int occupiedBeds = activeAdmissions.size();

        req.setAttribute("activeAdmissions", activeAdmissions);
        req.setAttribute("allAdmissions", allAdmissions);
        req.setAttribute("wards", wards);
        req.setAttribute("availableBeds", availableBeds);
        req.setAttribute("patients", patients);
        req.setAttribute("doctors", doctors);
        req.setAttribute("totalBeds", totalBeds);
        req.setAttribute("occupiedBeds", occupiedBeds);
        req.setAttribute("availableBedsCount", availableBeds.size());

        req.getRequestDispatcher("/WEB-INF/views/admissions/dashboard.jsp").forward(req, resp);
    }

    private void handleWards(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        List<Ward> wards = admissionService.getAllWards();
        for (Ward w : wards) {
            w.setBeds(admissionService.getBedsByWard(w.getWardId()));
        }
        req.setAttribute("wards", wards);
        req.getRequestDispatcher("/WEB-INF/views/admissions/wards.jsp").forward(req, resp);
    }

    private void handleAdmitPatient(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("loggedUser") : null;
        int userId = (user != null) ? user.getUserId() : 1;
        String ip = req.getRemoteAddr();

        int patientId = Integer.parseInt(req.getParameter("patientId"));
        int bedId = Integer.parseInt(req.getParameter("bedId"));
        int doctorId = Integer.parseInt(req.getParameter("doctorId"));
        String reason = req.getParameter("reason");

        boolean success = admissionService.admitPatient(patientId, bedId, doctorId, reason, userId, ip);
        if (success) {
            resp.sendRedirect(req.getContextPath() + "/admissions/dashboard?success=Patient+admitted+and+bed+reserved+successfully");
        } else {
            resp.sendRedirect(req.getContextPath() + "/admissions/dashboard?error=Could+not+admit+patient+(bed+may+already+be+occupied)");
        }
    }

    private void handleDischargePatient(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("loggedUser") : null;
        int userId = (user != null) ? user.getUserId() : 1;
        String ip = req.getRemoteAddr();

        int admissionId = Integer.parseInt(req.getParameter("admissionId"));
        String summary = req.getParameter("dischargeSummary");

        boolean success = admissionService.dischargePatient(admissionId, summary, userId, ip);
        if (success) {
            resp.sendRedirect(req.getContextPath() + "/admissions/dashboard?success=Patient+discharged,+bed+released,+and+invoice+generated");
        } else {
            resp.sendRedirect(req.getContextPath() + "/admissions/dashboard?error=Failed+to+discharge+patient");
        }
    }
}
