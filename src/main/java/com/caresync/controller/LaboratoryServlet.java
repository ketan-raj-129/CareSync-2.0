package com.caresync.controller;

import com.caresync.model.LabOrder;
import com.caresync.model.LabTest;
import com.caresync.model.User;
import com.caresync.service.LaboratoryService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;

@WebServlet(urlPatterns = {
    "/laboratory/dashboard",
    "/laboratory/orders",
    "/laboratory/orders/status",
    "/laboratory/orders/result"
})
public class LaboratoryServlet extends HttpServlet {

    private final LaboratoryService laboratoryService = new LaboratoryService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getServletPath();
        if ("/laboratory/dashboard".equals(path)) {
            handleDashboard(req, resp);
        } else if ("/laboratory/orders".equals(path)) {
            handleOrders(req, resp);
        } else {
            resp.sendRedirect(req.getContextPath() + "/laboratory/dashboard");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getServletPath();
        if ("/laboratory/orders/status".equals(path)) {
            handleUpdateStatus(req, resp);
        } else if ("/laboratory/orders/result".equals(path)) {
            handleRecordResult(req, resp);
        } else {
            resp.sendRedirect(req.getContextPath() + "/laboratory/dashboard");
        }
    }

    private void handleDashboard(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        List<LabOrder> allOrders = laboratoryService.getAllOrders();
        List<LabOrder> pendingOrders = laboratoryService.getPendingOrders();
        List<LabTest> tests = laboratoryService.getActiveTests();

        long completedCount = allOrders.stream().filter(o -> "COMPLETED".equalsIgnoreCase(o.getStatus())).count();

        req.setAttribute("totalOrders", allOrders.size());
        req.setAttribute("pendingCount", pendingOrders.size());
        req.setAttribute("completedCount", completedCount);
        req.setAttribute("totalTestsCatalog", tests.size());
        req.setAttribute("pendingOrders", pendingOrders);
        req.setAttribute("catalogTests", tests);

        req.getRequestDispatcher("/WEB-INF/views/laboratory/dashboard.jsp").forward(req, resp);
    }

    private void handleOrders(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        List<LabOrder> allOrders = laboratoryService.getAllOrders();
        req.setAttribute("orders", allOrders);
        req.getRequestDispatcher("/WEB-INF/views/laboratory/orders.jsp").forward(req, resp);
    }

    private void handleUpdateStatus(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("loggedUser") : null;
        int userId = (user != null) ? user.getUserId() : 1;
        String ip = req.getRemoteAddr();

        int orderId = Integer.parseInt(req.getParameter("orderId"));
        String status = req.getParameter("status");

        laboratoryService.updateStatus(orderId, status, userId, ip);
        resp.sendRedirect(req.getContextPath() + "/laboratory/orders?success=Order+status+updated+to+" + status);
    }

    private void handleRecordResult(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("loggedUser") : null;
        int userId = (user != null) ? user.getUserId() : 1;
        String ip = req.getRemoteAddr();

        int orderId = Integer.parseInt(req.getParameter("orderId"));
        String resultValue = req.getParameter("resultValue");
        String remarks = req.getParameter("remarks");

        laboratoryService.recordResults(orderId, resultValue, remarks, userId, ip);
        resp.sendRedirect(req.getContextPath() + "/laboratory/orders?success=Lab+results+recorded+successfully");
    }
}
