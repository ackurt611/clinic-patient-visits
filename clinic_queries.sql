-- =====================================================
-- Clinic Patient Visits Analysis (MySQL)
-- Source table: raw_visits (raw CSV import, 200 rows)
-- Assumption: each row is counted as one visit
-- =====================================================

USE patient_visits;


-- =====================================================
-- 0. DATA PREPARATION
-- =====================================================

-- Clean table: convert text dates (m/d/Y) to DATE.
-- The raw table is left unchanged.
CREATE TABLE visits AS
SELECT visit_id,
       patient_id,
       STR_TO_DATE(visit_date, '%m/%d/%Y') AS visit_date,
       STR_TO_DATE(date_of_birth, '%m/%d/%Y') AS date_of_birth,
       patient_age,
       patient_sex,
       icd_code,
       cpt_code
FROM raw_visits;

-- Data check: visit_id and patient_id both repeat (42 distinct values each)
SELECT COUNT(patient_id),
       COUNT(DISTINCT patient_id),
       COUNT(visit_id),
       COUNT(DISTINCT visit_id)
FROM visits;

-- View: age on the visit date and age group (used by Power BI)
CREATE VIEW v_visits AS (
SELECT *,
       TIMESTAMPDIFF(YEAR, date_of_birth, visit_date) AS age,
       CASE
           WHEN TIMESTAMPDIFF(YEAR, date_of_birth, visit_date) < 18 THEN '0-17'
           WHEN TIMESTAMPDIFF(YEAR, date_of_birth, visit_date) < 40 THEN '18-39'
           WHEN TIMESTAMPDIFF(YEAR, date_of_birth, visit_date) < 65 THEN '40-64'
           ELSE '65+'
       END AS age_group
FROM visits);


-- =====================================================
-- 1. PATIENT POPULATION
-- =====================================================

-- Number and percentage of visits by age group
SELECT age_group,
       COUNT(age) AS total,
       ROUND((COUNT(age) / (SELECT COUNT(*) FROM v_visits) * 100), 2) AS percentage
FROM v_visits
GROUP BY age_group
ORDER BY age_group;


-- =====================================================
-- 2. DIAGNOSIS ANALYSIS
-- =====================================================

-- Top 10 diagnoses with their share of all visits
SELECT icd_code,
       COUNT(icd_code) AS total,
       (COUNT(icd_code) / (SELECT COUNT(*) FROM visits) * 100) AS percentage
FROM visits
GROUP BY icd_code
ORDER BY total DESC
LIMIT 10;

-- Diagnoses by age group
SELECT age_group,
       icd_code,
       COUNT(icd_code) AS total
FROM v_visits
GROUP BY age_group, icd_code
ORDER BY age_group, total DESC;

-- Diagnoses by sex
SELECT patient_sex,
       icd_code,
       COUNT(icd_code) AS total
FROM visits
GROUP BY patient_sex, icd_code
ORDER BY patient_sex, total DESC;


-- =====================================================
-- 3. VISIT UTILIZATION
-- =====================================================

-- Diagnosis events per patient
SELECT patient_id,
       COUNT(icd_code) AS total
FROM visits
GROUP BY patient_id
ORDER BY patient_id, total DESC;

-- Average visits per patient (4.76)
WITH patient_visits_count AS (
    SELECT patient_id,
           COUNT(icd_code) AS total
    FROM visits
    GROUP BY patient_id
)
SELECT ROUND(AVG(total), 2)
FROM patient_visits_count;

-- View: high-utilization patients with 4 or more visits (used by Power BI)
CREATE VIEW v_high_utilization AS (
SELECT patient_id,
       COUNT(visit_id) AS visit_count
FROM visits
GROUP BY patient_id
HAVING visit_count >= 4);


-- =====================================================
-- 4. PROCEDURE (CPT) INSIGHTS
-- =====================================================

-- CPT codes by frequency
SELECT cpt_code,
       COUNT(cpt_code) AS total
FROM visits
GROUP BY cpt_code
ORDER BY total DESC;
