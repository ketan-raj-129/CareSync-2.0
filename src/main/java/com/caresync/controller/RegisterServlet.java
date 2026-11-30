package com.caresync.controller;

import com.caresync.exception.ValidationException;
import com.caresync.service.AuthService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.Date;

/**
 * Handles patient self-registration.
 */
@WebServlet("/register")
public class RegisterServlet extends HttpServlet {

    private final AuthService authService = new AuthService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.getRequestDispatcher("/WEB-INF/views/auth/register.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String fullName = req.getParameter("fullName");
        String email = req.getParameter("email");
        String password = req.getParameter("password");
        String phone = req.getParameter("phone");
        String dobStr = req.getParameter("dob");
        String gender = req.getParameter("gender");
        String address = req.getParameter("address");
        String bloodGroup = req.getParameter("bloodGroup");

        try {
            Date dob = null;
            if (dobStr != null && !dobStr.trim().isEmpty()) {
                dob = Date.valueOf(dobStr.trim());
            }

            authService.registerPatient(fullName, email, password, phone, dob, gender, address, bloodGroup);

            // Redirect to login page with success flag
            resp.sendRedirect(req.getContextPath() + "/login?registered=true");

        } catch (IllegalArgumentException e) {
            req.setAttribute("errorMessage", "Invalid date format for Date of Birth.");
            forwardWithData(req, resp);
        } catch (ValidationException e) {
            req.setAttribute("errorMessage", e.getMessage());
            forwardWithData(req, resp);
        }
    }

    private void forwardWithData(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setAttribute("fullName", req.getParameter("fullName"));
        req.setAttribute("email", req.getParameter("email"));
        req.setAttribute("phone", req.getParameter("phone"));
        req.setAttribute("dob", req.getParameter("dob"));
        req.setAttribute("gender", req.getParameter("gender"));
        req.setAttribute("address", req.getParameter("address"));
        req.setAttribute("bloodGroup", req.getParameter("bloodGroup"));
        req.getRequestDispatcher("/WEB-INF/views/auth/register.jsp").forward(req, resp);
    }
}
