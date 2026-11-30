package com.caresync.model;

import java.io.Serializable;
import java.math.BigDecimal;

public class InvoiceItem implements Serializable {
    private static final long serialVersionUID = 1L;

    private int itemId;
    private int invoiceId;
    private String itemType; // CONSULTATION, LAB_TEST, PHARMACY, ROOM_CHARGE, OTHER
    private String description;
    private int quantity;
    private BigDecimal unitPrice;
    private BigDecimal totalPrice;

    public InvoiceItem() {}

    public InvoiceItem(int invoiceId, String itemType, String description, int quantity, BigDecimal unitPrice, BigDecimal totalPrice) {
        this.invoiceId = invoiceId;
        this.itemType = itemType;
        this.description = description;
        this.quantity = quantity;
        this.unitPrice = unitPrice;
        this.totalPrice = totalPrice;
    }

    public int getItemId() { return itemId; }
    public void setItemId(int itemId) { this.itemId = itemId; }

    public int getInvoiceId() { return invoiceId; }
    public void setInvoiceId(int invoiceId) { this.invoiceId = invoiceId; }

    public String getItemType() { return itemType; }
    public void setItemType(String itemType) { this.itemType = itemType; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public int getQuantity() { return quantity; }
    public void setQuantity(int quantity) { this.quantity = quantity; }

    public BigDecimal getUnitPrice() { return unitPrice; }
    public void setUnitPrice(BigDecimal unitPrice) { this.unitPrice = unitPrice; }

    public BigDecimal getTotalPrice() { return totalPrice; }
    public void setTotalPrice(BigDecimal totalPrice) { this.totalPrice = totalPrice; }
}
