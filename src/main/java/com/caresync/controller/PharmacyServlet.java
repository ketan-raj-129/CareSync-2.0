package com.caresync.controller;

import com.caresync.model.Medicine;
import com.caresync.model.PrescriptionItem;
import com.caresync.model.User;
import com.caresync.service.PharmacyService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.Date;
import java.util.List;

@WebServlet(urlPatterns = {
    "/pharmacy/dashboard",
    "/pharmacy/medicines",
    "/pharmacy/medicines/save",
    "/pharmacy/medicines/restock",
    "/pharmacy/prescriptions",
    "/pharmacy/prescriptions/dispense"
})
public class PharmacyServlet extends HttpServlet {

    private final PharmacyService pharmacyService = new PharmacyService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getServletPath();
        if ("/pharmacy/dashboard".equals(path)) {
            handleDashboard(req, resp);
        } else if ("/pharmacy/medicines".equals(path)) {
            handleMedicines(req, resp);
        } else if ("/pharmacy/prescriptions".equals(path)) {
            handlePrescriptions(req, resp);
        } else {
            resp.sendRedirect(req.getContextPath() + "/pharmacy/dashboard");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getServletPath();
        if ("/pharmacy/medicines/save".equals(path)) {
            handleSaveMedicine(req, resp);
        } else if ("/pharmacy/medicines/restock".equals(path)) {
            handleRestockMedicine(req, resp);
        } else if ("/pharmacy/prescriptions/dispense".equals(path)) {
            handleDispensePrescription(req, resp);
        } else {
            resp.sendRedirect(req.getContextPath() + "/pharmacy/dashboard");
        }
    }

    private void handleDashboard(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        List<Medicine> allMeds = pharmacyService.getAllMedicines();
        List<Medicine> lowStock = pharmacyService.getLowStockMedicines();
        List<PrescriptionItem> pendingPrescriptions = pharmacyService.getPendingPrescriptions();

        req.setAttribute("totalMedicines", allMeds.size());
        req.setAttribute("lowStockCount", lowStock.size());
        req.setAttribute("pendingCount", pendingPrescriptions.size());
        req.setAttribute("lowStockMedicines", lowStock);
        req.setAttribute("pendingPrescriptions", pendingPrescriptions);

        req.getRequestDispatcher("/WEB-INF/views/pharmacy/dashboard.jsp").forward(req, resp);
    }

    private void handleMedicines(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        List<Medicine> allMeds = pharmacyService.getAllMedicines();
        req.setAttribute("medicines", allMeds);
        req.getRequestDispatcher("/WEB-INF/views/pharmacy/medicines.jsp").forward(req, resp);
    }

    private void handlePrescriptions(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        List<PrescriptionItem> pendingPrescriptions = pharmacyService.getPendingPrescriptions();
        req.setAttribute("prescriptions", pendingPrescriptions);
        req.getRequestDispatcher("/WEB-INF/views/pharmacy/prescriptions.jsp").forward(req, resp);
    }

    private void handleSaveMedicine(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("loggedUser") : null;
        int userId = (user != null) ? user.getUserId() : 1;
        String ip = req.getRemoteAddr();

        String idStr = req.getParameter("medicineId");
        String name = req.getParameter("name");
        String genericName = req.getParameter("genericName");
        String category = req.getParameter("category");
        String form = req.getParameter("form");
        String strength = req.getParameter("strength");
        String manufacturer = req.getParameter("manufacturer");
        String priceStr = req.getParameter("unitPrice");
        String stockStr = req.getParameter("stockQuantity");
        String reorderStr = req.getParameter("reorderLevel");
        String expiryStr = req.getParameter("expiryDate");

        Medicine med = new Medicine();
        if (idStr != null && !idStr.isEmpty()) {
            med.setMedicineId(Integer.parseInt(idStr));
        }
        med.setName(name);
        med.setGenericName(genericName);
        med.setCategory(category);
        med.setForm(form);
        med.setStrength(strength);
        med.setManufacturer(manufacturer);
        med.setUnitPrice(new BigDecimal(priceStr != null && !priceStr.isEmpty() ? priceStr : "0.00"));
        med.setStockQuantity(stockStr != null && !stockStr.isEmpty() ? Integer.parseInt(stockStr) : 0);
        med.setReorderLevel(reorderStr != null && !reorderStr.isEmpty() ? Integer.parseInt(reorderStr) : 10);
        if (expiryStr != null && !expiryStr.isEmpty()) {
            med.setExpiryDate(Date.valueOf(expiryStr));
        }
        med.setStatus("ACTIVE");

        if (med.getMedicineId() > 0) {
            pharmacyService.updateMedicine(med, userId, ip);
        } else {
            pharmacyService.saveMedicine(med, userId, ip);
        }

        resp.sendRedirect(req.getContextPath() + "/pharmacy/medicines?success=Medicine+saved+successfully");
    }

    private void handleRestockMedicine(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("loggedUser") : null;
        int userId = (user != null) ? user.getUserId() : 1;
        String ip = req.getRemoteAddr();

        int medicineId = Integer.parseInt(req.getParameter("medicineId"));
        int quantity = Integer.parseInt(req.getParameter("quantity"));

        pharmacyService.restockMedicine(medicineId, quantity, userId, ip);
        resp.sendRedirect(req.getContextPath() + "/pharmacy/medicines?success=Stock+restocked+successfully");
    }

    private void handleDispensePrescription(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("loggedUser") : null;
        int userId = (user != null) ? user.getUserId() : 1;
        String ip = req.getRemoteAddr();

        int itemId = Integer.parseInt(req.getParameter("itemId"));
        boolean success = pharmacyService.dispensePrescriptionItem(itemId, userId, ip);

        if (success) {
            resp.sendRedirect(req.getContextPath() + "/pharmacy/prescriptions?success=Prescription+item+dispensed+and+stock+updated");
        } else {
            resp.sendRedirect(req.getContextPath() + "/pharmacy/prescriptions?error=Could+not+dispense+item+(check+stock+level)");
        }
    }
}
