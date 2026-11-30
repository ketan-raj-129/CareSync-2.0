package com.caresync.controller;

import com.caresync.dao.PatientDAO;
import com.caresync.model.Invoice;
import com.caresync.model.InvoiceItem;
import com.caresync.model.Patient;
import com.caresync.model.User;
import com.caresync.service.BillingService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

@WebServlet(urlPatterns = {
    "/billing/dashboard",
    "/billing/invoices",
    "/billing/invoice",
    "/billing/invoice/create",
    "/billing/payment/record"
})
public class BillingServlet extends HttpServlet {

    private final BillingService billingService = new BillingService();
    private final PatientDAO patientDAO = new PatientDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getServletPath();
        if ("/billing/dashboard".equals(path)) {
            handleDashboard(req, resp);
        } else if ("/billing/invoices".equals(path)) {
            handleInvoices(req, resp);
        } else if ("/billing/invoice".equals(path)) {
            handleInvoiceDetail(req, resp);
        } else {
            resp.sendRedirect(req.getContextPath() + "/billing/dashboard");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getServletPath();
        if ("/billing/invoice/create".equals(path)) {
            handleCreateInvoice(req, resp);
        } else if ("/billing/payment/record".equals(path)) {
            handleRecordPayment(req, resp);
        } else {
            resp.sendRedirect(req.getContextPath() + "/billing/dashboard");
        }
    }

    private void handleDashboard(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        List<Invoice> invoices = billingService.getAllInvoices();
        BigDecimal totalRevenue = billingService.getTotalRevenue();

        long pendingCount = invoices.stream().filter(i -> "PENDING".equalsIgnoreCase(i.getStatus()) || "PARTIALLY_PAID".equalsIgnoreCase(i.getStatus())).count();
        long paidCount = invoices.stream().filter(i -> "PAID".equalsIgnoreCase(i.getStatus())).count();

        List<Patient> patients = patientDAO.getAll();

        req.setAttribute("invoices", invoices);
        req.setAttribute("patients", patients);
        req.setAttribute("totalRevenue", totalRevenue);
        req.setAttribute("totalInvoices", invoices.size());
        req.setAttribute("pendingCount", pendingCount);
        req.setAttribute("paidCount", paidCount);

        req.getRequestDispatcher("/WEB-INF/views/billing/dashboard.jsp").forward(req, resp);
    }

    private void handleInvoices(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        List<Invoice> invoices = billingService.getAllInvoices();
        List<Patient> patients = patientDAO.getAll();
        req.setAttribute("invoices", invoices);
        req.setAttribute("patients", patients);
        req.getRequestDispatcher("/WEB-INF/views/billing/invoices.jsp").forward(req, resp);
    }

    private void handleInvoiceDetail(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        int invoiceId = Integer.parseInt(req.getParameter("id"));
        Invoice invoice = billingService.getInvoiceById(invoiceId);
        if (invoice == null) {
            resp.sendRedirect(req.getContextPath() + "/billing/invoices?error=Invoice+not+found");
            return;
        }
        req.setAttribute("invoice", invoice);
        req.getRequestDispatcher("/WEB-INF/views/billing/invoice_detail.jsp").forward(req, resp);
    }

    private void handleCreateInvoice(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("loggedUser") : null;
        int userId = (user != null) ? user.getUserId() : 1;
        String ip = req.getRemoteAddr();

        int patientId = Integer.parseInt(req.getParameter("patientId"));
        String itemType = req.getParameter("itemType");
        String description = req.getParameter("description");
        int quantity = Integer.parseInt(req.getParameter("quantity"));
        BigDecimal unitPrice = new BigDecimal(req.getParameter("unitPrice"));

        List<InvoiceItem> items = new ArrayList<>();
        items.add(new InvoiceItem(0, itemType, description, quantity, unitPrice, unitPrice.multiply(BigDecimal.valueOf(quantity))));

        Invoice invoice = billingService.createInvoice(patientId, null, null, items, userId, ip);
        if (invoice != null) {
            resp.sendRedirect(req.getContextPath() + "/billing/invoice?id=" + invoice.getInvoiceId() + "&success=Invoice+created+successfully");
        } else {
            resp.sendRedirect(req.getContextPath() + "/billing/invoices?error=Failed+to+create+invoice");
        }
    }

    private void handleRecordPayment(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("loggedUser") : null;
        int userId = (user != null) ? user.getUserId() : 1;
        String ip = req.getRemoteAddr();

        int invoiceId = Integer.parseInt(req.getParameter("invoiceId"));
        BigDecimal amount = new BigDecimal(req.getParameter("amount"));
        String method = req.getParameter("paymentMethod");
        String ref = req.getParameter("transactionRef");
        String notes = req.getParameter("notes");

        boolean success = billingService.recordPayment(invoiceId, amount, method, ref, notes, userId, ip);
        if (success) {
            resp.sendRedirect(req.getContextPath() + "/billing/invoice?id=" + invoiceId + "&success=Payment+recorded+successfully");
        } else {
            resp.sendRedirect(req.getContextPath() + "/billing/invoice?id=" + invoiceId + "&error=Failed+to+record+payment");
        }
    }
}
