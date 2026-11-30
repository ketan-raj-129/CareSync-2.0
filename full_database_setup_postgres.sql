-- =========================================================================
-- CareSync 2.0 Centralized Hospital Management System
-- Complete PostgreSQL / Neon Initialization & Full Seed Script
-- =========================================================================

-- 1. Users Table
CREATE TABLE IF NOT EXISTS users (
    user_id SERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    phone VARCHAR(20),
    role VARCHAR(50) NOT NULL,
    status VARCHAR(20) DEFAULT 'ACTIVE',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Doctors Table
CREATE TABLE IF NOT EXISTS doctors (
    doctor_id SERIAL PRIMARY KEY,
    user_id INT NOT NULL UNIQUE,
    specialization VARCHAR(100) NOT NULL,
    qualification VARCHAR(100) NOT NULL,
    experience_years INT DEFAULT 0,
    consultation_fee DECIMAL(10,2) DEFAULT 0.00,
    bio TEXT,
    CONSTRAINT fk_doctor_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- 3. Patients Table
CREATE TABLE IF NOT EXISTS patients (
    patient_id SERIAL PRIMARY KEY,
    user_id INT NOT NULL UNIQUE,
    date_of_birth DATE,
    gender VARCHAR(20),
    address TEXT,
    blood_group VARCHAR(10),
    CONSTRAINT fk_patient_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- 4. Doctor Availability Table
CREATE TABLE IF NOT EXISTS doctor_availability (
    availability_id SERIAL PRIMARY KEY,
    doctor_id INT NOT NULL,
    available_date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    is_available BOOLEAN DEFAULT TRUE,
    CONSTRAINT fk_avail_doctor FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id) ON DELETE CASCADE
);

-- 5. Appointments Table
CREATE TABLE IF NOT EXISTS appointments (
    appointment_id SERIAL PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    appointment_date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    reason TEXT,
    status VARCHAR(30) DEFAULT 'PENDING',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_appt_patient FOREIGN KEY (patient_id) REFERENCES patients(patient_id) ON DELETE CASCADE,
    CONSTRAINT fk_appt_doctor FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id) ON DELETE CASCADE
);

-- 6. Medical Records Table
CREATE TABLE IF NOT EXISTS medical_records (
    record_id SERIAL PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    appointment_id INT,
    diagnosis TEXT NOT NULL,
    prescription TEXT,
    notes TEXT,
    record_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_record_patient FOREIGN KEY (patient_id) REFERENCES patients(patient_id) ON DELETE CASCADE,
    CONSTRAINT fk_record_doctor FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id) ON DELETE CASCADE,
    CONSTRAINT fk_record_appt FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id) ON DELETE SET NULL
);

-- 7. System Settings Table
CREATE TABLE IF NOT EXISTS system_settings (
    setting_id SERIAL PRIMARY KEY,
    setting_key VARCHAR(50) UNIQUE NOT NULL,
    setting_value TEXT NOT NULL
);

-- 8. Departments Table
CREATE TABLE IF NOT EXISTS departments (
    department_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    head_doctor_id INT NULL,
    status VARCHAR(20) DEFAULT 'ACTIVE',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_dept_head FOREIGN KEY (head_doctor_id) REFERENCES doctors(doctor_id) ON DELETE SET NULL
);

-- 9. Wards Table
CREATE TABLE IF NOT EXISTS wards (
    ward_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    ward_type VARCHAR(50) NOT NULL,
    department_id INT NULL,
    total_beds INT DEFAULT 0,
    daily_rate DECIMAL(10,2) DEFAULT 0.00,
    floor_number INT DEFAULT 1,
    status VARCHAR(20) DEFAULT 'ACTIVE',
    CONSTRAINT fk_ward_dept FOREIGN KEY (department_id) REFERENCES departments(department_id) ON DELETE SET NULL
);

-- 10. Beds Table
CREATE TABLE IF NOT EXISTS beds (
    bed_id SERIAL PRIMARY KEY,
    ward_id INT NOT NULL,
    bed_number VARCHAR(20) NOT NULL,
    status VARCHAR(30) DEFAULT 'AVAILABLE',
    current_patient_id INT NULL,
    CONSTRAINT uq_ward_bed UNIQUE (ward_id, bed_number),
    CONSTRAINT fk_bed_ward FOREIGN KEY (ward_id) REFERENCES wards(ward_id) ON DELETE CASCADE,
    CONSTRAINT fk_bed_patient FOREIGN KEY (current_patient_id) REFERENCES patients(patient_id) ON DELETE SET NULL
);

-- 11. Patient Admissions Table
CREATE TABLE IF NOT EXISTS admissions (
    admission_id SERIAL PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    bed_id INT NOT NULL,
    admission_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    discharge_date TIMESTAMP NULL,
    reason TEXT,
    doctor_notes TEXT,
    discharge_summary TEXT,
    status VARCHAR(30) DEFAULT 'ADMITTED',
    CONSTRAINT fk_adm_patient FOREIGN KEY (patient_id) REFERENCES patients(patient_id) ON DELETE CASCADE,
    CONSTRAINT fk_adm_doctor FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id) ON DELETE CASCADE,
    CONSTRAINT fk_adm_bed FOREIGN KEY (bed_id) REFERENCES beds(bed_id) ON DELETE CASCADE
);

-- 12. Medicines Table
CREATE TABLE IF NOT EXISTS medicines (
    medicine_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    category VARCHAR(50) NOT NULL,
    stock_quantity INT DEFAULT 0,
    unit_price DECIMAL(10,2) NOT NULL,
    dosage VARCHAR(50),
    expiry_date DATE,
    status VARCHAR(20) DEFAULT 'ACTIVE'
);

-- 13. Prescriptions Table
CREATE TABLE IF NOT EXISTS prescription_items (
    item_id SERIAL PRIMARY KEY,
    record_id INT NOT NULL,
    medicine_id INT NOT NULL,
    medicine_name VARCHAR(100),
    dosage VARCHAR(50),
    frequency VARCHAR(50),
    duration_days INT DEFAULT 7,
    quantity INT DEFAULT 1,
    dispense_status VARCHAR(20) DEFAULT 'PENDING',
    dispensed_at TIMESTAMP NULL,
    dispensed_by INT NULL,
    CONSTRAINT fk_pi_record FOREIGN KEY (record_id) REFERENCES medical_records(record_id) ON DELETE CASCADE,
    CONSTRAINT fk_pi_medicine FOREIGN KEY (medicine_id) REFERENCES medicines(medicine_id) ON DELETE CASCADE
);

-- 14. Lab Tests Table
CREATE TABLE IF NOT EXISTS lab_tests (
    test_id SERIAL PRIMARY KEY,
    test_name VARCHAR(100) NOT NULL UNIQUE,
    test_code VARCHAR(20) NOT NULL UNIQUE,
    price DECIMAL(10,2) NOT NULL,
    description TEXT,
    status VARCHAR(20) DEFAULT 'ACTIVE'
);

-- 15. Lab Test Orders Table
CREATE TABLE IF NOT EXISTS lab_orders (
    order_id SERIAL PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    appointment_id INT NULL,
    test_id INT NOT NULL,
    order_date DATE NOT NULL,
    status VARCHAR(20) DEFAULT 'PENDING',
    result_value TEXT NULL,
    technician_notes TEXT NULL,
    completed_at TIMESTAMP NULL,
    technician_id INT NULL,
    CONSTRAINT fk_lo_patient FOREIGN KEY (patient_id) REFERENCES patients(patient_id) ON DELETE CASCADE,
    CONSTRAINT fk_lo_doctor FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id) ON DELETE CASCADE,
    CONSTRAINT fk_lo_test FOREIGN KEY (test_id) REFERENCES lab_tests(test_id) ON DELETE CASCADE
);

-- 16. Invoices Table
CREATE TABLE IF NOT EXISTS invoices (
    invoice_id SERIAL PRIMARY KEY,
    invoice_number VARCHAR(50) NOT NULL UNIQUE,
    patient_id INT NOT NULL,
    appointment_id INT NULL,
    admission_id INT NULL,
    issue_date DATE NOT NULL,
    due_date DATE NOT NULL,
    total_amount DECIMAL(10,2) NOT NULL,
    paid_amount DECIMAL(10,2) DEFAULT 0.00,
    status VARCHAR(20) DEFAULT 'UNPAID',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_inv_patient FOREIGN KEY (patient_id) REFERENCES patients(patient_id) ON DELETE CASCADE
);

-- 17. Invoice Line Items Table
CREATE TABLE IF NOT EXISTS invoice_items (
    item_id SERIAL PRIMARY KEY,
    invoice_id INT NOT NULL,
    item_type VARCHAR(50) NOT NULL,
    description VARCHAR(200) NOT NULL,
    quantity INT DEFAULT 1,
    unit_price DECIMAL(10,2) NOT NULL,
    subtotal DECIMAL(10,2) NOT NULL,
    CONSTRAINT fk_ii_invoice FOREIGN KEY (invoice_id) REFERENCES invoices(invoice_id) ON DELETE CASCADE
);

-- 18. Payments Table
CREATE TABLE IF NOT EXISTS payments (
    payment_id SERIAL PRIMARY KEY,
    invoice_id INT NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    payment_method VARCHAR(50) NOT NULL,
    payment_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    transaction_ref VARCHAR(100),
    CONSTRAINT fk_pay_invoice FOREIGN KEY (invoice_id) REFERENCES invoices(invoice_id) ON DELETE CASCADE
);

-- 19. Audit Logs Table
CREATE TABLE IF NOT EXISTS audit_logs (
    log_id SERIAL PRIMARY KEY,
    user_id INT NULL,
    action VARCHAR(50) NOT NULL,
    entity VARCHAR(50) NULL,
    entity_id INT NULL,
    details TEXT,
    ip_address VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_audit_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE SET NULL
);

-- 20. Patient Feedback Table
CREATE TABLE IF NOT EXISTS patient_feedback (
    feedback_id SERIAL PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NULL,
    rating INT NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comments TEXT,
    is_anonymous BOOLEAN DEFAULT FALSE,
    status VARCHAR(20) DEFAULT 'APPROVED',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_fb_patient FOREIGN KEY (patient_id) REFERENCES patients(patient_id) ON DELETE CASCADE,
    CONSTRAINT fk_fb_doctor FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id) ON DELETE SET NULL
);


-- =========================================================================
-- SEED DATA (STRICT TOPOLOGICAL DEPENDENCY ORDER)
-- =========================================================================

-- STEP 1: Users (Admin, Doctors, Patients, Staff)
INSERT INTO users (full_name, email, password, phone, role, status) VALUES
('System Administrator', 'admin@caresync.com', '$2a$10$kEXRppq71VXwCetelSKFU.uYk5GgEHHaKf2kbLdfhZ7Dh5mCoQqyO', '+1 555-0100', 'ADMIN', 'ACTIVE'),
('Dr. Sarah Jenkins', 'doctor1@caresync.com', '$2a$10$kEXRppq71VXwCetelSKFU.uYk5GgEHHaKf2kbLdfhZ7Dh5mCoQqyO', '+1 555-0101', 'DOCTOR', 'ACTIVE'),
('Dr. Michael Chang', 'doctor2@caresync.com', '$2a$10$kEXRppq71VXwCetelSKFU.uYk5GgEHHaKf2kbLdfhZ7Dh5mCoQqyO', '+1 555-0102', 'DOCTOR', 'ACTIVE'),
('Dr. Emily Rodriguez', 'doctor3@caresync.com', '$2a$10$kEXRppq71VXwCetelSKFU.uYk5GgEHHaKf2kbLdfhZ7Dh5mCoQqyO', '+1 555-0103', 'DOCTOR', 'ACTIVE'),
('Dr. Leonard McCoy', 'doctor4@caresync.com', '$2a$10$kEXRppq71VXwCetelSKFU.uYk5GgEHHaKf2kbLdfhZ7Dh5mCoQqyO', '+1 555-0104', 'DOCTOR', 'ACTIVE'),
('Dr. Gregory House', 'doctor5@caresync.com', '$2a$10$kEXRppq71VXwCetelSKFU.uYk5GgEHHaKf2kbLdfhZ7Dh5mCoQqyO', '+1 555-0105', 'DOCTOR', 'ACTIVE'),
('John Doe', 'patient1@caresync.com', '$2a$10$kEXRppq71VXwCetelSKFU.uYk5GgEHHaKf2kbLdfhZ7Dh5mCoQqyO', '+1 555-0201', 'PATIENT', 'ACTIVE'),
('Jane Smith', 'patient2@caresync.com', '$2a$10$kEXRppq71VXwCetelSKFU.uYk5GgEHHaKf2kbLdfhZ7Dh5mCoQqyO', '+1 555-0202', 'PATIENT', 'ACTIVE'),
('Robert Johnson', 'patient3@caresync.com', '$2a$10$kEXRppq71VXwCetelSKFU.uYk5GgEHHaKf2kbLdfhZ7Dh5mCoQqyO', '+1 555-0203', 'PATIENT', 'ACTIVE'),
('Alice Williams', 'patient4@caresync.com', '$2a$10$kEXRppq71VXwCetelSKFU.uYk5GgEHHaKf2kbLdfhZ7Dh5mCoQqyO', '+1 555-0204', 'PATIENT', 'ACTIVE'),
('David Brown', 'patient5@caresync.com', '$2a$10$kEXRppq71VXwCetelSKFU.uYk5GgEHHaKf2kbLdfhZ7Dh5mCoQqyO', '+1 555-0205', 'PATIENT', 'ACTIVE'),
('James Wilson (PharmD)', 'pharmacist@caresync.com', '$2a$10$kEXRppq71VXwCetelSKFU.uYk5GgEHHaKf2kbLdfhZ7Dh5mCoQqyO', '+1 555-0301', 'PHARMACIST', 'ACTIVE'),
('Clara Oswald (MLS)', 'lab@caresync.com', '$2a$10$kEXRppq71VXwCetelSKFU.uYk5GgEHHaKf2kbLdfhZ7Dh5mCoQqyO', '+1 555-0302', 'LAB_TECHNICIAN', 'ACTIVE'),
('Donna Noble (Front Desk)', 'reception@caresync.com', '$2a$10$kEXRppq71VXwCetelSKFU.uYk5GgEHHaKf2kbLdfhZ7Dh5mCoQqyO', '+1 555-0303', 'RECEPTIONIST', 'ACTIVE')
ON CONFLICT (email) DO NOTHING;

-- STEP 2: Doctors (Referencing users)
INSERT INTO doctors (user_id, specialization, qualification, experience_years, consultation_fee, bio)
SELECT user_id, 'Cardiology', 'MD, FACC - Harvard Medical School', 12, 120.00, 'Board-certified cardiologist specializing in cardiovascular health, preventative cardiology, and hypertension management.'
FROM users WHERE email = 'doctor1@caresync.com'
ON CONFLICT (user_id) DO NOTHING;

INSERT INTO doctors (user_id, specialization, qualification, experience_years, consultation_fee, bio)
SELECT user_id, 'Dermatology', 'MD - Johns Hopkins University', 8, 95.00, 'Experienced dermatologist focused on medical dermatology, acne therapy, eczema, and skin cancer screening.'
FROM users WHERE email = 'doctor2@caresync.com'
ON CONFLICT (user_id) DO NOTHING;

INSERT INTO doctors (user_id, specialization, qualification, experience_years, consultation_fee, bio)
SELECT user_id, 'Pediatrics', 'MD, FAAP - Stanford University', 10, 85.00, 'Dedicated pediatrician committed to child wellness, developmental milestones, pediatric allergies, and routine checkups.'
FROM users WHERE email = 'doctor3@caresync.com'
ON CONFLICT (user_id) DO NOTHING;

INSERT INTO doctors (user_id, specialization, qualification, experience_years, consultation_fee, bio)
SELECT user_id, 'Emergency Medicine', 'MD - Johns Hopkins Medicine', 15, 140.00, 'Chief of trauma care, emergency medicine triage specialist, and resuscitation director.'
FROM users WHERE email = 'doctor4@caresync.com'
ON CONFLICT (user_id) DO NOTHING;

INSERT INTO doctors (user_id, specialization, qualification, experience_years, consultation_fee, bio)
SELECT user_id, 'Internal Medicine & Diagnostics', 'MD - Oxford University', 20, 160.00, 'Board-certified diagnostician specializing in complex multisystem pathology and infectious diseases.'
FROM users WHERE email = 'doctor5@caresync.com'
ON CONFLICT (user_id) DO NOTHING;

-- STEP 3: Patients (Referencing users)
INSERT INTO patients (user_id, date_of_birth, gender, address, blood_group)
SELECT user_id, '1988-04-12', 'Male', '124 Oak Street, Springfield', 'O+'
FROM users WHERE email = 'patient1@caresync.com'
ON CONFLICT (user_id) DO NOTHING;

INSERT INTO patients (user_id, date_of_birth, gender, address, blood_group)
SELECT user_id, '1992-09-23', 'Female', '456 Maple Avenue, Springfield', 'A+'
FROM users WHERE email = 'patient2@caresync.com'
ON CONFLICT (user_id) DO NOTHING;

INSERT INTO patients (user_id, date_of_birth, gender, address, blood_group)
SELECT user_id, '1975-11-05', 'Male', '789 Pine Road, Springfield', 'B+'
FROM users WHERE email = 'patient3@caresync.com'
ON CONFLICT (user_id) DO NOTHING;

INSERT INTO patients (user_id, date_of_birth, gender, address, blood_group)
SELECT user_id, '1998-02-18', 'Female', '321 Elm Street, Springfield', 'AB+'
FROM users WHERE email = 'patient4@caresync.com'
ON CONFLICT (user_id) DO NOTHING;

INSERT INTO patients (user_id, date_of_birth, gender, address, blood_group)
SELECT user_id, '1983-07-30', 'Male', '654 Cedar Boulevard, Springfield', 'O-'
FROM users WHERE email = 'patient5@caresync.com'
ON CONFLICT (user_id) DO NOTHING;

-- STEP 4: Departments (Referencing doctors)
INSERT INTO departments (name, description, head_doctor_id, status) VALUES
('Cardiology', 'Specialized cardiovascular diagnostics, intensive cardiac care, and ECG telemetry.', 1, 'ACTIVE'),
('Dermatology', 'Clinical dermatological treatments, skin cancer evaluations, and cutaneous therapy.', 2, 'ACTIVE'),
('Pediatrics', 'Comprehensive newborn, infant, and child health care and preventative immunizations.', 3, 'ACTIVE'),
('Emergency & Trauma', '24/7 Level-1 trauma response, acute critical care triage, and surgical stabilization.', 4, 'ACTIVE'),
('Internal Medicine & Pathology', 'Advanced multi-system diagnostic evaluations, hematology, and clinical consultations.', 5, 'ACTIVE')
ON CONFLICT (name) DO NOTHING;

-- STEP 5: Wards & Beds (Referencing departments)
INSERT INTO wards (name, ward_type, department_id, total_beds, daily_rate, floor_number, status) VALUES
('Ward A - Cardiac Care', 'ICU', 1, 4, 250.00, 2, 'ACTIVE'),
('Ward B - General Medicine', 'GENERAL', 5, 6, 80.00, 1, 'ACTIVE'),
('Ward C - Pediatric Wing', 'PEDIATRIC', 3, 3, 110.00, 3, 'ACTIVE')
ON CONFLICT (name) DO NOTHING;

INSERT INTO beds (ward_id, bed_number, status) VALUES
(1, 'CCU-101', 'AVAILABLE'),
(1, 'CCU-102', 'OCCUPIED'),
(1, 'CCU-103', 'AVAILABLE'),
(1, 'CCU-104', 'AVAILABLE'),
(2, 'GEN-201', 'AVAILABLE'),
(2, 'GEN-202', 'AVAILABLE'),
(2, 'GEN-203', 'MAINTENANCE'),
(2, 'GEN-204', 'AVAILABLE'),
(2, 'GEN-205', 'AVAILABLE'),
(2, 'GEN-206', 'AVAILABLE'),
(3, 'PED-301', 'AVAILABLE'),
(3, 'PED-302', 'AVAILABLE'),
(3, 'PED-303', 'AVAILABLE')
ON CONFLICT DO NOTHING;

-- STEP 6: Medicines & Lab Tests
INSERT INTO medicines (name, category, stock_quantity, unit_price, dosage, expiry_date, status) VALUES
('Amoxicillin 500mg', 'Antibiotic', 150, 12.50, 'Capsule', CURRENT_DATE + INTERVAL '365 days', 'ACTIVE'),
('Atorvastatin 20mg', 'Cardiovascular', 85, 24.00, 'Tablet', CURRENT_DATE + INTERVAL '400 days', 'ACTIVE'),
('Metformin 850mg', 'Antidiabetic', 200, 8.75, 'Tablet', CURRENT_DATE + INTERVAL '500 days', 'ACTIVE'),
('Paracetamol 650mg', 'Analgesic', 300, 3.20, 'Tablet', CURRENT_DATE + INTERVAL '600 days', 'ACTIVE'),
('Amlodipine 5mg', 'Cardiovascular', 95, 14.50, 'Tablet', CURRENT_DATE + INTERVAL '450 days', 'ACTIVE'),
('Omeprazole 20mg', 'Gastrointestinal', 120, 11.00, 'Capsule', CURRENT_DATE + INTERVAL '300 days', 'ACTIVE'),
('Azithromycin 250mg', 'Antibiotic', 8, 18.00, 'Tablet', CURRENT_DATE + INTERVAL '180 days', 'ACTIVE'),
('Salbutamol Inhaler 100mcg', 'Respiratory', 5, 32.50, 'Inhaler', CURRENT_DATE + INTERVAL '200 days', 'ACTIVE')
ON CONFLICT (name) DO NOTHING;

INSERT INTO lab_tests (test_name, test_code, price, description, status) VALUES
('Complete Blood Count (CBC)', 'LAB-CBC', 35.00, 'Measures red and white blood cells, platelets, hemoglobin, and hematocrit levels.', 'ACTIVE'),
('Comprehensive Lipid Profile', 'LAB-LIPID', 45.00, 'Measures total cholesterol, HDL, LDL, and triglycerides.', 'ACTIVE'),
('Basic Metabolic Panel (BMP)', 'LAB-BMP', 55.00, 'Evaluates kidney function, blood glucose, and electrolyte balance.', 'ACTIVE'),
('Hemoglobin A1c (HbA1c)', 'LAB-A1C', 40.00, 'Measures 3-month average blood sugar control for diabetic monitoring.', 'ACTIVE'),
('Liver Function Test (LFT)', 'LAB-LFT', 50.00, 'Assesses liver enzymes including ALT, AST, ALP, and bilirubin.', 'ACTIVE')
ON CONFLICT (test_code) DO NOTHING;

-- STEP 7: System Settings
INSERT INTO system_settings (setting_key, setting_value) VALUES
('hospital_name', 'CareSync Medical Center'),
('contact_email', 'contact@caresync.com'),
('contact_phone', '+1 (555) 234-5678'),
('hospital_address', '742 Evergreen Terrace, Medical District, Suite 100'),
('appointment_duration', '30')
ON CONFLICT (setting_key) DO UPDATE SET setting_value = EXCLUDED.setting_value;

-- STEP 8: Doctor Availability
INSERT INTO doctor_availability (doctor_id, available_date, start_time, end_time, is_available)
SELECT d.doctor_id, CURRENT_DATE + INTERVAL '1 day', '09:00:00', '09:30:00', TRUE
FROM doctors d JOIN users u ON d.user_id = u.user_id WHERE u.email = 'doctor1@caresync.com';

INSERT INTO doctor_availability (doctor_id, available_date, start_time, end_time, is_available)
SELECT d.doctor_id, CURRENT_DATE + INTERVAL '1 day', '10:00:00', '10:30:00', TRUE
FROM doctors d JOIN users u ON d.user_id = u.user_id WHERE u.email = 'doctor1@caresync.com';

INSERT INTO doctor_availability (doctor_id, available_date, start_time, end_time, is_available)
SELECT d.doctor_id, CURRENT_DATE + INTERVAL '2 days', '14:00:00', '14:30:00', TRUE
FROM doctors d JOIN users u ON d.user_id = u.user_id WHERE u.email = 'doctor2@caresync.com';

INSERT INTO doctor_availability (doctor_id, available_date, start_time, end_time, is_available)
SELECT d.doctor_id, CURRENT_DATE + INTERVAL '2 days', '15:00:00', '15:30:00', TRUE
FROM doctors d JOIN users u ON d.user_id = u.user_id WHERE u.email = 'doctor3@caresync.com';

-- STEP 9: Appointments
INSERT INTO appointments (patient_id, doctor_id, appointment_date, start_time, end_time, reason, status)
SELECT p.patient_id, d.doctor_id, CURRENT_DATE - INTERVAL '5 days', '09:00:00', '09:30:00', 'Routine cardiac health review and blood pressure check', 'COMPLETED'
FROM patients p JOIN users up ON p.user_id = up.user_id AND up.email = 'patient1@caresync.com'
CROSS JOIN doctors d JOIN users ud ON d.user_id = ud.user_id AND ud.email = 'doctor1@caresync.com';

INSERT INTO appointments (patient_id, doctor_id, appointment_date, start_time, end_time, reason, status)
SELECT p.patient_id, d.doctor_id, CURRENT_DATE + INTERVAL '1 day', '09:00:00', '09:30:00', 'Follow-up consultation on ECG results', 'CONFIRMED'
FROM patients p JOIN users up ON p.user_id = up.user_id AND up.email = 'patient1@caresync.com'
CROSS JOIN doctors d JOIN users ud ON d.user_id = ud.user_id AND ud.email = 'doctor1@caresync.com';

INSERT INTO appointments (patient_id, doctor_id, appointment_date, start_time, end_time, reason, status)
SELECT p.patient_id, d.doctor_id, CURRENT_DATE + INTERVAL '2 days', '14:00:00', '14:30:00', 'Persistent skin rash and allergy consultation', 'PENDING'
FROM patients p JOIN users up ON p.user_id = up.user_id AND up.email = 'patient2@caresync.com'
CROSS JOIN doctors d JOIN users ud ON d.user_id = ud.user_id AND ud.email = 'doctor2@caresync.com';

-- STEP 10: Medical Records
INSERT INTO medical_records (patient_id, doctor_id, appointment_id, diagnosis, prescription, notes)
SELECT a.patient_id, a.doctor_id, a.appointment_id, 'Mild Stage 1 Essential Hypertension', 'Amlodipine 5mg once daily in morning. Low-sodium diet.', 'Patient advised to maintain daily blood pressure log and schedule follow-up in 4 weeks.'
FROM appointments a
WHERE a.status = 'COMPLETED'
LIMIT 1;

-- STEP 11: Admissions
INSERT INTO admissions (patient_id, doctor_id, bed_id, admission_date, reason, doctor_notes, status)
SELECT p.patient_id, d.doctor_id, b.bed_id, CURRENT_DATE - INTERVAL '1 day', 'Acute hypertensive urgency stabilization and telemetry observation', 'BP stabilized on oral amlodipine. Maintain continuous vitals.', 'ADMITTED'
FROM patients p JOIN users up ON p.user_id = up.user_id AND up.email = 'patient1@caresync.com'
CROSS JOIN doctors d JOIN users ud ON d.user_id = ud.user_id AND ud.email = 'doctor1@caresync.com'
CROSS JOIN beds b WHERE b.bed_number = 'CCU-102'
LIMIT 1;

-- STEP 12: Invoices
INSERT INTO invoices (invoice_number, patient_id, appointment_id, issue_date, due_date, total_amount, paid_amount, status)
SELECT 'INV-2026-001', p.patient_id, 1, CURRENT_DATE - INTERVAL '4 days', CURRENT_DATE + INTERVAL '26 days', 180.00, 180.00, 'PAID'
FROM patients p JOIN users u ON p.user_id = u.user_id WHERE u.email = 'patient1@caresync.com'
ON CONFLICT (invoice_number) DO NOTHING;

INSERT INTO invoices (invoice_number, patient_id, appointment_id, issue_date, due_date, total_amount, paid_amount, status)
SELECT 'INV-2026-002', p.patient_id, NULL, CURRENT_DATE, CURRENT_DATE + INTERVAL '30 days', 130.00, 0.00, 'UNPAID'
FROM patients p JOIN users u ON p.user_id = u.user_id WHERE u.email = 'patient2@caresync.com'
ON CONFLICT (invoice_number) DO NOTHING;

INSERT INTO invoice_items (invoice_id, item_type, description, quantity, unit_price, subtotal)
SELECT invoice_id, 'CONSULTATION', 'Cardiology Outpatient Consultation (Dr. Sarah Jenkins)', 1, 120.00, 120.00
FROM invoices WHERE invoice_number = 'INV-2026-001';

INSERT INTO invoice_items (invoice_id, item_type, description, quantity, unit_price, subtotal)
SELECT invoice_id, 'LAB_TEST', 'Comprehensive Lipid Panel (LAB-LIPID)', 1, 60.00, 60.00
FROM invoices WHERE invoice_number = 'INV-2026-001';

-- STEP 13: Lab Orders & Prescriptions
INSERT INTO lab_orders (patient_id, doctor_id, appointment_id, test_id, order_date, status, result_value, technician_notes, completed_at)
SELECT p.patient_id, d.doctor_id, 1, lt.test_id, CURRENT_DATE - INTERVAL '4 days', 'COMPLETED',
'Total Cholesterol: 185 mg/dL (Normal: < 200). HDL: 48 mg/dL. LDL: 110 mg/dL. Triglycerides: 135 mg/dL.',
'Specimen collected fasting. Hemolysis index negative.', NOW() - INTERVAL '3 days'
FROM patients p JOIN users up ON p.user_id = up.user_id AND up.email = 'patient1@caresync.com'
CROSS JOIN doctors d JOIN users ud ON d.user_id = ud.user_id AND ud.email = 'doctor1@caresync.com'
CROSS JOIN lab_tests lt WHERE lt.test_code = 'LAB-LIPID'
LIMIT 1;

INSERT INTO prescription_items (record_id, medicine_id, medicine_name, dosage, frequency, duration_days, quantity, dispense_status, dispensed_at)
SELECT mr.record_id, m.medicine_id, m.name, '5mg', 'Once daily in morning', 30, 30, 'DISPENSED', NOW() - INTERVAL '4 days'
FROM medical_records mr, medicines m
WHERE mr.record_id = 1 AND m.name LIKE 'Amlodipine%'
LIMIT 1;

-- STEP 14: Audit Logs & Feedback
INSERT INTO audit_logs (user_id, action, entity, entity_id, details, ip_address) VALUES
(1, 'SYSTEM_STARTUP', 'SYSTEM', 1, 'CareSync Hospital Platform initialized on Neon PostgreSQL.', '127.0.0.1'),
(1, 'ADMIT_PATIENT', 'ADMISSION', 1, 'Admitted patient John Doe to Cardiac Care Ward Bed CCU-102.', '192.168.1.10'),
(2, 'ORDER_LAB_TEST', 'LAB_ORDER', 1, 'Ordered Comprehensive Lipid Profile for patient John Doe.', '192.168.1.25'),
(12, 'CREATE_INVOICE', 'INVOICE', 1, 'Generated outpatient consultation and diagnostic invoice INV-2026-001.', '192.168.1.15');

INSERT INTO patient_feedback (patient_id, doctor_id, rating, comments, is_anonymous, status)
SELECT p.patient_id, d.doctor_id, 5, 'Exceptional care and clear explanations regarding my blood pressure treatment plan.', FALSE, 'APPROVED'
FROM patients p JOIN users up ON p.user_id = up.user_id AND up.email = 'patient1@caresync.com'
CROSS JOIN doctors d JOIN users ud ON d.user_id = ud.user_id AND ud.email = 'doctor1@caresync.com'
LIMIT 1;
