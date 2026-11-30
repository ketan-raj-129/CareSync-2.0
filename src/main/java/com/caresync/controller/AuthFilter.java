package com.caresync.controller;

import com.caresync.model.User;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

/**
 * Security and Access Control Filter.
 * Enforces role-based authentication and URL authorization.
 */
@WebFilter(urlPatterns = {"/admin/*", "/doctor/*", "/patient/*", "/pharmacy/*", "/laboratory/*", "/billing/*", "/admissions/*"})
public class AuthFilter implements Filter {

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
    }

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse res = (HttpServletResponse) response;

        HttpSession session = req.getSession(false);
        User loggedUser = (session != null) ? (User) session.getAttribute("loggedUser") : null;

        if (loggedUser == null) {
            // Not authenticated: redirect to login
            res.sendRedirect(req.getContextPath() + "/login?error=Please+login+to+access+this+page");
            return;
        }

        String path = req.getRequestURI().substring(req.getContextPath().length());
        String role = loggedUser.getRole();

        // Check Role-Based Access Permissions
        if (path.startsWith("/admin/") && !"ADMIN".equalsIgnoreCase(role)) {
            res.sendError(HttpServletResponse.SC_FORBIDDEN, "Access Denied: Admin privileges required.");
            return;
        }

        if (path.startsWith("/doctor/") && !"DOCTOR".equalsIgnoreCase(role)) {
            res.sendError(HttpServletResponse.SC_FORBIDDEN, "Access Denied: Doctor privileges required.");
            return;
        }

        if (path.startsWith("/patient/") && !"PATIENT".equalsIgnoreCase(role)) {
            res.sendError(HttpServletResponse.SC_FORBIDDEN, "Access Denied: Patient privileges required.");
            return;
        }

        if (path.startsWith("/pharmacy/") && !"PHARMACIST".equalsIgnoreCase(role) && !"ADMIN".equalsIgnoreCase(role)) {
            res.sendError(HttpServletResponse.SC_FORBIDDEN, "Access Denied: Pharmacy staff privileges required.");
            return;
        }

        if (path.startsWith("/laboratory/") && !"LAB_TECHNICIAN".equalsIgnoreCase(role) && !"DOCTOR".equalsIgnoreCase(role) && !"ADMIN".equalsIgnoreCase(role)) {
            res.sendError(HttpServletResponse.SC_FORBIDDEN, "Access Denied: Laboratory staff privileges required.");
            return;
        }

        if (path.startsWith("/billing/") && !"RECEPTIONIST".equalsIgnoreCase(role) && !"ADMIN".equalsIgnoreCase(role)) {
            res.sendError(HttpServletResponse.SC_FORBIDDEN, "Access Denied: Billing or Reception privileges required.");
            return;
        }

        if (path.startsWith("/admissions/") && !"RECEPTIONIST".equalsIgnoreCase(role) && !"DOCTOR".equalsIgnoreCase(role) && !"ADMIN".equalsIgnoreCase(role)) {
            res.sendError(HttpServletResponse.SC_FORBIDDEN, "Access Denied: Reception or Clinical privileges required.");
            return;
        }

        // Add headers to prevent caching sensitive user pages
        res.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        res.setHeader("Pragma", "no-cache");
        res.setDateHeader("Expires", 0);

        chain.doFilter(request, response);
    }

    @Override
    public void destroy() {
    }
}
