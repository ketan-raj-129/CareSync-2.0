package com.caresync.controller;

import com.caresync.dao.DoctorDAO;
import com.caresync.dao.SystemSettingDAO;
import com.caresync.model.Doctor;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.List;
import java.util.Map;

/**
 * Landing page controller showing hospital overview and active doctors.
 */
@WebServlet(urlPatterns = {"/", "/home"})
public class HomeServlet extends HttpServlet {

    private final DoctorDAO doctorDAO = new DoctorDAO();
    private final SystemSettingDAO settingDAO = new SystemSettingDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getRequestURI().substring(req.getContextPath().length());

        // Delegate static assets to Tomcat DefaultServlet with proper MIME types
        if (path.startsWith("/assets/") || path.endsWith(".css") || path.endsWith(".js") || path.endsWith(".png") || path.endsWith(".jpg") || path.endsWith(".svg") || path.endsWith(".ico")) {
            req.getServletContext().getNamedDispatcher("default").forward(req, resp);
            return;
        }

        List<Doctor> featuredDoctors = doctorDAO.getActiveDoctors();
        Map<String, String> settings = settingDAO.getAllSettings();

        req.setAttribute("doctors", featuredDoctors);
        req.setAttribute("settings", settings);
        req.getRequestDispatcher("/WEB-INF/views/home.jsp").forward(req, resp);
    }
}
