-- CareSync Seed Data
USE caresync_db;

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
