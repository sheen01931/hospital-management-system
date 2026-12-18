-- ============================================================
-- HOSPITAL MANAGEMENT DATABASE SYSTEM
-- MySQL 8.0+ | InnoDB | utf8mb4
-- Run this whole script in MySQL Workbench.
-- The data are fictional sample data for an academic project.
-- ============================================================

DROP DATABASE IF EXISTS hospital_management;
CREATE DATABASE hospital_management
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE hospital_management;

-- 1. DEPARTMENTS
CREATE TABLE departments (
    department_id INT AUTO_INCREMENT PRIMARY KEY,
    department_name VARCHAR(80) NOT NULL UNIQUE,
    location VARCHAR(80),
    phone VARCHAR(20)
) ENGINE=InnoDB;

-- 2. DOCTORS
CREATE TABLE doctors (
    doctor_id INT AUTO_INCREMENT PRIMARY KEY,
    department_id INT NOT NULL,
    doctor_name VARCHAR(100) NOT NULL,
    specialty VARCHAR(100) NOT NULL,
    phone VARCHAR(20) UNIQUE,
    consultation_fee DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    CONSTRAINT chk_doctor_fee CHECK (consultation_fee >= 0),
    CONSTRAINT fk_doctor_department
      FOREIGN KEY (department_id) REFERENCES departments(department_id)
      ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 3. PATIENTS
CREATE TABLE patients (
    patient_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_name VARCHAR(100) NOT NULL,
    gender VARCHAR(20),
    date_of_birth DATE,
    phone VARCHAR(20) UNIQUE,
    email VARCHAR(120) UNIQUE,
    address VARCHAR(255),
    registered_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- 4. APPOINTMENTS
CREATE TABLE appointments (
    appointment_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    appointment_datetime DATETIME NOT NULL,
    reason VARCHAR(255),
    appointment_status ENUM('Scheduled','Completed','Cancelled') NOT NULL DEFAULT 'Scheduled',
    CONSTRAINT uq_doctor_appointment UNIQUE (doctor_id, appointment_datetime),
    CONSTRAINT fk_appointment_patient
      FOREIGN KEY (patient_id) REFERENCES patients(patient_id)
      ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_appointment_doctor
      FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id)
      ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 5. MEDICAL RECORDS
CREATE TABLE medical_records (
    record_id INT AUTO_INCREMENT PRIMARY KEY,
    appointment_id INT NOT NULL UNIQUE,
    diagnosis VARCHAR(255) NOT NULL,
    treatment_notes TEXT,
    record_date DATE NOT NULL,
    CONSTRAINT fk_record_appointment
      FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id)
      ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 6. PRESCRIPTIONS
CREATE TABLE prescriptions (
    prescription_id INT AUTO_INCREMENT PRIMARY KEY,
    record_id INT NOT NULL,
    medicine_name VARCHAR(120) NOT NULL,
    dosage VARCHAR(80) NOT NULL,
    frequency VARCHAR(80),
    duration_days INT NOT NULL,
    CONSTRAINT chk_prescription_duration CHECK (duration_days > 0),
    CONSTRAINT fk_prescription_record
      FOREIGN KEY (record_id) REFERENCES medical_records(record_id)
      ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 7. BILLS
CREATE TABLE bills (
    bill_id INT AUTO_INCREMENT PRIMARY KEY,
    appointment_id INT NOT NULL UNIQUE,
    consultation_fee DECIMAL(10,2) NOT NULL,
    medicine_charge DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    total_amount DECIMAL(10,2) GENERATED ALWAYS AS
      (consultation_fee + medicine_charge) STORED,
    payment_status ENUM('Unpaid','Paid','Partially Paid') NOT NULL DEFAULT 'Unpaid',
    bill_date DATE NOT NULL,
    CONSTRAINT chk_bill_consultation CHECK (consultation_fee >= 0),
    CONSTRAINT chk_bill_medicine CHECK (medicine_charge >= 0),
    CONSTRAINT fk_bill_appointment
      FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id)
      ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ---------------- SAMPLE DATA ----------------
INSERT INTO departments (department_name, location, phone) VALUES
('Cardiology','Block A, Floor 2','025-88001001'),
('Neurology','Block A, Floor 3','025-88001002'),
('Pediatrics','Block B, Floor 1','025-88001003'),
('Orthopedics','Block B, Floor 2','025-88001004'),
('General Medicine','Block C, Floor 1','025-88001005');

INSERT INTO doctors (department_id, doctor_name, specialty, phone, consultation_fee) VALUES
(1,'Dr. Li Wei','Cardiologist','13800001001',180.00),
(1,'Dr. Chen Min','Cardiac Specialist','13800001002',200.00),
(2,'Dr. Wang Jun','Neurologist','13800001003',220.00),
(2,'Dr. Zhao Lin','Neurology Specialist','13800001004',190.00),
(3,'Dr. Sun Mei','Pediatrician','13800001005',150.00),
(3,'Dr. Liu Fang','Child Health','13800001006',130.00),
(4,'Dr. Yang Bo','Orthopedic Surgeon','13800001007',210.00),
(5,'Dr. Zhang Yu','General Physician','13800001008',100.00);

INSERT INTO patients (patient_name, gender, date_of_birth, phone, email, address) VALUES
('Amina Rahman','Female','2002-04-12','13900002001','amina@example.com','Nanjing, Jiangsu'),
('Hasan Karim','Male','1999-08-20','13900002002','hasan@example.com','Nanjing, Jiangsu'),
('Mei Zhang','Female','1988-02-03','13900002003','mei@example.com','Suzhou, Jiangsu'),
('Arif Hossain','Male','2001-11-15','13900002004','arif@example.com','Nanjing, Jiangsu'),
('Lina Chen','Female','2015-06-22','13900002005','lina@example.com','Nanjing, Jiangsu'),
('Omar Ali','Male','1975-09-09','13900002006','omar@example.com','Zhenjiang, Jiangsu'),
('Sara Ahmed','Female','1995-01-30','13900002007','sara@example.com','Nanjing, Jiangsu'),
('David Wu','Male','1982-12-01','13900002008','david@example.com','Yangzhou, Jiangsu'),
('Nadia Islam','Female','2003-07-18','13900002009','nadia@example.com','Nanjing, Jiangsu'),
('Rafiq Chowdhury','Male','1968-03-25','13900002010','rafiq@example.com','Nanjing, Jiangsu'),
('Jing Liu','Female','1992-10-10','13900002011','jing@example.com','Suzhou, Jiangsu'),
('Imran Khan','Male','2000-05-05','13900002012','imran@example.com','Nanjing, Jiangsu');

INSERT INTO appointments
(patient_id, doctor_id, appointment_datetime, reason, appointment_status) VALUES
(1,1,'2026-12-01 09:00:00','Chest discomfort','Completed'),
(2,8,'2026-12-01 10:00:00','Fever and cough','Completed'),
(3,3,'2026-12-02 09:30:00','Recurring headache','Completed'),
(4,7,'2026-12-02 11:00:00','Knee pain','Completed'),
(5,5,'2026-12-03 09:00:00','Routine child check','Completed'),
(6,1,'2026-12-03 10:30:00','Blood pressure review','Completed'),
(7,8,'2026-12-04 14:00:00','General check-up','Completed'),
(8,7,'2026-12-05 09:00:00','Back pain','Completed'),
(9,4,'2026-12-06 10:00:00','Migraine','Completed'),
(10,2,'2026-12-07 09:30:00','Heart follow-up','Completed'),
(11,8,'2026-12-14 10:00:00','Annual check-up','Scheduled'),
(12,5,'2026-12-14 11:00:00','Seasonal allergy','Scheduled'),
(1,8,'2026-12-08 15:00:00','General consultation','Completed'),
(2,3,'2026-12-09 09:00:00','Headache follow-up','Cancelled'),
(3,7,'2026-12-15 13:00:00','Joint pain review','Scheduled');

INSERT INTO medical_records (appointment_id, diagnosis, treatment_notes, record_date) VALUES
(1,'Mild hypertension','Monitor blood pressure and reduce salt intake.','2026-12-01'),
(2,'Upper respiratory infection','Rest, fluids and follow-up if symptoms worsen.','2026-12-01'),
(3,'Tension headache','Hydration, rest and symptom monitoring.','2026-12-02'),
(4,'Knee strain','Avoid strenuous activity and attend follow-up.','2026-12-02'),
(5,'Healthy development','Routine examination; no major concern.','2026-12-03'),
(6,'Elevated blood pressure','Continue monitoring and return for review.','2026-12-03'),
(7,'Seasonal cold','Supportive care and rest.','2026-12-04'),
(8,'Lower back muscle strain','Gentle stretching and avoid heavy lifting.','2026-12-05'),
(9,'Migraine','Keep a symptom diary and avoid known triggers.','2026-12-06'),
(10,'Stable cardiac condition','Continue prescribed care and follow-up.','2026-12-07'),
(13,'Mild gastritis','Avoid irritating foods and monitor symptoms.','2026-12-08');

INSERT INTO prescriptions
(record_id, medicine_name, dosage, frequency, duration_days) VALUES
(1,'Amlodipine','5 mg','Once daily',30),
(2,'Paracetamol','500 mg','As needed, up to 3 times daily',3),
(2,'Cetirizine','10 mg','Once daily',5),
(3,'Ibuprofen','200 mg','As directed after food',3),
(4,'Topical pain relief','Apply a thin layer','Twice daily',5),
(5,'Vitamin D','400 IU','Once daily',30),
(6,'Amlodipine','5 mg','Once daily',30),
(7,'Paracetamol','500 mg','As needed',3),
(8,'Topical pain relief','Apply a thin layer','Twice daily',7),
(9,'Sumatriptan','As prescribed','At migraine onset',2),
(10,'Aspirin','As prescribed','Once daily',30),
(11,'Antacid','As prescribed','After meals',5);

INSERT INTO bills (appointment_id, consultation_fee, medicine_charge, payment_status, bill_date) VALUES
(1,180.00,35.00,'Paid','2026-12-01'),
(2,100.00,28.00,'Paid','2026-12-01'),
(3,220.00,18.00,'Paid','2026-12-02'),
(4,210.00,25.00,'Paid','2026-12-02'),
(5,150.00,20.00,'Paid','2026-12-03'),
(6,180.00,35.00,'Unpaid','2026-12-03'),
(7,100.00,15.00,'Paid','2026-12-04'),
(8,210.00,25.00,'Partially Paid','2026-12-05'),
(9,190.00,40.00,'Paid','2026-12-06'),
(10,200.00,30.00,'Paid','2026-12-07'),
(13,100.00,22.00,'Unpaid','2026-12-08');

-- ---------------- BASIC SQL EXPERIMENTS ----------------
-- 1. Display all patients
SELECT * FROM patients;

-- 2. Projection: show selected columns
SELECT patient_id, patient_name, phone FROM patients;

-- 3. DISTINCT: list patient cities/addresses
SELECT DISTINCT address FROM patients;

-- 4. Alias and calculated expression
SELECT doctor_name, consultation_fee,
       consultation_fee * 1.05 AS fee_with_5_percent
FROM doctors;

-- 5. WHERE
SELECT * FROM patients WHERE gender = 'Female';

-- 6. AND
SELECT * FROM appointments
WHERE appointment_status = 'Completed' AND doctor_id = 1;

-- 7. OR
SELECT * FROM appointments
WHERE appointment_status = 'Scheduled' OR appointment_status = 'Cancelled';

-- 8. NOT
SELECT * FROM appointments WHERE NOT appointment_status = 'Cancelled';

-- 9. BETWEEN
SELECT * FROM doctors WHERE consultation_fee BETWEEN 150 AND 210;

-- 10. IN
SELECT * FROM appointments WHERE appointment_status IN ('Scheduled','Completed');

-- 11. LIKE
SELECT * FROM patients WHERE patient_name LIKE 'A%';

-- 12. IS NULL
SELECT * FROM patients WHERE email IS NULL;

-- 13. ORDER BY
SELECT * FROM doctors ORDER BY consultation_fee DESC;

-- 14. LIMIT
SELECT * FROM patients ORDER BY patient_id LIMIT 5;

-- 15. COUNT
SELECT COUNT(*) AS total_patients FROM patients;

-- 16. UPDATE demonstration (reversible transaction)
START TRANSACTION;
UPDATE patients SET address = 'Temporary Test Address' WHERE patient_id = 1;
SELECT patient_id, address FROM patients WHERE patient_id = 1;
ROLLBACK;

-- 17. INSERT/DELETE demonstration (reversible transaction)
START TRANSACTION;
INSERT INTO patients (patient_name, gender, phone, email, address)
VALUES ('Temporary Test Patient','Other','13900002999','temp_test@example.com','Test');
SELECT * FROM patients WHERE email = 'temp_test@example.com';
DELETE FROM patients WHERE email = 'temp_test@example.com';
ROLLBACK;

-- ---------------- INTERMEDIATE SQL EXPERIMENTS ----------------
-- 18. INNER JOIN: doctors and departments
SELECT d.doctor_name, d.specialty, dep.department_name
FROM doctors d
INNER JOIN departments dep ON d.department_id = dep.department_id;

-- 19. Patient appointment list (multi-table JOIN)
SELECT a.appointment_id, p.patient_name, d.doctor_name,
       a.appointment_datetime, a.appointment_status
FROM appointments a
JOIN patients p ON a.patient_id = p.patient_id
JOIN doctors d ON a.doctor_id = d.doctor_id
ORDER BY a.appointment_datetime;

-- 20. LEFT JOIN: patients with or without appointments
SELECT p.patient_id, p.patient_name, COUNT(a.appointment_id) AS appointment_count
FROM patients p
LEFT JOIN appointments a ON p.patient_id = a.patient_id
GROUP BY p.patient_id, p.patient_name
ORDER BY appointment_count DESC;

-- 21. GROUP BY: appointments by status
SELECT appointment_status, COUNT(*) AS total
FROM appointments
GROUP BY appointment_status;

-- 22. HAVING: doctors with more than one appointment
SELECT d.doctor_name, COUNT(a.appointment_id) AS total_appointments
FROM doctors d
LEFT JOIN appointments a ON d.doctor_id = a.doctor_id
GROUP BY d.doctor_id, d.doctor_name
HAVING COUNT(a.appointment_id) > 1;

-- 23. Aggregate functions: average and maximum consultation fee
SELECT AVG(consultation_fee) AS average_fee,
       MAX(consultation_fee) AS highest_fee,
       MIN(consultation_fee) AS lowest_fee
FROM doctors;

-- 24. Bill summary
SELECT payment_status, COUNT(*) AS bill_count, SUM(total_amount) AS amount_total
FROM bills
GROUP BY payment_status;

-- 25. Medical history for each patient
SELECT p.patient_name, a.appointment_datetime, mr.diagnosis, mr.treatment_notes
FROM patients p
JOIN appointments a ON p.patient_id = a.patient_id
JOIN medical_records mr ON a.appointment_id = mr.appointment_id
ORDER BY p.patient_name, a.appointment_datetime;

-- 26. Prescription lookup
SELECT p.patient_name, mr.diagnosis, pr.medicine_name, pr.dosage, pr.duration_days
FROM patients p
JOIN appointments a ON p.patient_id = a.patient_id
JOIN medical_records mr ON a.appointment_id = mr.appointment_id
JOIN prescriptions pr ON mr.record_id = pr.record_id;

-- 27. Revenue from paid bills
SELECT SUM(total_amount) AS paid_revenue
FROM bills WHERE payment_status = 'Paid';

-- 28. Outstanding bills
SELECT b.bill_id, p.patient_name, b.total_amount, b.payment_status
FROM bills b
JOIN appointments a ON b.appointment_id = a.appointment_id
JOIN patients p ON a.patient_id = p.patient_id
WHERE b.payment_status <> 'Paid';

-- ---------------- INTEGRITY TESTING ----------------
-- Run each test separately if you want to capture its MySQL error.
-- These are intentionally invalid and are commented out so the
-- main setup script can finish without interruption.
-- Duplicate department name: expected UNIQUE error (1062)
-- INSERT INTO departments(department_name) VALUES ('Cardiology');
-- Invalid doctor department: expected FK error (1452)
-- INSERT INTO doctors(department_id,doctor_name,specialty,consultation_fee)
-- VALUES (999,'Test Doctor','Test',100);
-- Negative prescription duration: expected CHECK error (3819)
-- INSERT INTO prescriptions(record_id,medicine_name,dosage,duration_days)
-- VALUES (1,'Test Medicine','1 mg',-2);

-- ---------------- INDEX DEMONSTRATION ----------------
-- Compare EXPLAIN output before and after creating this index.
EXPLAIN SELECT * FROM appointments
WHERE appointment_datetime >= '2026-12-01'
  AND appointment_datetime < '2026-12-10';

CREATE INDEX idx_appointments_datetime
ON appointments(appointment_datetime);

EXPLAIN SELECT * FROM appointments
WHERE appointment_datetime >= '2026-12-01'
  AND appointment_datetime < '2026-12-10';

-- Final verification: expected table counts are shown by these queries.
SELECT 'departments' AS table_name, COUNT(*) AS records FROM departments
UNION ALL SELECT 'doctors', COUNT(*) FROM doctors
UNION ALL SELECT 'patients', COUNT(*) FROM patients
UNION ALL SELECT 'appointments', COUNT(*) FROM appointments
UNION ALL SELECT 'medical_records', COUNT(*) FROM medical_records
UNION ALL SELECT 'prescriptions', COUNT(*) FROM prescriptions
UNION ALL SELECT 'bills', COUNT(*) FROM bills;

-- ---------------- OPTIONAL LARGE-SCALE PERFORMANCE TEST ----------------
-- Run separately after the main database is created.
-- Uses a separate benchmark table, not the operational tables.
-- Generate 100,000 synthetic appointments using five digit tables.
DROP TABLE IF EXISTS appointment_benchmark;
CREATE TABLE appointment_benchmark (
    benchmark_id INT PRIMARY KEY,
    appointment_datetime DATETIME NOT NULL,
    amount DECIMAL(10,2) NOT NULL
) ENGINE=InnoDB;

INSERT INTO appointment_benchmark (benchmark_id, appointment_datetime, amount)
SELECT n + 1,
       DATE_ADD('2025-01-01', INTERVAL MOD(n,365) DAY),
       50 + MOD(n * 17, 500)
FROM (
    SELECT a.d + 10*b.d + 100*c.d + 1000*d.d + 10000*e.d AS n
    FROM
      (SELECT 0 d UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
       UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) a
    CROSS JOIN
      (SELECT 0 d UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
       UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) b
    CROSS JOIN
      (SELECT 0 d UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
       UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) c
    CROSS JOIN
      (SELECT 0 d UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
       UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) d
    CROSS JOIN
      (SELECT 0 d UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
       UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) e
) numbers;

-- Record the query duration (Workbench execution time) before indexing.
SELECT COUNT(*) AS matching_appointments, SUM(amount) AS total_amount
FROM appointment_benchmark
WHERE appointment_datetime >= '2025-06-01'
  AND appointment_datetime < '2025-06-08';

CREATE INDEX idx_benchmark_datetime
ON appointment_benchmark(appointment_datetime);

-- Run the exact same query again and compare Workbench execution time.
SELECT COUNT(*) AS matching_appointments, SUM(amount) AS total_amount
FROM appointment_benchmark
WHERE appointment_datetime >= '2025-06-01'
  AND appointment_datetime < '2025-06-08';

-- The query result must remain identical; only access performance may change.
