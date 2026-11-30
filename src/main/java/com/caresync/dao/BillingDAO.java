package com.caresync.dao;

import com.caresync.model.Invoice;
import com.caresync.model.InvoiceItem;
import com.caresync.model.Payment;
import com.caresync.util.DBConnection;

import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class BillingDAO {

    public boolean createInvoice(Invoice invoice) {
        String sql = "INSERT INTO invoices (invoice_number, patient_id, appointment_id, admission_id, total_amount, paid_amount, balance, status, due_date) " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, invoice.getInvoiceNumber());
            ps.setInt(2, invoice.getPatientId());
            if (invoice.getAppointmentId() != null && invoice.getAppointmentId() > 0) {
                ps.setInt(3, invoice.getAppointmentId());
            } else {
                ps.setNull(3, Types.INTEGER);
            }
            if (invoice.getAdmissionId() != null && invoice.getAdmissionId() > 0) {
                ps.setInt(4, invoice.getAdmissionId());
            } else {
                ps.setNull(4, Types.INTEGER);
            }
            ps.setBigDecimal(5, invoice.getTotalAmount());
            ps.setBigDecimal(6, invoice.getPaidAmount() != null ? invoice.getPaidAmount() : BigDecimal.ZERO);
            ps.setBigDecimal(7, invoice.getBalance() != null ? invoice.getBalance() : invoice.getTotalAmount());
            ps.setString(8, invoice.getStatus() != null ? invoice.getStatus() : "PENDING");
            ps.setDate(9, invoice.getDueDate());

            int affected = ps.executeUpdate();
            if (affected > 0) {
                try (ResultSet rs = ps.getGeneratedKeys()) {
                    if (rs.next()) {
                        invoice.setInvoiceId(rs.getInt(1));
                    }
                }
                return true;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean addInvoiceItem(InvoiceItem item) {
        String sql = "INSERT INTO invoice_items (invoice_id, item_type, description, quantity, unit_price, subtotal, total_price) " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, item.getInvoiceId());
            ps.setString(2, item.getItemType());
            ps.setString(3, item.getDescription());
            ps.setInt(4, item.getQuantity());
            ps.setBigDecimal(5, item.getUnitPrice());
            ps.setBigDecimal(6, item.getTotalPrice());
            ps.setBigDecimal(7, item.getTotalPrice());

            int affected = ps.executeUpdate();
            if (affected > 0) {
                try (ResultSet rs = ps.getGeneratedKeys()) {
                    if (rs.next()) {
                        item.setItemId(rs.getInt(1));
                    }
                }
                return true;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public List<Invoice> getAllInvoices() {
        return getInvoicesWithFilter("ORDER BY inv.invoice_id DESC", null);
    }

    public List<Invoice> getInvoicesByPatient(int patientId) {
        return getInvoicesWithFilter("WHERE inv.patient_id = ? ORDER BY inv.invoice_id DESC", patientId);
    }

    public Invoice getInvoiceById(int invoiceId) {
        List<Invoice> list = getInvoicesWithFilter("WHERE inv.invoice_id = ?", invoiceId);
        if (list.isEmpty()) return null;
        Invoice inv = list.get(0);
        inv.setItems(getItemsByInvoiceId(invoiceId));
        inv.setPayments(getPaymentsByInvoiceId(invoiceId));
        return inv;
    }

    private List<Invoice> getInvoicesWithFilter(String clause, Integer param) {
        List<Invoice> list = new ArrayList<>();
        String sql = "SELECT inv.*, u.full_name as patient_name, u.email as patient_email, u.phone as patient_phone " +
                     "FROM invoices inv " +
                     "JOIN patients p ON inv.patient_id = p.patient_id " +
                     "JOIN users u ON p.user_id = u.user_id " +
                     clause;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            if (param != null) {
                ps.setInt(1, param);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapInvoice(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<InvoiceItem> getItemsByInvoiceId(int invoiceId) {
        List<InvoiceItem> list = new ArrayList<>();
        String sql = "SELECT * FROM invoice_items WHERE invoice_id = ? ORDER BY invoice_item_id ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, invoiceId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    InvoiceItem item = new InvoiceItem();
                    item.setItemId(rs.getInt("invoice_item_id"));
                    item.setInvoiceId(rs.getInt("invoice_id"));
                    item.setItemType(rs.getString("item_type"));
                    item.setDescription(rs.getString("description"));
                    item.setQuantity(rs.getInt("quantity"));
                    item.setUnitPrice(rs.getBigDecimal("unit_price"));
                    item.setTotalPrice(rs.getBigDecimal("total_price"));
                    list.add(item);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Payment> getPaymentsByInvoiceId(int invoiceId) {
        List<Payment> list = new ArrayList<>();
        String sql = "SELECT p.*, u.full_name as receiver_name " +
                     "FROM payments p " +
                     "LEFT JOIN users u ON p.received_by = u.user_id " +
                     "WHERE p.invoice_id = ? ORDER BY p.payment_id DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, invoiceId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Payment pay = new Payment();
                    pay.setPaymentId(rs.getInt("payment_id"));
                    pay.setInvoiceId(rs.getInt("invoice_id"));
                    pay.setAmount(rs.getBigDecimal("amount"));
                    pay.setPaymentMethod(rs.getString("payment_method"));
                    pay.setTransactionRef(rs.getString("transaction_ref"));
                    pay.setPaymentDate(rs.getTimestamp("payment_date"));
                    pay.setNotes(rs.getString("notes"));
                    int rec = rs.getInt("received_by");
                    if (!rs.wasNull()) pay.setReceivedBy(rec);
                    pay.setReceiverName(rs.getString("receiver_name"));
                    list.add(pay);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public boolean recordPayment(Payment payment) {
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            // 1. Insert payment
            String paySql = "INSERT INTO payments (invoice_id, amount, payment_method, transaction_reference, transaction_ref, notes, received_by) " +
                            "VALUES (?, ?, ?, ?, ?, ?, ?)";
            try (PreparedStatement ps = conn.prepareStatement(paySql, Statement.RETURN_GENERATED_KEYS)) {
                ps.setInt(1, payment.getInvoiceId());
                ps.setBigDecimal(2, payment.getAmount());
                ps.setString(3, payment.getPaymentMethod());
                ps.setString(4, payment.getTransactionRef());
                ps.setString(5, payment.getTransactionRef());
                ps.setString(6, payment.getNotes());
                if (payment.getReceivedBy() != null && payment.getReceivedBy() > 0) {
                    ps.setInt(7, payment.getReceivedBy());
                } else {
                    ps.setNull(7, Types.INTEGER);
                }
                ps.executeUpdate();
            }

            // 2. Update invoice paid_amount, balance and status
            String invSql = "UPDATE invoices SET paid_amount = paid_amount + ?, " +
                            "balance = balance - ?, " +
                            "status = CASE WHEN (balance - ?) <= 0 THEN 'PAID' ELSE 'PARTIALLY_PAID' END " +
                            "WHERE invoice_id = ?";
            try (PreparedStatement ps = conn.prepareStatement(invSql)) {
                ps.setBigDecimal(1, payment.getAmount());
                ps.setBigDecimal(2, payment.getAmount());
                ps.setBigDecimal(3, payment.getAmount());
                ps.setInt(4, payment.getInvoiceId());
                ps.executeUpdate();
            }

            conn.commit();
            return true;
        } catch (SQLException e) {
            if (conn != null) {
                try { conn.rollback(); } catch (SQLException ex) { ex.printStackTrace(); }
            }
            e.printStackTrace();
        } finally {
            if (conn != null) {
                try { conn.setAutoCommit(true); conn.close(); } catch (SQLException ex) { ex.printStackTrace(); }
            }
        }
        return false;
    }

    public BigDecimal getTotalRevenue() {
        String sql = "SELECT COALESCE(SUM(amount), 0) FROM payments";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                return rs.getBigDecimal(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return BigDecimal.ZERO;
    }

    private Invoice mapInvoice(ResultSet rs) throws SQLException {
        Invoice inv = new Invoice();
        inv.setInvoiceId(rs.getInt("invoice_id"));
        inv.setInvoiceNumber(rs.getString("invoice_number"));
        inv.setPatientId(rs.getInt("patient_id"));
        inv.setPatientName(rs.getString("patient_name"));
        inv.setPatientEmail(rs.getString("patient_email"));
        inv.setPatientPhone(rs.getString("patient_phone"));
        int appt = rs.getInt("appointment_id");
        if (!rs.wasNull()) inv.setAppointmentId(appt);
        int adm = rs.getInt("admission_id");
        if (!rs.wasNull()) inv.setAdmissionId(adm);
        inv.setTotalAmount(rs.getBigDecimal("total_amount"));
        inv.setPaidAmount(rs.getBigDecimal("paid_amount"));
        inv.setBalance(rs.getBigDecimal("balance"));
        inv.setStatus(rs.getString("status"));
        inv.setDueDate(rs.getDate("due_date"));
        inv.setCreatedAt(rs.getTimestamp("created_at"));
        inv.setUpdatedAt(rs.getTimestamp("updated_at"));
        return inv;
    }
}
