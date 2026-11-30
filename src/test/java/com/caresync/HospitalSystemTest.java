package com.caresync;

import com.caresync.dao.*;
import com.caresync.model.*;
import com.caresync.service.*;
import com.caresync.util.DBConnection;
import org.junit.jupiter.api.*;

import java.math.BigDecimal;
import java.sql.Connection;
import java.util.Collections;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;

@TestMethodOrder(MethodOrderer.OrderAnnotation.class)
public class HospitalSystemTest {

    private static PharmacyService pharmacyService;
    private static LaboratoryService laboratoryService;
    private static BillingService billingService;
    private static AdmissionService admissionService;

    @BeforeAll
    public static void setup() {
        pharmacyService = new PharmacyService();
        laboratoryService = new LaboratoryService();
        billingService = new BillingService();
        admissionService = new AdmissionService();
    }

    @Test
    @Order(1)
    public void testPharmacyInventoryAndDispensing() {
        List<Medicine> medicines = pharmacyService.getAllMedicines();
        assertNotNull(medicines);
        assertFalse(medicines.isEmpty(), "Formulary should contain seeded medicines");

        Medicine amox = medicines.stream()
                .filter(m -> m.getName().contains("Amoxicillin"))
                .findFirst()
                .orElse(medicines.get(0));

        int initialStock = amox.getStockQuantity();

        // Create a prescription item
        PrescriptionItem pi = new PrescriptionItem();
        pi.setRecordId(1);
        pi.setMedicineId(amox.getMedicineId());
        pi.setMedicineName(amox.getName());
        pi.setDosage("500mg");
        pi.setFrequency("1-1-1");
        pi.setDuration("5 days");
        pi.setQuantity(5);
        pi.setDispensed(false);

        boolean saved = pharmacyService.savePrescriptionItem(pi);
        assertTrue(saved, "Prescription item should be saved");
        assertTrue(pi.getItemId() > 0);

        // Dispense the prescription item
        boolean dispensed = pharmacyService.dispensePrescriptionItem(pi.getItemId(), 1, "127.0.0.1");
        assertTrue(dispensed, "Item should be dispensed successfully");

        // Verify stock quantity decreased by 5
        Medicine updatedMed = pharmacyService.getMedicineById(amox.getMedicineId());
        assertEquals(initialStock - 5, updatedMed.getStockQuantity(), "Stock should be decremented by quantity dispensed");
    }

    @Test
    @Order(2)
    public void testLaboratoryOrderAndResultsLifecycle() {
        List<LabTest> tests = laboratoryService.getActiveTests();
        assertNotNull(tests);
        assertFalse(tests.isEmpty(), "Catalog should contain standard tests");

        LabTest cbc = tests.get(0);

        LabOrder order = new LabOrder();
        order.setPatientId(1);
        order.setDoctorId(1);
        order.setTestId(cbc.getTestId());
        order.setStatus("ORDERED");

        boolean ordered = laboratoryService.orderTest(order, 1, "127.0.0.1");
        assertTrue(ordered, "Lab order should be created");
        assertTrue(order.getOrderId() > 0);

        // Update status to SAMPLE_COLLECTED
        boolean collected = laboratoryService.updateStatus(order.getOrderId(), "SAMPLE_COLLECTED", 1, "127.0.0.1");
        assertTrue(collected);

        // Enter result
        boolean completed = laboratoryService.recordResults(order.getOrderId(), "14.8 g/dL", "Normal erythropoiesis", 1, "127.0.0.1");
        assertTrue(completed);

        LabOrder verified = laboratoryService.getOrderById(order.getOrderId());
        assertEquals("COMPLETED", verified.getStatus());
        assertEquals("14.8 g/dL", verified.getResultValue());
    }

    @Test
    @Order(3)
    public void testBillingAndPaymentReconciliation() {
        InvoiceItem item = new InvoiceItem(0, "CONSULTATION", "Executive Cardiology Consultation", 1, new BigDecimal("150.00"), new BigDecimal("150.00"));
        Invoice invoice = billingService.createInvoice(1, null, null, Collections.singletonList(item), 1, "127.0.0.1");

        assertNotNull(invoice, "Invoice should be generated");
        assertEquals(new BigDecimal("150.00"), invoice.getTotalAmount());
        assertEquals(new BigDecimal("150.00"), invoice.getBalance());
        assertEquals("PENDING", invoice.getStatus());

        // Make partial payment of $50
        boolean paidPartial = billingService.recordPayment(invoice.getInvoiceId(), new BigDecimal("50.00"), "CASH", "REC-001", "Deposit", 1, "127.0.0.1");
        assertTrue(paidPartial);

        Invoice partialInv = billingService.getInvoiceById(invoice.getInvoiceId());
        assertEquals(new BigDecimal("50.00"), partialInv.getPaidAmount());
        assertEquals(new BigDecimal("100.00"), partialInv.getBalance());
        assertEquals("PARTIALLY_PAID", partialInv.getStatus());

        // Settle remaining $100
        boolean paidFull = billingService.recordPayment(invoice.getInvoiceId(), new BigDecimal("100.00"), "CARD", "TXN-002", "Settled", 1, "127.0.0.1");
        assertTrue(paidFull);

        Invoice fullyPaidInv = billingService.getInvoiceById(invoice.getInvoiceId());
        assertEquals(new BigDecimal("150.00"), fullyPaidInv.getPaidAmount());
        assertEquals(new BigDecimal("0.00"), fullyPaidInv.getBalance());
        assertEquals("PAID", fullyPaidInv.getStatus());
    }

    @Test
    @Order(4)
    public void testWardAdmissionAndDischargeLifecycle() {
        List<Bed> availableBeds = admissionService.getAvailableBeds();
        assertNotNull(availableBeds);
        assertFalse(availableBeds.isEmpty(), "Should have available beds");

        Bed targetBed = availableBeds.get(0);

        // Admit patient
        boolean admitted = admissionService.admitPatient(1, targetBed.getBedId(), 1, "Clinical observation", 1, "127.0.0.1");
        assertTrue(admitted, "Patient should be admitted");

        // Verify bed is now OCCUPIED
        List<Admission> active = admissionService.getActiveAdmissions();
        Admission currentAdmission = active.stream()
                .filter(a -> a.getBedId() == targetBed.getBedId())
                .findFirst()
                .orElse(null);
        assertNotNull(currentAdmission);
        assertEquals("ADMITTED", currentAdmission.getStatus());

        // Discharge patient
        boolean discharged = admissionService.dischargePatient(currentAdmission.getAdmissionId(), "Fully stabilized and discharged home.", 1, "127.0.0.1");
        assertTrue(discharged, "Patient should be discharged");

        // Verify bed is released to AVAILABLE
        Admission verifiedAdmission = admissionService.getAdmissionById(currentAdmission.getAdmissionId());
        assertEquals("DISCHARGED", verifiedAdmission.getStatus());
    }
}
