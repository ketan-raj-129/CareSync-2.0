-- =========================================================================
-- CareSync 2.0 Centralized Hospital Management System
-- Complete Standalone Database Initialization & Full Seed Script
-- =========================================================================

SET FOREIGN_KEY_CHECKS = 0;
CREATE DATABASE IF NOT EXISTS caresync_db;
USE caresync_db;

-- CareSync 2.0 Full Database Setup Script



-- CareSync Database Schema & Initial Seed Data


-- 1. Users Table
CREATE TABLE IF NOT EXISTS users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    phone VARCHAR(20),
    role ENUM('ADMIN', 'DOCTOR', 'PATIENT') NOT NULL,
    status ENUM('ACTIVE', 'INACTIVE') DEFAULT 'ACTIVE',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 2. Doctors Table
CREATE TABLE IF NOT EXISTS doctors (
    doctor_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL UNIQUE,
    specialization VARCHAR(100) NOT NULL,
    qualification VARCHAR(100) NOT NULL,
    experience_years INT DEFAULT 0,
    consultation_fee DECIMAL(10,2) DEFAULT 0.00,
    bio TEXT,
    CONSTRAINT fk_doctor_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 3. Patients Table
CREATE TABLE IF NOT EXISTS patients (
    patient_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL UNIQUE,
    date_of_birth DATE,
    gender VARCHAR(20),
    address TEXT,
    blood_group VARCHAR(10),
    CONSTRAINT fk_patient_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 4. Doctor Availability Table
CREATE TABLE IF NOT EXISTS doctor_availability (
    availability_id INT AUTO_INCREMENT PRIMARY KEY,
    doctor_id INT NOT NULL,
    available_date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    is_available BOOLEAN DEFAULT TRUE,
    CONSTRAINT fk_avail_doctor FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 5. Appointments Table
CREATE TABLE IF NOT EXISTS appointments (
    appointment_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    appointment_date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    reason TEXT,
    status ENUM('PENDING', 'CONFIRMED', 'COMPLETED', 'CANCELLED') DEFAULT 'PENDING',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_appt_patient FOREIGN KEY (patient_id) REFERENCES patients(patient_id) ON DELETE CASCADE,
    CONSTRAINT fk_appt_doctor FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 6. Medical Records Table
CREATE TABLE IF NOT EXISTS medical_records (
    record_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    appointment_id INT,
    diagnosis TEXT NOT NULL,
    prescription TEXT NOT NULL,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_record_patient FOREIGN KEY (patient_id) REFERENCES patients(patient_id) ON DELETE CASCADE,
    CONSTRAINT fk_record_doctor FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id) ON DELETE CASCADE,
    CONSTRAINT fk_record_appt FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 7. System Settings Table
CREATE TABLE IF NOT EXISTS system_settings (
    setting_id INT AUTO_INCREMENT PRIMARY KEY,
    setting_key VARCHAR(50) UNIQUE NOT NULL,
    setting_value TEXT NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Default Settings
INSERT INTO system_settings (setting_key, setting_value) VALUES
('hospital_name', 'CareSync Medical Center'),
('contact_email', 'contact@caresync.com'),
('contact_phone', '+1 (555) 234-5678'),
('hospital_address', '742 Evergreen Terrace, Medical District, Suite 100'),
('appointment_duration', '30')
ON DUPLICATE KEY UPDATE setting_value=VALUES(setting_value);


-- =========================================
-- Hospital Facility Expansion (Wards, Billing, Pharmacy, Lab)
-- =========================================

-- CareSync Hospital Management System Database Expansion Script

-- 1. Expand users.role ENUM to include hospital operational roles
ALTER TABLE users MODIFY COLUMN role ENUM('ADMIN', 'DOCTOR', 'PATIENT', 'PHARMACIST', 'LAB_TECHNICIAN', 'RECEPTIONIST') NOT NULL;

-- 2. Departments Table
CREATE TABLE IF NOT EXISTS departments (
    department_id INT AUTO_INCREMENT PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    head_doctor_id INT NULL,
    status ENUM('ACTIVE', 'INACTIVE') DEFAULT 'ACTIVE',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_dept_head FOREIGN KEY (head_doctor_id) REFERENCES doctors(doctor_id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 3. Medicines Inventory Table (Pharmacy Module)
CREATE TABLE IF NOT EXISTS medicines (
    medicine_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    category VARCHAR(100) NOT NULL,
    dosage_form VARCHAR(50) NOT NULL,
    stock_quantity INT NOT NULL DEFAULT 0,
    unit_price DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    expiry_date DATE NOT NULL,
    status ENUM('IN_STOCK', 'LOW_STOCK', 'OUT_OF_STOCK') DEFAULT 'IN_STOCK',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 4. Prescription Items (Doctor Consultation -> Pharmacy Dispensation)
CREATE TABLE IF NOT EXISTS prescription_items (
    item_id INT AUTO_INCREMENT PRIMARY KEY,
    record_id INT NOT NULL,
    medicine_id INT NULL,
    medicine_name VARCHAR(150) NOT NULL,
    dosage VARCHAR(100) NOT NULL,
    frequency VARCHAR(100) NOT NULL,
    duration_days INT NOT NULL DEFAULT 5,
    quantity INT NOT NULL DEFAULT 10,
    dispense_status ENUM('PENDING', 'DISPENSED') DEFAULT 'PENDING',
    dispensed_at TIMESTAMP NULL,
    CONSTRAINT fk_rx_record FOREIGN KEY (record_id) REFERENCES medical_records(record_id) ON DELETE CASCADE,
    CONSTRAINT fk_rx_med FOREIGN KEY (medicine_id) REFERENCES medicines(medicine_id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 5. Laboratory Tests Catalog
CREATE TABLE IF NOT EXISTS lab_tests (
    test_id INT AUTO_INCREMENT PRIMARY KEY,
    test_code VARCHAR(20) NOT NULL UNIQUE,
    test_name VARCHAR(150) NOT NULL,
    category VARCHAR(100) NOT NULL,
    price DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    normal_range VARCHAR(100) NULL,
    sample_type VARCHAR(50) NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 6. Laboratory Orders (Doctor Order -> Lab Tech Process -> Patient Result)
CREATE TABLE IF NOT EXISTS lab_orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    appointment_id INT NULL,
    test_id INT NOT NULL,
    order_date DATE NOT NULL,
    status ENUM('PENDING', 'IN_PROGRESS', 'COMPLETED', 'CANCELLED') DEFAULT 'PENDING',
    result_value TEXT NULL,
    technician_notes TEXT NULL,
    completed_at TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_lab_patient FOREIGN KEY (patient_id) REFERENCES patients(patient_id) ON DELETE CASCADE,
    CONSTRAINT fk_lab_doctor FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id) ON DELETE CASCADE,
    CONSTRAINT fk_lab_appt FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id) ON DELETE SET NULL,
    CONSTRAINT fk_lab_test FOREIGN KEY (test_id) REFERENCES lab_tests(test_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 7. Invoices (Billing & Financial Accounting)
CREATE TABLE IF NOT EXISTS invoices (
    invoice_id INT AUTO_INCREMENT PRIMARY KEY,
    invoice_number VARCHAR(50) NOT NULL UNIQUE,
    patient_id INT NOT NULL,
    appointment_id INT NULL,
    issue_date DATE NOT NULL,
    due_date DATE NOT NULL,
    total_amount DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    paid_amount DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    status ENUM('UNPAID', 'PARTIALLY_PAID', 'PAID') DEFAULT 'UNPAID',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_inv_patient FOREIGN KEY (patient_id) REFERENCES patients(patient_id) ON DELETE CASCADE,
    CONSTRAINT fk_inv_appt FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 8. Invoice Line Items
CREATE TABLE IF NOT EXISTS invoice_items (
    invoice_item_id INT AUTO_INCREMENT PRIMARY KEY,
    invoice_id INT NOT NULL,
    item_type ENUM('CONSULTATION', 'PHARMACY', 'LAB_TEST', 'ROOM', 'OTHER') NOT NULL,
    description VARCHAR(255) NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    unit_price DECIMAL(10,2) NOT NULL,
    subtotal DECIMAL(10,2) NOT NULL,
    CONSTRAINT fk_item_invoice FOREIGN KEY (invoice_id) REFERENCES invoices(invoice_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 9. Invoice Payments
CREATE TABLE IF NOT EXISTS payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    invoice_id INT NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    payment_method ENUM('CASH', 'CREDIT_CARD', 'DEBIT_CARD', 'INSURANCE', 'ONLINE') DEFAULT 'CASH',
    transaction_reference VARCHAR(100) NULL,
    payment_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_pay_invoice FOREIGN KEY (invoice_id) REFERENCES invoices(invoice_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 10. Wards (Inpatient Hospital Admissions)
CREATE TABLE IF NOT EXISTS wards (
    ward_id INT AUTO_INCREMENT PRIMARY KEY,
    ward_name VARCHAR(100) NOT NULL UNIQUE,
    ward_type ENUM('GENERAL', 'ICU', 'MATERNITY', 'PEDIATRICS', 'SURGICAL', 'EMERGENCY') NOT NULL,
    capacity INT NOT NULL DEFAULT 10,
    daily_charge DECIMAL(10,2) NOT NULL DEFAULT 50.00,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 11. Beds
CREATE TABLE IF NOT EXISTS beds (
    bed_id INT AUTO_INCREMENT PRIMARY KEY,
    ward_id INT NOT NULL,
    bed_number VARCHAR(20) NOT NULL,
    status ENUM('AVAILABLE', 'OCCUPIED', 'MAINTENANCE') DEFAULT 'AVAILABLE',
    CONSTRAINT fk_bed_ward FOREIGN KEY (ward_id) REFERENCES wards(ward_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 12. Inpatient Admissions
CREATE TABLE IF NOT EXISTS admissions (
    admission_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    bed_id INT NOT NULL,
    admission_date DATE NOT NULL,
    discharge_date DATE NULL,
    reason TEXT NOT NULL,
    doctor_notes TEXT NULL,
    status ENUM('ADMITTED', 'DISCHARGED') DEFAULT 'ADMITTED',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_adm_patient FOREIGN KEY (patient_id) REFERENCES patients(patient_id) ON DELETE CASCADE,
    CONSTRAINT fk_adm_doctor FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id) ON DELETE CASCADE,
    CONSTRAINT fk_adm_bed FOREIGN KEY (bed_id) REFERENCES beds(bed_id) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 13. Centralized Notifications
CREATE TABLE IF NOT EXISTS notifications (
    notification_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    title VARCHAR(150) NOT NULL,
    message TEXT NOT NULL,
    type VARCHAR(50) DEFAULT 'INFO',
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_notif_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 14. Audit Logs
CREATE TABLE IF NOT EXISTS audit_logs (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NULL,
    action VARCHAR(100) NOT NULL,
    entity VARCHAR(50) NULL,
    entity_id INT NULL,
    details TEXT,
    ip_address VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_audit_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =========================================================================
-- SEED DATA FOR CENTRALIZED HOSPITAL MODULES
-- =========================================================================

-- Insert Operational Staff (Pharmacist, Lab Tech, Receptionist)
INSERT INTO users (full_name, email, password, phone, role, status) VALUES
('James Wilson (PharmD)', 'pharmacist@caresync.com', '$2a$10$kEXRppq71VXwCetelSKFU.uYk5GgEHHaKf2kbLdfhZ7Dh5mCoQqyO', '+1 555-0301', 'PHARMACIST', 'ACTIVE'),
('Clara Oswald (MLS)', 'lab@caresync.com', '$2a$10$kEXRppq71VXwCetelSKFU.uYk5GgEHHaKf2kbLdfhZ7Dh5mCoQqyO', '+1 555-0302', 'LAB_TECHNICIAN', 'ACTIVE'),
('Donna Noble (Front Desk)', 'reception@caresync.com', '$2a$10$kEXRppq71VXwCetelSKFU.uYk5GgEHHaKf2kbLdfhZ7Dh5mCoQqyO', '+1 555-0303', 'RECEPTIONIST', 'ACTIVE')
ON DUPLICATE KEY UPDATE full_name=VALUES(full_name);

-- Insert Hospital Departments
INSERT INTO departments (department_name, description, head_doctor_id, status) VALUES
('Cardiology', 'Specialized cardiovascular diagnostics, intensive cardiac care, and ECG telemetry.', 1, 'ACTIVE'),
('Dermatology', 'Clinical dermatological treatments, skin cancer evaluations, and cutaneous therapy.', 2, 'ACTIVE'),
('Pediatrics', 'Comprehensive newborn, infant, and child health care and preventative immunizations.', 3, 'ACTIVE'),
('Emergency & Trauma', '24/7 Level-1 trauma response, critical patient stabilization, and resuscitation.', 1, 'ACTIVE'),
('General Surgery', 'Elective, outpatient, and emergency surgical interventions.', 2, 'ACTIVE')
ON DUPLICATE KEY UPDATE description=VALUES(description);

-- Seed Pharmacy Medicines Inventory
INSERT INTO medicines (name, category, dosage_form, stock_quantity, unit_price, expiry_date, status) VALUES
('Amoxicillin 500mg', 'Antibiotic', 'Capsule', 250, 12.50, '2027-12-31', 'IN_STOCK'),
('Paracetamol 500mg', 'Analgesic', 'Tablet', 500, 4.00, '2028-06-30', 'IN_STOCK'),
('Amlodipine 5mg', 'Antihypertensive', 'Tablet', 180, 15.00, '2027-09-30', 'IN_STOCK'),
('Cetirizine 10mg', 'Antihistamine', 'Tablet', 220, 8.50, '2027-11-30', 'IN_STOCK'),
('Metformin 500mg', 'Antidiabetic', 'Tablet', 300, 10.00, '2028-01-31', 'IN_STOCK'),
('Omeprazole 20mg', 'Gastrointestinal', 'Capsule', 140, 14.00, '2027-08-15', 'IN_STOCK'),
('Ibuprofen 400mg', 'NSAID / Anti-inflammatory', 'Tablet', 45, 6.50, '2027-05-20', 'LOW_STOCK'),
('Atorvastatin 20mg', 'Cardiovascular', 'Tablet', 160, 22.00, '2028-03-25', 'IN_STOCK'),
('Azithromycin 250mg', 'Antibiotic', 'Tablet', 15, 18.00, '2027-04-10', 'LOW_STOCK'),
('Hydrocortisone 1% Cream', 'Dermatological', 'Cream', 90, 11.20, '2027-10-15', 'IN_STOCK')
ON DUPLICATE KEY UPDATE stock_quantity=VALUES(stock_quantity);

-- Seed Master Laboratory Tests Catalog
INSERT INTO lab_tests (test_code, test_name, category, price, normal_range, sample_type) VALUES
('LAB-CBC', 'Complete Blood Count (CBC)', 'Hematology', 35.00, 'WBC: 4.5-11.0 K/uL, RBC: 4.3-5.9 M/uL', 'Whole Blood (EDTA)'),
('LAB-LIPID', 'Comprehensive Lipid Panel', 'Biochemistry', 45.00, 'Total Chol < 200 mg/dL, HDL > 40 mg/dL', 'Serum'),
('LAB-FBG', 'Fasting Blood Glucose (FBG)', 'Biochemistry', 20.00, '70-99 mg/dL', 'Fluoride Plasma'),
('LAB-LFT', 'Liver Function Test (LFT)', 'Biochemistry', 55.00, 'ALT: 7-56 U/L, AST: 10-40 U/L', 'Serum'),
('LAB-UA', 'Urinalysis Routine & Microscopy', 'Pathology', 25.00, 'Color: Pale Yellow, pH: 5.0-7.5', 'Clean Catch Urine'),
('LAB-CXR', 'Chest X-Ray (Posteroanterior)', 'Radiology', 80.00, 'Clear lung fields, normal cardiothoracic ratio', 'Radiograph'),
('LAB-ECG', '12-Lead Electrocardiogram', 'Cardiology', 50.00, 'Normal sinus rhythm, HR 60-100 bpm', 'Electrophysiology')
ON DUPLICATE KEY UPDATE price=VALUES(price);

-- Seed Hospital Wards & Beds
INSERT INTO wards (ward_name, ward_type, capacity, daily_charge) VALUES
('Ward A - General Medical', 'GENERAL', 20, 60.00),
('Ward B - Intensive Care Unit (ICU)', 'ICU', 8, 350.00),
('Ward C - Pediatric Care', 'PEDIATRICS', 12, 90.00),
('Ward D - Surgical Recovery', 'SURGICAL', 15, 120.00)
ON DUPLICATE KEY UPDATE daily_charge=VALUES(daily_charge);

-- Seed Initial Beds for Ward A (General)
INSERT INTO beds (ward_id, bed_number, status)
SELECT ward_id, 'BED-A101', 'AVAILABLE' FROM wards WHERE ward_name LIKE 'Ward A%'
ON DUPLICATE KEY UPDATE status=VALUES(status);

INSERT INTO beds (ward_id, bed_number, status)
SELECT ward_id, 'BED-A102', 'OCCUPIED' FROM wards WHERE ward_name LIKE 'Ward A%'
ON DUPLICATE KEY UPDATE status=VALUES(status);

INSERT INTO beds (ward_id, bed_number, status)
SELECT ward_id, 'BED-A103', 'AVAILABLE' FROM wards WHERE ward_name LIKE 'Ward A%'
ON DUPLICATE KEY UPDATE status=VALUES(status);

-- Seed Initial Beds for Ward B (ICU)
INSERT INTO beds (ward_id, bed_number, status)
SELECT ward_id, 'ICU-B01', 'AVAILABLE' FROM wards WHERE ward_name LIKE 'Ward B%'
ON DUPLICATE KEY UPDATE status=VALUES(status);

INSERT INTO beds (ward_id, bed_number, status)
SELECT ward_id, 'ICU-B02', 'AVAILABLE' FROM wards WHERE ward_name LIKE 'Ward B%'
ON DUPLICATE KEY UPDATE status=VALUES(status);

-- Seed Sample Lab Order & Completed Result
INSERT INTO lab_orders (patient_id, doctor_id, appointment_id, test_id, order_date, status, result_value, technician_notes, completed_at)
SELECT 1, 1, 1, lt.test_id, CURDATE() - INTERVAL 4 DAY, 'COMPLETED',
'Total Cholesterol: 185 mg/dL (Normal: < 200). HDL: 48 mg/dL. LDL: 110 mg/dL. Triglycerides: 135 mg/dL.',
'Specimen collected fasting. Hemolysis index negative.', NOW() - INTERVAL 3 DAY
FROM lab_tests lt WHERE lt.test_code = 'LAB-LIPID'
LIMIT 1;

INSERT INTO lab_orders (patient_id, doctor_id, appointment_id, test_id, order_date, status)
SELECT 2, 2, NULL, lt.test_id, CURDATE(), 'PENDING'
FROM lab_tests lt WHERE lt.test_code = 'LAB-CBC'
LIMIT 1;

-- Seed Sample Prescription Items for existing Medical Record 1
INSERT INTO prescription_items (record_id, medicine_id, medicine_name, dosage, frequency, duration_days, quantity, dispense_status, dispensed_at)
SELECT mr.record_id, m.medicine_id, m.name, '5mg', 'Once daily in morning', 30, 30, 'DISPENSED', NOW() - INTERVAL 4 DAY
FROM medical_records mr, medicines m
WHERE mr.record_id = 1 AND m.name LIKE 'Amlodipine%'
LIMIT 1;

-- Seed Sample Inpatient Admission for Patient 1 in BED-A102
INSERT INTO admissions (patient_id, doctor_id, bed_id, admission_date, reason, doctor_notes, status)
SELECT 1, 1, b.bed_id, CURDATE() - INTERVAL 1 DAY, 'Acute hypertensive urgency stabilization and telemetry observation', 'BP stabilized on IV labetalol followed by oral amlodipine. Maintain continuous vitals.', 'ADMITTED'
FROM beds b WHERE b.bed_number = 'BED-A102'
LIMIT 1;

-- Seed Sample Invoices
INSERT INTO invoices (invoice_number, patient_id, appointment_id, issue_date, due_date, total_amount, paid_amount, status)
VALUES
('INV-2026-001', 1, 1, CURDATE() - INTERVAL 4 DAY, CURDATE() + INTERVAL 26 DAY, 180.00, 180.00, 'PAID'),
('INV-2026-002', 2, NULL, CURDATE(), CURDATE() + INTERVAL 30 DAY, 130.00, 0.00, 'UNPAID')
ON DUPLICATE KEY UPDATE total_amount=VALUES(total_amount);

-- Seed Line Items for Invoice 1
INSERT INTO invoice_items (invoice_id, item_type, description, quantity, unit_price, subtotal)
SELECT invoice_id, 'CONSULTATION', 'Cardiology Outpatient Consultation (Dr. Sarah Jenkins)', 1, 120.00, 120.00
FROM invoices WHERE invoice_number = 'INV-2026-001';

INSERT INTO invoice_items (invoice_id, item_type, description, quantity, unit_price, subtotal)
SELECT invoice_id, 'LAB_TEST', 'Comprehensive Lipid Panel (LAB-LIPID)', 1, 45.00, 45.00
FROM invoices WHERE invoice_number = 'INV-2026-001';

INSERT INTO invoice_items (invoice_id, item_type, description, quantity, unit_price, subtotal)
SELECT invoice_id, 'PHARMACY', 'Amlodipine 5mg (30 Tablets)', 1, 15.00, 15.00
FROM invoices WHERE invoice_number = 'INV-2026-001';

-- Seed Payment for Invoice 1
INSERT INTO payments (invoice_id, amount, payment_method, transaction_reference)
SELECT invoice_id, 180.00, 'CREDIT_CARD', 'TXN-CARD-992140'
FROM invoices WHERE invoice_number = 'INV-2026-001';


-- =========================================
-- Initial Seed Accounts & Baseline Data
-- =========================================

-- CareSync Seed Data

-- BCrypt hash for "Demo@123"
-- Generated via standard BCrypt with cost 10: $2a$10$5j2W4U88L2c8G8hBv5Jpne0qM1rU3x2S/1f9T/6FmK/P4J.0M7e/S or similar.
-- We also support automated seeding in DBInitializer.java for full reliability!

-- Insert Admin
INSERT INTO users (full_name, email, password, phone, role, status) VALUES
('System Administrator', 'admin@caresync.com', '$2a$10$kEXRppq71VXwCetelSKFU.uYk5GgEHHaKf2kbLdfhZ7Dh5mCoQqyO', '+1 555-0100', 'ADMIN', 'ACTIVE')
ON DUPLICATE KEY UPDATE full_name=VALUES(full_name);

-- Insert Doctors (Users)
INSERT INTO users (full_name, email, password, phone, role, status) VALUES
('Dr. Sarah Jenkins', 'doctor1@caresync.com', '$2a$10$kEXRppq71VXwCetelSKFU.uYk5GgEHHaKf2kbLdfhZ7Dh5mCoQqyO', '+1 555-0101', 'DOCTOR', 'ACTIVE'),
('Dr. Michael Chang', 'doctor2@caresync.com', '$2a$10$kEXRppq71VXwCetelSKFU.uYk5GgEHHaKf2kbLdfhZ7Dh5mCoQqyO', '+1 555-0102', 'DOCTOR', 'ACTIVE'),
('Dr. Emily Rodriguez', 'doctor3@caresync.com', '$2a$10$kEXRppq71VXwCetelSKFU.uYk5GgEHHaKf2kbLdfhZ7Dh5mCoQqyO', '+1 555-0103', 'DOCTOR', 'ACTIVE')
ON DUPLICATE KEY UPDATE full_name=VALUES(full_name);

-- Insert Doctor Details
INSERT INTO doctors (user_id, specialization, qualification, experience_years, consultation_fee, bio)
SELECT user_id, 'Cardiology', 'MD, FACC - Harvard Medical School', 12, 120.00, 'Board-certified cardiologist specializing in cardiovascular health, preventative cardiology, and hypertension management.'
FROM users WHERE email = 'doctor1@caresync.com'
ON DUPLICATE KEY UPDATE specialization=VALUES(specialization);

INSERT INTO doctors (user_id, specialization, qualification, experience_years, consultation_fee, bio)
SELECT user_id, 'Dermatology', 'MD - Johns Hopkins University', 8, 95.00, 'Experienced dermatologist focused on medical dermatology, acne therapy, eczema, and skin cancer screening.'
FROM users WHERE email = 'doctor2@caresync.com'
ON DUPLICATE KEY UPDATE specialization=VALUES(specialization);

INSERT INTO doctors (user_id, specialization, qualification, experience_years, consultation_fee, bio)
SELECT user_id, 'Pediatrics', 'MD, FAAP - Stanford University', 10, 85.00, 'Dedicated pediatrician committed to child wellness, developmental milestones, pediatric allergies, and routine checkups.'
FROM users WHERE email = 'doctor3@caresync.com'
ON DUPLICATE KEY UPDATE specialization=VALUES(specialization);

-- Insert Patients (Users)
INSERT INTO users (full_name, email, password, phone, role, status) VALUES
('John Doe', 'patient1@caresync.com', '$2a$10$kEXRppq71VXwCetelSKFU.uYk5GgEHHaKf2kbLdfhZ7Dh5mCoQqyO', '+1 555-0201', 'PATIENT', 'ACTIVE'),
('Jane Smith', 'patient2@caresync.com', '$2a$10$kEXRppq71VXwCetelSKFU.uYk5GgEHHaKf2kbLdfhZ7Dh5mCoQqyO', '+1 555-0202', 'PATIENT', 'ACTIVE'),
('Robert Johnson', 'patient3@caresync.com', '$2a$10$kEXRppq71VXwCetelSKFU.uYk5GgEHHaKf2kbLdfhZ7Dh5mCoQqyO', '+1 555-0203', 'PATIENT', 'ACTIVE'),
('Alice Williams', 'patient4@caresync.com', '$2a$10$kEXRppq71VXwCetelSKFU.uYk5GgEHHaKf2kbLdfhZ7Dh5mCoQqyO', '+1 555-0204', 'PATIENT', 'ACTIVE'),
('David Brown', 'patient5@caresync.com', '$2a$10$kEXRppq71VXwCetelSKFU.uYk5GgEHHaKf2kbLdfhZ7Dh5mCoQqyO', '+1 555-0205', 'PATIENT', 'ACTIVE')
ON DUPLICATE KEY UPDATE full_name=VALUES(full_name);

-- Insert Patient Details
INSERT INTO patients (user_id, date_of_birth, gender, address, blood_group)
SELECT user_id, '1988-04-12', 'Male', '124 Oak Street, Springfield', 'O+'
FROM users WHERE email = 'patient1@caresync.com'
ON DUPLICATE KEY UPDATE blood_group=VALUES(blood_group);

INSERT INTO patients (user_id, date_of_birth, gender, address, blood_group)
SELECT user_id, '1992-09-25', 'Female', '456 Maple Avenue, Springfield', 'A+'
FROM users WHERE email = 'patient2@caresync.com'
ON DUPLICATE KEY UPDATE blood_group=VALUES(blood_group);

INSERT INTO patients (user_id, date_of_birth, gender, address, blood_group)
SELECT user_id, '1975-11-03', 'Male', '789 Pine Road, Springfield', 'B+'
FROM users WHERE email = 'patient3@caresync.com'
ON DUPLICATE KEY UPDATE blood_group=VALUES(blood_group);

INSERT INTO patients (user_id, date_of_birth, gender, address, blood_group)
SELECT user_id, '1998-02-18', 'Female', '321 Elm Street, Springfield', 'AB+'
FROM users WHERE email = 'patient4@caresync.com'
ON DUPLICATE KEY UPDATE blood_group=VALUES(blood_group);

INSERT INTO patients (user_id, date_of_birth, gender, address, blood_group)
SELECT user_id, '1983-07-30', 'Male', '654 Cedar Boulevard, Springfield', 'O-'
FROM users WHERE email = 'patient5@caresync.com'
ON DUPLICATE KEY UPDATE blood_group=VALUES(blood_group);

-- Seed Doctor Availability (Current/Future dates)
INSERT INTO doctor_availability (doctor_id, available_date, start_time, end_time, is_available)
SELECT d.doctor_id, CURDATE() + INTERVAL 1 DAY, '09:00:00', '09:30:00', TRUE
FROM doctors d JOIN users u ON d.user_id = u.user_id WHERE u.email = 'doctor1@caresync.com';

INSERT INTO doctor_availability (doctor_id, available_date, start_time, end_time, is_available)
SELECT d.doctor_id, CURDATE() + INTERVAL 1 DAY, '10:00:00', '10:30:00', TRUE
FROM doctors d JOIN users u ON d.user_id = u.user_id WHERE u.email = 'doctor1@caresync.com';

INSERT INTO doctor_availability (doctor_id, available_date, start_time, end_time, is_available)
SELECT d.doctor_id, CURDATE() + INTERVAL 2 DAY, '14:00:00', '14:30:00', TRUE
FROM doctors d JOIN users u ON d.user_id = u.user_id WHERE u.email = 'doctor2@caresync.com';

INSERT INTO doctor_availability (doctor_id, available_date, start_time, end_time, is_available)
SELECT d.doctor_id, CURDATE() + INTERVAL 2 DAY, '15:00:00', '15:30:00', TRUE
FROM doctors d JOIN users u ON d.user_id = u.user_id WHERE u.email = 'doctor3@caresync.com';

-- Seed Sample Appointments
INSERT INTO appointments (patient_id, doctor_id, appointment_date, start_time, end_time, reason, status)
SELECT p.patient_id, d.doctor_id, CURDATE() - INTERVAL 5 DAY, '09:00:00', '09:30:00', 'Routine cardiac health review and blood pressure check', 'COMPLETED'
FROM patients p JOIN users up ON p.user_id = up.user_id AND up.email = 'patient1@caresync.com'
CROSS JOIN doctors d JOIN users ud ON d.user_id = ud.user_id AND ud.email = 'doctor1@caresync.com';

INSERT INTO appointments (patient_id, doctor_id, appointment_date, start_time, end_time, reason, status)
SELECT p.patient_id, d.doctor_id, CURDATE() + INTERVAL 1 DAY, '09:00:00', '09:30:00', 'Follow-up consultation on ECG results', 'CONFIRMED'
FROM patients p JOIN users up ON p.user_id = up.user_id AND up.email = 'patient1@caresync.com'
CROSS JOIN doctors d JOIN users ud ON d.user_id = ud.user_id AND ud.email = 'doctor1@caresync.com';

INSERT INTO appointments (patient_id, doctor_id, appointment_date, start_time, end_time, reason, status)
SELECT p.patient_id, d.doctor_id, CURDATE() + INTERVAL 2 DAY, '14:00:00', '14:30:00', 'Persistent skin rash and allergy consultation', 'PENDING'
FROM patients p JOIN users up ON p.user_id = up.user_id AND up.email = 'patient2@caresync.com'
CROSS JOIN doctors d JOIN users ud ON d.user_id = ud.user_id AND ud.email = 'doctor2@caresync.com';

-- Seed Medical Record for completed appointment
INSERT INTO medical_records (patient_id, doctor_id, appointment_id, diagnosis, prescription, notes)
SELECT a.patient_id, a.doctor_id, a.appointment_id, 'Mild Stage 1 Essential Hypertension', 'Amlodipine 5mg once daily in morning. Low-sodium diet.', 'Patient advised to maintain daily blood pressure log and schedule follow-up in 4 weeks.'
FROM appointments a
WHERE a.status = 'COMPLETED'
LIMIT 1;


-- Additional Specialized Physicians
INSERT INTO users (full_name, email, password, phone, role, status) VALUES
('Dr. Leonard McCoy', 'doctor4@caresync.com', '$2a$10$kEXRppq71VXwCetelSKFU.uYk5GgEHHaKf2kbLdfhZ7Dh5mCoQqyO', '+1 555-0104', 'DOCTOR', 'ACTIVE'),
('Dr. Gregory House', 'doctor5@caresync.com', '$2a$10$kEXRppq71VXwCetelSKFU.uYk5GgEHHaKf2kbLdfhZ7Dh5mCoQqyO', '+1 555-0105', 'DOCTOR', 'ACTIVE')
ON DUPLICATE KEY UPDATE full_name=VALUES(full_name);

INSERT INTO doctors (user_id, specialization, qualification, experience_years, consultation_fee, bio)
SELECT user_id, 'Emergency Medicine', 'MD - Johns Hopkins Medicine', 15, 140.00, 'Chief of trauma care, emergency medicine triage specialist, and resuscitation director.'
FROM users WHERE email = 'doctor4@caresync.com'
ON DUPLICATE KEY UPDATE specialization=VALUES(specialization);

INSERT INTO doctors (user_id, specialization, qualification, experience_years, consultation_fee, bio)
SELECT user_id, 'Internal Medicine & Diagnostics', 'MD - Oxford University', 20, 160.00, 'Board-certified diagnostician specializing in complex multisystem pathology and infectious diseases.'
FROM users WHERE email = 'doctor5@caresync.com'
ON DUPLICATE KEY UPDATE specialization=VALUES(specialization);


-- Additional Inpatient Beds
INSERT INTO beds (ward_id, bed_number, status) VALUES
(1, 'BED-A103', 'AVAILABLE'),
(1, 'BED-A104', 'AVAILABLE'),
(1, 'BED-A105', 'AVAILABLE'),
(2, 'ICU-02', 'AVAILABLE'),
(2, 'ICU-03', 'AVAILABLE'),
(3, 'SURG-302', 'AVAILABLE'),
(3, 'SURG-303', 'AVAILABLE'),
(4, 'PED-402', 'AVAILABLE')
ON DUPLICATE KEY UPDATE status=VALUES(status);


-- Baseline System Audit Logs
INSERT INTO audit_logs (user_id, action, entity, entity_id, details, ip_address) VALUES
(1, 'SYSTEM_STARTUP', 'SYSTEM', 1, 'CareSync Hospital Platform initialized with multi-department modules.', '127.0.0.1'),
(1, 'ADMIT_PATIENT', 'ADMISSION', 1, 'Admitted patient John Doe to General Medical Wing Bed BED-A101.', '192.168.1.10'),
(2, 'ORDER_LAB_TEST', 'LAB_ORDER', 1, 'Ordered Complete Blood Count (CBC) test for patient John Doe.', '192.168.1.25'),
(11, 'UPDATE_LAB_STATUS', 'LAB_ORDER', 1, 'Specimen collected by Laboratory technician Clara Oswald.', '192.168.1.40'),
(11, 'COMPLETE_LAB_TEST', 'LAB_ORDER', 1, 'Laboratory analysis certified and published to Patient EHR.', '192.168.1.40'),
(10, 'DISPENSE_MEDICINE', 'PRESCRIPTION_ITEM', 1, 'Dispensed 10x Amoxicillin 500mg from Pharmacy stock.', '192.168.1.35'),
(12, 'CREATE_INVOICE', 'INVOICE', 1, 'Generated outpatient consultation and diagnostic invoice.', '192.168.1.15'),
(12, 'RECORD_PAYMENT', 'PAYMENT', 1, 'Received 50.00 payment via Card for invoice #1.', '192.168.1.15');

SET FOREIGN_KEY_CHECKS = 1;

