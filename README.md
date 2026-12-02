# MediCore Systems: Relational SQL Analytics & Clinical Operations Audit

An end-to-end relational database audit and clinical operations analysis built in **MySQL**. This project transforms normalized OLTP healthcare records across six tables (**200 patients** and **1,868 clinical events**) into structured patient safety, surgical outcome, and preventative care reports using data cleaning, `INNER JOIN`, `LEFT JOIN` anti-joins, `UNION`, and `UNION ALL`.

---

## Business Objectives

1. **Patient Safety & Allergy Alerts:** Cross-check patient demographics with severe allergy records and flag high-priority 2023 emergency cases.
2. **Preventative Care & Immunization Tracking:** Identify patients on incomplete multi-dose vaccine series for automated follow-up reminders.
3. **Surgical Coverage & Outcomes:** Measure surgical success rates, complication rates, and identify patients with zero surgical history.
4. **Unified Clinical Timelines:** Consolidate separate prescription and immunization streams into a single chronological event log.

---

## Database Architecture (Star Schema)

The `medicore_systemsdb` database follows a normalized one-to-many star schema with `patients` at the center:

| Table Name | Role | Row Count | Key Columns |
| :--- | :--- | :---: | :--- |
| **`patients`** | Dimension ("One") | 200 | `id` (PK), `first_name`, `last_name`, `date_of_birth`, `email`, `phone` |
| **`prescriptions`** | Fact ("Many") | 538 | `id` (PK), `patient_id` (FK), `medication_name`, `dosage`, `date_prescribed` |
| **`immunizations`** | Fact ("Many") | 459 | `id` (PK), `patient_id` (FK), `vaccine_name`, `vaccine_type`, `dose_number`, `date_administered` |
| **`allergies`** | Fact ("Many") | 363 | `id` (PK), `patient_id` (FK), `substance`, `reaction`, `severity`, `onset_date` |
| **`laboratory_results`** | Fact ("Many") | 190 | `id` (PK), `patient_id` (FK), `test_name`, `result`, `date_tested` |
| **`surgeries`** | Fact ("Many") | 118 | `id` (PK), `patient_id` (FK), `surgery_type`, `surgery_outcome`, `anesthesia_type`, `date_surgery` |

---

## Methodology & SQL Workflow

### Part 1: Data Preparation & Referential Integrity Audit
* **Duplicate Inspection:** Verified **0 duplicate records** across all six tables using `GROUP BY` and `HAVING COUNT(*) > 1`.
* **NULL Value Standardization:** Preserved all clinical history by replacing missing administrative fields (`email`, `phone`, `dosage`) with `'Not Provided'` and missing clinical fields (`reaction`, `vaccine_name`, `result`) with `'Unknown'`.
* **Text Case Normalization:** Converted lowercase text attributes (`substance`, `reaction`, `severity`, `vaccine_name`, `vaccine_type`, `result`, `medication_name`, `surgery_type`, `surgery_outcome`, `anesthesia_type`) to sentence case.
* **Relationship Validation:** Verified all five foreign key constraints via `INFORMATION_SCHEMA.KEY_COLUMN_USAGE` and confirmed **0 orphaned `patient_id` rows** using `LEFT JOIN ... WHERE p.id IS NULL`.

### Part 2: Relational Business Queries (`JOIN`s — Q1 to Q7)
* **Q1 (`INNER JOIN`):** Patient contact list paired with 190 laboratory test records.
* **Q2 (`INNER JOIN`):** Physician allergy alert check across all 363 allergy records.
* **Q3 (`INNER JOIN`):** Complete surgical roster across 118 procedures.
* **Q4 (`INNER JOIN`):** Vaccination status report across 459 immunization doses.
* **Q5 (`LEFT JOIN` + `IS NULL`):** Anti-join isolating **119 patients** with zero surgical history.
* **Q6 (`INNER JOIN` + `WHERE`):** Targeted prescription lookup for Patient ID 10 (`Fatima Larsen`).
* **Q7 (`INNER JOIN` + `YEAR()` + `ORDER BY`):** Chronological report of **68 lab tests** performed in 2023.

### Part 3: Set Operations (`UNION` / `UNION ALL` — Q8 to Q10)
* **Q8 (`UNION ALL`):** Unified medical events log stacking 538 prescriptions and 459 immunizations (**997 total events**).
* **Q9 (`UNION`):** 2023 Emergency Contact Log combining 2023 surgeries and 2023 severe allergy onsets (**15 urgent events**).
* **Q10 (`UNION ALL`):** Cross-table data quality check stacking patient first names and prescribed medications (**738 records**).

---

## Key Analytical Findings

* **Allergy & Emergency Risk:** **22.6% (82 of 363)** recorded allergies are **Severe**, **29.2% (106)** are **Moderate**, and **48.2% (175)** are **Mild**. Combining 2023 surgeries (13) and 2023 severe allergy onsets (2) flagged **15 high-priority emergency events**—including **Patient ID 172**, who appeared in both risk categories.
* **Surgical Outcomes:** **81 patients** underwent **118 surgeries**, while **119 patients (59.5%)** have never had surgery. Overall surgical success rate is **73.7% (87 successful)**, alongside **16.1% complications (19)** and **10.2% requiring follow-up (12)**.
* **Preventative Care Gaps:** Out of 459 immunizations, **17 patients** remain on **Dose 1** and require automated second-dose reminders (`422` at Dose 2; `20` at Dose 3).
* **Clinical Volume Growth:** Diagnostic and prescribing activity grew steadily from 2020 through 2023, peaking in 2023 at **68 lab tests** (up from 20 in 2020) and **175 prescriptions** (up from 91 in 2020).
* **Data Entry Gaps:** Missing values were concentrated in `dosage` (**10.0%**, 54 rows) and `vaccine_name` (**11.5%**, 53 rows), highlighting the need for mandatory EHR form validation.

---

## Operational Recommendations

1. **Enforce Front-End EHR Validation:** Require `dosage` and `vaccine_name` at point of entry to eliminate the ~10–11% missing data rate.
2. **Automate Dose-2 Outreach:** Trigger automated SMS/email reminders for the **17 patients** currently on Dose 1 of their vaccine series.
3. **Embed Pre-Op Allergy Cross-Checks:** Integrate the Q2/Q9 severe allergy view directly into surgical scheduling and pharmacy dispensing workflows.

---

## Repository Structure

```text
medicore-systems-sql-analytics/
├── MediCore_Systems_SQL_Analysis.sql          # Complete Data Prep + Q1–Q10 SQL queries
├── medical-records-system-v4-sql-mysql.sql    # Raw database schema and seed data
├── MediCore_Systems_Analytics.pdf             # Executive presentation deck (8 slides)
└── README.md                                  # Project documentation and findings
