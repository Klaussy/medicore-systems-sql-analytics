CREATE DATABASE IF NOT EXISTS medicore_systemsdb;

-- Preview all 6 tables
SELECT * FROM patients;
SELECT * FROM allergies;
SELECT * FROM immunizations;
SELECT * FROM laboratory_results;
SELECT * FROM prescriptions;
SELECT * FROM surgeries;

-- Check for duplicate records across all 6 tables

SELECT first_name, last_name, date_of_birth, COUNT(*) AS cnt
FROM patients
GROUP BY first_name, last_name, date_of_birth
HAVING COUNT(*) > 1;

SELECT patient_id, substance, reaction, severity, onset_date, COUNT(*) AS cnt
FROM allergies
GROUP BY patient_id, substance, reaction, severity, onset_date
HAVING COUNT(*) > 1;

SELECT patient_id, vaccine_name, date_administered, vaccine_type, dose_number, COUNT(*) AS cnt
FROM immunizations
GROUP BY patient_id, vaccine_name, date_administered, vaccine_type, dose_number
HAVING COUNT(*) > 1;

SELECT patient_id, test_name, result, date_tested, COUNT(*) AS cnt
FROM laboratory_results
GROUP BY patient_id, test_name, result, date_tested
HAVING COUNT(*) > 1;

SELECT patient_id, medication_name, dosage, date_prescribed, COUNT(*) AS cnt
FROM prescriptions
GROUP BY patient_id, medication_name, dosage, date_prescribed
HAVING COUNT(*) > 1;

SELECT patient_id, surgery_type, date_surgery, surgery_outcome, anesthesia_type, COUNT(*) AS cnt
FROM surgeries
GROUP BY patient_id, surgery_type, date_surgery, surgery_outcome, anesthesia_type
HAVING COUNT(*) > 1;

-- Replace NULLs in text fields with 'Not Provided' / 'Unknown'
SET SQL_SAFE_UPDATES = 0;

UPDATE patients
SET email = 'Not Provided'
WHERE email IS NULL;

UPDATE patients
SET phone = 'Not Provided'
WHERE phone IS NULL;

UPDATE allergies
SET reaction = 'Unknown'
WHERE reaction IS NULL;

UPDATE immunizations
SET vaccine_name = 'Unknown'
WHERE vaccine_name IS NULL;

UPDATE laboratory_results
SET result = 'Unknown'
WHERE result IS NULL;

UPDATE prescriptions
SET dosage = 'Not Provided'
WHERE dosage IS NULL;

SET SQL_SAFE_UPDATES = 1;

-- Standardise text fields to sentence case
SET SQL_SAFE_UPDATES = 0;

UPDATE allergies
SET substance = CONCAT(UPPER(LEFT(substance, 1)), LOWER(SUBSTRING(substance, 2))),
    reaction  = CONCAT(UPPER(LEFT(reaction, 1)),  LOWER(SUBSTRING(reaction, 2))),
    severity  = CONCAT(UPPER(LEFT(severity, 1)),  LOWER(SUBSTRING(severity, 2)));

UPDATE immunizations
SET vaccine_name = CONCAT(UPPER(LEFT(vaccine_name, 1)), LOWER(SUBSTRING(vaccine_name, 2))),
    vaccine_type = CONCAT(UPPER(LEFT(vaccine_type, 1)), LOWER(SUBSTRING(vaccine_type, 2)));

UPDATE laboratory_results
SET result = CONCAT(UPPER(LEFT(result, 1)), LOWER(SUBSTRING(result, 2)));

UPDATE prescriptions
SET medication_name = CONCAT(UPPER(LEFT(medication_name, 1)), LOWER(SUBSTRING(medication_name, 2)));

UPDATE surgeries
SET surgery_type    = CONCAT(UPPER(LEFT(surgery_type, 1)),    LOWER(SUBSTRING(surgery_type, 2))),
    surgery_outcome = CONCAT(UPPER(LEFT(surgery_outcome, 1)), LOWER(SUBSTRING(surgery_outcome, 2))),
    anesthesia_type = CONCAT(UPPER(LEFT(anesthesia_type, 1)), LOWER(SUBSTRING(anesthesia_type, 2)));

SET SQL_SAFE_UPDATES = 1;

-- Confirm 0 NULLs remain and text is in sentence case
SELECT * FROM patients LIMIT 5;
SELECT * FROM allergies LIMIT 5;
SELECT * FROM immunizations LIMIT 5;
SELECT * FROM laboratory_results LIMIT 5;
SELECT * FROM prescriptions LIMIT 5;
SELECT * FROM surgeries LIMIT 5;

-- Confirm foreign key constraints reference patients(id)
SELECT
    TABLE_NAME,
    COLUMN_NAME,
    CONSTRAINT_NAME,
    REFERENCED_TABLE_NAME,
    REFERENCED_COLUMN_NAME
FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'medicore_systemsdb'
  AND REFERENCED_TABLE_NAME IS NOT NULL;

-- Confirm 0 orphaned patient_id records exist in any fact table
SELECT 'allergies' AS table_name, COUNT(*) AS orphaned_rows
FROM allergies a LEFT JOIN patients p ON a.patient_id = p.id WHERE p.id IS NULL
UNION ALL
SELECT 'immunizations', COUNT(*)
FROM immunizations i LEFT JOIN patients p ON i.patient_id = p.id WHERE p.id IS NULL
UNION ALL
SELECT 'laboratory_results', COUNT(*)
FROM laboratory_results l LEFT JOIN patients p ON l.patient_id = p.id WHERE p.id IS NULL
UNION ALL
SELECT 'prescriptions', COUNT(*)
FROM prescriptions pr LEFT JOIN patients p ON pr.patient_id = p.id WHERE p.id IS NULL
UNION ALL
SELECT 'surgeries', COUNT(*)
FROM surgeries s LEFT JOIN patients p ON s.patient_id = p.id WHERE p.id IS NULL;

-- Q1: Patient Contact List for Lab Results
-- List patient first name, last name, phone + lab test name and date tested.
SELECT
    p.first_name,
    p.last_name,
    p.phone,
    l.test_name,
    l.date_tested
FROM patients p
INNER JOIN laboratory_results l ON p.id = l.patient_id;

-- Q2: Allergy Alert Check
-- Show patient full name, allergy substance, and severity for the doctor.
SELECT
    CONCAT(p.first_name, ' ', p.last_name) AS patient_full_name,
    a.substance AS allergy_substance,
    a.severity
FROM patients p
INNER JOIN allergies a ON p.id = a.patient_id;

-- Q3: Surgery Roster
-- Patient full name, surgery type, surgery date, and outcome.
SELECT
    CONCAT(p.first_name, ' ', p.last_name) AS patient_full_name,
    s.surgery_type,
    s.date_surgery,
    s.surgery_outcome
FROM patients p
INNER JOIN surgeries s ON p.id = s.patient_id;

-- Q4: Vaccination Status Report
-- Patient name, vaccine name, vaccine type, and dose number.
SELECT
    CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
    i.vaccine_name,
    i.vaccine_type,
    i.dose_number
FROM patients p
INNER JOIN immunizations i ON p.id = i.patient_id;

-- Q5: Patients with NO Surgery Records
-- Find all patients who have never had a surgery. Use LEFT JOIN + IS NULL. Show first and last name.
SELECT
    p.first_name,
    p.last_name
FROM patients p
LEFT JOIN surgeries s ON p.id = s.patient_id
WHERE s.id IS NULL;

-- Q6: Specific Prescription History
-- For Patient ID 10: list full name, medication name, dosage, and date prescribed.
SELECT
    CONCAT(p.first_name, ' ', p.last_name) AS full_name,
    pr.medication_name,
    pr.dosage,
    pr.date_prescribed
FROM patients p
INNER JOIN prescriptions pr ON p.id = pr.patient_id
WHERE p.id = 10;

-- Q7: Recent Lab Tests (2023)
-- All lab tests performed in 2023. Show patient name, test name, result, date. Sort most recent first.
SELECT
    CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
    l.test_name,
    l.result,
    l.date_tested
FROM patients p
INNER JOIN laboratory_results l ON p.id = l.patient_id
WHERE YEAR(l.date_tested) = 2023
ORDER BY l.date_tested DESC;

-- Q8: Unified Medical Events Log
-- Stack prescriptions and immunizations. Show patient_id, event date, event name, and a label for event type.
SELECT
    patient_id,
    date_prescribed AS event_date,
    medication_name AS event_name,
    'Prescription' AS event_type
FROM prescriptions
UNION ALL
SELECT
    patient_id,
    date_administered AS event_date,
    vaccine_name AS event_name,
    'Immunization' AS event_type
FROM immunizations;

-- Q9: Emergency Contact Log
-- patient_id + date for anyone who had surgery in 2023 OR a severe allergy onset in 2023.
SELECT
    patient_id,
    date_surgery AS event_date
FROM surgeries
WHERE YEAR(date_surgery) = 2023
UNION
SELECT
    patient_id,
    onset_date AS event_date
FROM allergies
WHERE severity = 'Severe'
  AND YEAR(onset_date) = 2023;

-- Q10: Patient Demographics Data Quality Check
-- Stack first_name from patients with medication_name from prescriptions. Label columns item_name and source_system.
SELECT
    first_name AS item_name,
    'patients' AS source_system
FROM patients
UNION ALL
SELECT
    medication_name AS item_name,
    'prescriptions' AS source_system
FROM prescriptions;