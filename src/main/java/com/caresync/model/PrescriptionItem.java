package com.caresync.model;

import java.io.Serializable;
import java.sql.Timestamp;

public class PrescriptionItem implements Serializable {
    private static final long serialVersionUID = 1L;

    private int itemId;
    private int recordId;
    private Integer medicineId;
    private String medicineName;
    private String dosage;
    private String frequency;
    private String duration;
    private String instructions;
    private int quantity;
    private boolean dispensed;
    private Timestamp dispensedAt;
    private Integer dispensedBy;
    private String dispensedByName;

    public PrescriptionItem() {}

    public int getItemId() { return itemId; }
    public void setItemId(int itemId) { this.itemId = itemId; }

    public int getRecordId() { return recordId; }
    public void setRecordId(int recordId) { this.recordId = recordId; }

    public Integer getMedicineId() { return medicineId; }
    public void setMedicineId(Integer medicineId) { this.medicineId = medicineId; }

    public String getMedicineName() { return medicineName; }
    public void setMedicineName(String medicineName) { this.medicineName = medicineName; }

    public String getDosage() { return dosage; }
    public void setDosage(String dosage) { this.dosage = dosage; }

    public String getFrequency() { return frequency; }
    public void setFrequency(String frequency) { this.frequency = frequency; }

    public String getDuration() { return duration; }
    public void setDuration(String duration) { this.duration = duration; }

    public String getInstructions() { return instructions; }
    public void setInstructions(String instructions) { this.instructions = instructions; }

    public int getQuantity() { return quantity; }
    public void setQuantity(int quantity) { this.quantity = quantity; }

    public boolean isDispensed() { return dispensed; }
    public void setDispensed(boolean dispensed) { this.dispensed = dispensed; }

    public Timestamp getDispensedAt() { return dispensedAt; }
    public void setDispensedAt(Timestamp dispensedAt) { this.dispensedAt = dispensedAt; }

    public Integer getDispensedBy() { return dispensedBy; }
    public void setDispensedBy(Integer dispensedBy) { this.dispensedBy = dispensedBy; }

    public String getDispensedByName() { return dispensedByName; }
    public void setDispensedByName(String dispensedByName) { this.dispensedByName = dispensedByName; }
}
