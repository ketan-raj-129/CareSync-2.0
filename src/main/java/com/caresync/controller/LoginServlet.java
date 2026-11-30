package com.caresync.controller;

import com.caresync.dao.DoctorDAO;
import com.caresync.dao.PatientDAO;
import com.caresync.exception.AuthenticationException;
import com.caresync.model.Doctor;
import com.caresync.model.Patient;
import com.caresync.model.User;
import com.caresync.service.AuthService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

/**
 * Handles user login and session initialization.
 */
@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    private final AuthService authService = new AuthService();
    private final DoctorDAO doctorDAO = new DoctorDAO();
    private final PatientDAO patientDAO = new PatientDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session != null && session.getAttribute("loggedUser") != null) {
            User user = (User) session.getAttribute("loggedUser");
            resp.sendRedirect(req.getContextPath() + "/" + user.getDashboardUrl());
            return;
        }

        req.getRequestDispatcher("/WEB-INF/views/auth/login.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String email = req.getParameter("email");
        String password = req.getParameter("password");

        try {
            User user = authService.login(email, password);

            HttpSession session = req.getSession(true);
            session.setAttribute("loggedUser", user);
            session.setAttribute("userRole", user.getRole());
            session.setAttribute("userName", user.getFullName());

            if ("DOCTOR".equalsIgnoreCase(user.getRole())) {
                Doctor doctor = doctorDAO.getByUserId(user.getUserId());
                session.setAttribute("loggedDoctor", doctor);
            } else if ("PATIENT".equalsIgnoreCase(user.getRole())) {
                Patient patient = patientDAO.getByUserId(user.getUserId());
                session.setAttribute("loggedPatient", patient);
            }

            resp.sendRedirect(req.getContextPath() + "/" + user.getDashboardUrl());

        } catch (AuthenticationException e) {
            req.setAttribute("errorMessage", e.getMessage());
            req.setAttribute("enteredEmail", email);
            req.getRequestDispatcher("/WEB-INF/views/auth/login.jsp").forward(req, resp);
        }
    }
}
